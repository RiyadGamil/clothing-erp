import 'package:drift/drift.dart' as drift;
import 'package:flutter/material.dart';
import '../database/app_database.dart';

class SettingsScreen extends StatefulWidget {
  final AppDatabase db;

  const SettingsScreen({super.key, required this.db});

  @override
  State<SettingsScreen> createState() => _SettingsScreenState();
}

class _SettingsScreenState extends State<SettingsScreen> {
  final _nameArCtrl = TextEditingController();
  final _nameEnCtrl = TextEditingController();
  final _addrArCtrl = TextEditingController();
  final _addrEnCtrl = TextEditingController();
  final _phoneCtrl = TextEditingController();
  final _taxCtrl = TextEditingController();
  final _statementNoteCtrl = TextEditingController();
  final _invoiceNoteCtrl = TextEditingController();
  final _backupFolderCtrl = TextEditingController();

  String _defaultCurrency = 'LOCAL';
  String _printTarget = 'PDF';
  int _invoiceTemplate = 1;
  int _fontScale = 4;
  bool _yellowPaper = false;
  bool _backupReminderOnExit = true;
  bool _useWeightedAverage = true;
  bool _allowNegativeStock = false;
  bool _allowSellBelowCost = false;
  bool _showDecimals = true;
  bool _autoWhatsApp = false;
  bool _showSignature = false;
  bool _loaded = false;

  @override
  void dispose() {
    _nameArCtrl.dispose();
    _nameEnCtrl.dispose();
    _addrArCtrl.dispose();
    _addrEnCtrl.dispose();
    _phoneCtrl.dispose();
    _taxCtrl.dispose();
    _statementNoteCtrl.dispose();
    _invoiceNoteCtrl.dispose();
    _backupFolderCtrl.dispose();
    super.dispose();
  }

  void _hydrateFromDb(AppSetting? s) {
    if (_loaded || s == null) return;
    _nameArCtrl.text = s.storeNameAr;
    _nameEnCtrl.text = s.storeNameEn;
    _addrArCtrl.text = s.addressAr;
    _addrEnCtrl.text = s.addressEn;
    _phoneCtrl.text = s.phone;
    _taxCtrl.text = s.taxNumber;
    _statementNoteCtrl.text = s.statementFooterNote;
    _invoiceNoteCtrl.text = s.invoiceFooterNote;
    _backupFolderCtrl.text = s.backupFolderPath;

    _defaultCurrency = s.defaultCurrency;
    _printTarget = s.printTarget;
    _invoiceTemplate = s.invoiceTemplate;
    _fontScale = s.fontScale;
    _yellowPaper = s.yellowPaper;
    _backupReminderOnExit = s.backupReminderOnExit;
    _useWeightedAverage = s.useWeightedAverage;
    _allowNegativeStock = s.allowNegativeStock;
    _allowSellBelowCost = s.allowSellBelowCost;
    _showDecimals = s.showDecimals;
    _autoWhatsApp = s.autoWhatsApp;
    _showSignature = s.showSignature;
    _loaded = true;
  }

