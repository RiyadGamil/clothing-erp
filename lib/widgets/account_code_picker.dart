import 'package:flutter/material.dart';
import '../database/app_database.dart';

class AccountCodePicker extends StatefulWidget {
  final AppDatabase db;
  final String value;
  final ValueChanged<String> onChanged;
  final String label;
  final String? moduleFilter;
  final String? codePrefixFilter;
  final bool allowGroupSelection;

  const AccountCodePicker({
    super.key,
    required this.db,
    required this.value,
    required this.onChanged,
    this.label = 'الحساب (رقم أو قائمة)',
    this.moduleFilter,
    this.codePrefixFilter,
    this.allowGroupSelection = false,
  });

  @override
  State<AccountCodePicker> createState() => _AccountCodePickerState();
}

class _AccountCodePickerState extends State<AccountCodePicker> {
  late final TextEditingController _codeCtrl;

  @override
  void initState() {
    super.initState();
    _codeCtrl = TextEditingController(text: widget.value);
  }

  @override
  void didUpdateWidget(covariant AccountCodePicker oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (oldWidget.value != widget.value && _codeCtrl.text != widget.value) {
      _codeCtrl.text = widget.value;
    }
  }

  @override
  void dispose() {
    _codeCtrl.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return StreamBuilder<List<ChartAccount>>(
      stream: widget.db.watchChartAccounts(includeInactive: false),
      builder: (context, snap) {
        final all = snap.data ?? const [];
        final filtered = all.where((a) {
          if (!widget.allowGroupSelection && a.isGroup) return false;
          if (widget.moduleFilter != null &&
              widget.moduleFilter!.isNotEmpty &&
              a.moduleKey != widget.moduleFilter) {
            return false;
          }
          if (widget.codePrefixFilter != null &&
              widget.codePrefixFilter!.isNotEmpty &&
              !a.code.startsWith(widget.codePrefixFilter!)) {
            return false;
          }
          return true;
        }).toList();

        final selected = all.where((a) => a.code == widget.value).cast<ChartAccount?>().firstWhere(
              (a) => a != null,
              orElse: () => null,
            );

        final dropdownValue = filtered.any((a) => a.code == widget.value) ? widget.value : null;

        return Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Row(
              children: [
                SizedBox(
                  width: 120,
                  child: TextField(
                    controller: _codeCtrl,
                    keyboardType: TextInputType.number,
                    decoration: const InputDecoration(
                      labelText: 'رقم الحساب',
                      hintText: '1221',
                    ),
                    onChanged: (txt) {
                      final code = txt.trim();
                      widget.onChanged(code);
                    },
                  ),
                ),
                const SizedBox(width: 8),
                Expanded(
                  child: DropdownButtonFormField<String>(
                    value: dropdownValue,
                    isExpanded: true,
                    decoration: InputDecoration(labelText: widget.label),
                    items: filtered
                        .map(
                          (a) => DropdownMenuItem<String>(
                            value: a.code,
                            child: Text(
                              '${a.code} — ${a.nameAr}',
                              overflow: TextOverflow.ellipsis,
                            ),
                          ),
                        )
                        .toList(),
                    onChanged: (code) {
                      if (code == null) return;
                      _codeCtrl.text = code;
                      widget.onChanged(code);
                    },
                  ),
                ),
              ],
            ),
            if (selected != null)
              Padding(
                padding: const EdgeInsets.only(top: 4),
                child: Text(
                  selected.isGroup
                      ? 'تنبيه: ${selected.nameAr} حساب تجميعي (غير قابل للترحيل المباشر)'
                      : 'الحساب المختار: ${selected.nameAr} (${selected.normalSide == 'CREDIT' ? 'دائن' : 'مدين'})',
                  style: TextStyle(
                    fontSize: 12,
                    color: selected.isGroup ? Colors.red : const Color(0xFF1565C0),
                  ),
                ),
              ),
          ],
        );
      },
    );
  }
}
