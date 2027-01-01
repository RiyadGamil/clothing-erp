import 'package:decimal/decimal.dart';
import 'package:flutter/material.dart';
import '../database/app_database.dart';

class ModuleRecordsScreen extends StatefulWidget {
  final AppDatabase db;
  final String moduleKey;
  final String title;

  const ModuleRecordsScreen({
    super.key,
    required this.db,
    required this.moduleKey,
    required this.title,
  });

  @override
  State<ModuleRecordsScreen> createState() => _ModuleRecordsScreenState();
}

class _ModuleRecordsScreenState extends State<ModuleRecordsScreen> {
  final _nameCtrl = TextEditingController();
  final _amountCtrl = TextEditingController(text: '0.00');
  final _notesCtrl = TextEditingController();
  late String _subtype;

  List<String> get _subtypeOptions {
    switch (widget.moduleKey) {
      case 'banks_exchangers':
        return const ['BANK', 'WALLET', 'EXCHANGE_AGENT'];
      case 'employees_contracts':
        return const ['FIXED_SALARY', 'COMMISSION', 'HYBRID', 'PART_TIME'];
      default:
        return const ['GENERAL'];
    }
  }

  @override
  void initState() {
    super.initState();
    _subtype = _subtypeOptions.first;
  }

  @override
  void dispose() {
    _nameCtrl.dispose();
    _amountCtrl.dispose();
    _notesCtrl.dispose();
    super.dispose();
  }

  Future<void> _saveRecord() async {
    final name = _nameCtrl.text.trim();
    if (name.isEmpty) return;

    final rawAmount = _amountCtrl.text.trim().isEmpty ? '0.00' : _amountCtrl.text.trim();
    final parsed = Decimal.tryParse(rawAmount) ?? Decimal.zero;

    await widget.db.insertEntry(
      moduleKey: widget.moduleKey,
      title: name,
      subtype: _subtype,
      amountDecimal: parsed.toString(),
      notes: _notesCtrl.text.trim().isEmpty ? null : _notesCtrl.text.trim(),
    );

    _nameCtrl.clear();
    _notesCtrl.clear();
    if (!mounted) return;
    ScaffoldMessenger.of(context).showSnackBar(
      const SnackBar(content: Text('تم الحفظ في قاعدة البيانات المحلية')),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Directionality(
      textDirection: TextDirection.rtl,
      child: Scaffold(
        appBar: AppBar(title: Text(widget.title)),
        body: Column(
          children: [
            Padding(
              padding: const EdgeInsets.all(12),
              child: Card(
                child: Padding(
                  padding: const EdgeInsets.all(12),
                  child: Column(
                    children: [
                      TextField(
                        controller: _nameCtrl,
                        decoration: const InputDecoration(labelText: 'الاسم / البيان'),
                      ),
                      if (_subtypeOptions.length > 1)
                        DropdownButtonFormField<String>(
                          value: _subtype,
                          decoration: const InputDecoration(labelText: 'التصنيف / نوع العقد'),
                          items: _subtypeOptions
                              .map((e) => DropdownMenuItem(value: e, child: Text(e)))
                              .toList(),
                          onChanged: (v) => setState(() => _subtype = v ?? _subtype),
                        ),
                      TextField(
                        controller: _amountCtrl,
                        keyboardType: const TextInputType.numberWithOptions(decimal: true),
                        decoration: const InputDecoration(labelText: 'القيمة / السعر / الراتب (Decimal)'),
                      ),
                      TextField(
                        controller: _notesCtrl,
                        decoration: const InputDecoration(labelText: 'ملاحظات (اختياري)'),
                      ),
                      const SizedBox(height: 10),
                      ElevatedButton.icon(
                        onPressed: _saveRecord,
                        icon: const Icon(Icons.save),
                        label: const Text('حفظ في Drift'),
                      ),
                    ],
                  ),
                ),
              ),
            ),
            Expanded(
              child: StreamBuilder<List<SetupEntry>>(
                stream: widget.db.watchEntries(widget.moduleKey),
                builder: (context, snapshot) {
                  final rows = snapshot.data ?? const [];
                  if (rows.isEmpty) {
                    return const Center(child: Text('لا توجد سجلات محفوظة بعد'));
                  }
                  return ListView.builder(
                    itemCount: rows.length,
                    itemBuilder: (context, i) {
                      final row = rows[i];
                      return ListTile(
                        title: Text(row.title),
                        subtitle: Text('${row.subtype} • ${row.notes ?? ''}'),
                        trailing: Text(row.amountDecimal),
                      );
                    },
                  );
                },
              ),
            ),
          ],
        ),
      ),
    );
  }
}