  Future<void> _save() async {
    await widget.db.saveSettings(
      AppSettingsCompanion(
        id: const drift.Value(1),
        storeNameAr: drift.Value(_nameArCtrl.text.trim()),
        storeNameEn: drift.Value(_nameEnCtrl.text.trim()),
        addressAr: drift.Value(_addrArCtrl.text.trim()),
        addressEn: drift.Value(_addrEnCtrl.text.trim()),
        phone: drift.Value(_phoneCtrl.text.trim()),
        taxNumber: drift.Value(_taxCtrl.text.trim()),
        defaultCurrency: drift.Value(_defaultCurrency),
        printTarget: drift.Value(_printTarget),
        invoiceTemplate: drift.Value(_invoiceTemplate),
        fontScale: drift.Value(_fontScale),
        yellowPaper: drift.Value(_yellowPaper),
        backupReminderOnExit: drift.Value(_backupReminderOnExit),
        useWeightedAverage: drift.Value(_useWeightedAverage),
        allowNegativeStock: drift.Value(_allowNegativeStock),
        allowSellBelowCost: drift.Value(_allowSellBelowCost),
        showDecimals: drift.Value(_showDecimals),
        autoWhatsApp: drift.Value(_autoWhatsApp),
        showSignature: drift.Value(_showSignature),
        statementFooterNote: drift.Value(_statementNoteCtrl.text.trim()),
        invoiceFooterNote: drift.Value(_invoiceNoteCtrl.text.trim()),
        backupFolderPath: drift.Value(_backupFolderCtrl.text.trim()),
      ),
    );
    if (!mounted) return;
    ScaffoldMessenger.of(context).showSnackBar(
      const SnackBar(content: Text('تم حفظ الإعدادات محلياً')),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Directionality(
      textDirection: TextDirection.rtl,
      child: Scaffold(
        appBar: AppBar(
          backgroundColor: const Color(0xFF1565C0),
          foregroundColor: Colors.white,
          title: const Text('الإعدادات'),
          actions: [
            TextButton(
              onPressed: _save,
              child: const Text('حفظ', style: TextStyle(color: Colors.white, fontWeight: FontWeight.bold)),
            ),
          ],
        ),
        body: StreamBuilder<AppSetting?>(
          stream: widget.db.watchSettings(),
          builder: (context, snap) {
            _hydrateFromDb(snap.data);
            return ListView(
              padding: const EdgeInsets.all(12),
              children: [
                _sectionTitle('هوية المنشأة والرسائل'),
                TextField(controller: _nameArCtrl, decoration: const InputDecoration(labelText: 'الاسم (عربي)')),
                TextField(controller: _nameEnCtrl, decoration: const InputDecoration(labelText: 'Name (EN)')),
                TextField(controller: _addrArCtrl, decoration: const InputDecoration(labelText: 'العنوان (عربي)')),
                TextField(controller: _addrEnCtrl, decoration: const InputDecoration(labelText: 'Address (EN)')),
                TextField(controller: _phoneCtrl, keyboardType: TextInputType.phone, decoration: const InputDecoration(labelText: 'رقم الجوال')),
                TextField(controller: _taxCtrl, decoration: const InputDecoration(labelText: 'الرقم الضريبي')),
                SwitchListTile(
                  title: const Text('رسم التوقيع أسفل الفواتير والسندات'),
                  value: _showSignature,
                  onChanged: (v) => setState(() => _showSignature = v),
                ),
                SwitchListTile(
                  title: const Text('استخدام رسائل واتساب التلقائية'),
                  value: _autoWhatsApp,
                  onChanged: (v) => setState(() => _autoWhatsApp = v),
                ),
                const Divider(),
                _sectionTitle('الطباعة والتنسيق'),
                DropdownButtonFormField<String>(
                  value: _defaultCurrency,
                  decoration: const InputDecoration(labelText: 'العملة الافتراضية'),
                  items: const [
                    DropdownMenuItem(value: 'LOCAL', child: Text('عملة محلية')),
                    DropdownMenuItem(value: 'SAR', child: Text('ريال سعودي')),
                    DropdownMenuItem(value: 'USD', child: Text('دولار')),
                  ],
                  onChanged: (v) => setState(() => _defaultCurrency = v ?? 'LOCAL'),
                ),
                Row(
                  children: [
                    const Expanded(child: Text('الطباعة إلى')),
                    ChoiceChip(
                      label: const Text('PDF'),
                      selected: _printTarget == 'PDF',
                      onSelected: (_) => setState(() => _printTarget = 'PDF'),
                    ),
                    const SizedBox(width: 8),
                    ChoiceChip(
                      label: const Text('الطابعة'),
                      selected: _printTarget == 'PRINTER',
                      onSelected: (_) => setState(() => _printTarget = 'PRINTER'),
                    ),
                  ],
                ),
                Row(
                  children: [
                    const Expanded(child: Text('نموذج طباعة الفواتير')),
                    ChoiceChip(
                      label: const Text('1'),
                      selected: _invoiceTemplate == 1,
                      onSelected: (_) => setState(() => _invoiceTemplate = 1),
                    ),
                    const SizedBox(width: 8),
                    ChoiceChip(
                      label: const Text('2'),
                      selected: _invoiceTemplate == 2,
                      onSelected: (_) => setState(() => _invoiceTemplate = 2),
                    ),
                  ],
                ),
                Row(
                  children: [
                    const Expanded(child: Text('مقاس الخطوط')),
                    IconButton(
                      onPressed: () => setState(() => _fontScale = (_fontScale - 1).clamp(1, 10)),
                      icon: const Icon(Icons.remove),
                    ),
                    Text('$_fontScale'),
                    IconButton(
                      onPressed: () => setState(() => _fontScale = (_fontScale + 1).clamp(1, 10)),
                      icon: const Icon(Icons.add),
                    ),
                  ],
                ),
                SwitchListTile(
                  title: const Text('ورقة صفراء للتقارير'),
                  value: _yellowPaper,
                  onChanged: (v) => setState(() => _yellowPaper = v),
                ),
                SwitchListTile(
                  title: const Text('استخدام الفاصل العشري (0.00)'),
                  value: _showDecimals,
                  onChanged: (v) => setState(() => _showDecimals = v),
                ),
                const Divider(),
                _sectionTitle('المخزون والمبيعات والمشتريات'),
                SwitchListTile(
                  title: const Text('استخدام المتوسط المرجح'),
                  value: _useWeightedAverage,
                  onChanged: (v) => setState(() => _useWeightedAverage = v),
                ),
                SwitchListTile(
                  title: const Text('السماح بالبيع بدون رصيد'),
                  value: _allowNegativeStock,
                  onChanged: (v) => setState(() => _allowNegativeStock = v),
                ),
                SwitchListTile(
                  title: const Text('السماح بالبيع بسعر أقل من التكلفة'),
                  value: _allowSellBelowCost,
                  onChanged: (v) => setState(() => _allowSellBelowCost = v),
                ),
                TextField(
                  controller: _statementNoteCtrl,
                  decoration: const InputDecoration(labelText: 'ملاحظات أسفل كشف الحساب'),
                ),
                TextField(
                  controller: _invoiceNoteCtrl,
                  decoration: const InputDecoration(labelText: 'ملاحظات أسفل فواتير المبيعات'),
                ),
                const Divider(),
                _sectionTitle('النسخ الاحتياطي المحلي'),
                SwitchListTile(
                  title: const Text('التذكير بالنسخ الاحتياطي عند الإغلاق'),
                  value: _backupReminderOnExit,
                  onChanged: (v) => setState(() => _backupReminderOnExit = v),
                ),
                TextField(
                  controller: _backupFolderCtrl,
                  decoration: const InputDecoration(labelText: 'مسار مجلد النسخ الاحتياطي'),
                ),
                const SizedBox(height: 16),
                ElevatedButton.icon(
                  onPressed: _save,
                  icon: const Icon(Icons.save),
                  label: const Text('حفظ الإعدادات'),
                ),
              ],
            );
          },
        ),
      ),
    );
  }

  Widget _sectionTitle(String text) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 6),
      child: Text(
        text,
        style: const TextStyle(color: Color(0xFF1565C0), fontWeight: FontWeight.bold, fontSize: 15),
      ),
    );
  }
}
