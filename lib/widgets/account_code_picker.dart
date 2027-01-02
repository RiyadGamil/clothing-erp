import 'package:flutter/material.dart';

import '../database/app_database.dart';

class AccountCodePicker extends StatefulWidget {
  final AppDatabase db;
  final String? value;
  final String labelText;
  final String? moduleFilter;
  final String? categoryPrefixFilter;
  final bool postableOnly;
  final ValueChanged<String?> onChanged;

  const AccountCodePicker({
    super.key,
    required this.db,
    required this.value,
    required this.onChanged,
    this.labelText = 'الحساب في شجرة الحسابات',
    this.moduleFilter,
    this.categoryPrefixFilter,
    this.postableOnly = true,
  });

  @override
  State<AccountCodePicker> createState() => _AccountCodePickerState();
}

class _AccountCodePickerState extends State<AccountCodePicker> {
  @override
  Widget build(BuildContext context) {
    return StreamBuilder<List<ChartAccount>>(
      stream: widget.db.watchChartAccounts(includeInactive: false),
      builder: (context, snap) {
        final all = snap.data ?? const <ChartAccount>[];
        final filtered = all.where((a) {
          if (widget.postableOnly && a.isGroup) return false;
          if (widget.moduleFilter != null &&
              widget.moduleFilter!.isNotEmpty &&
              a.moduleKey != widget.moduleFilter) {
            return false;
          }
          if (widget.categoryPrefixFilter != null &&
              widget.categoryPrefixFilter!.isNotEmpty &&
              !a.code.startsWith(widget.categoryPrefixFilter!)) {
            return false;
          }
          return true;
        }).toList();

        ChartAccount? selected;
        for (final a in all) {
          if (a.code == widget.value) {
            selected = a;
            break;
          }
        }

        final items = <DropdownMenuItem<String>>[
          for (final a in filtered)
            DropdownMenuItem<String>(
              value: a.code,
              child: Text(
                '${a.code} — ${a.nameAr}',
                overflow: TextOverflow.ellipsis,
              ),
            ),
        ];

        final validValue = filtered.any((a) => a.code == widget.value)
            ? widget.value
            : null;

        return Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            DropdownButtonFormField<String>(
              value: validValue,
              isExpanded: true,
              decoration: InputDecoration(labelText: widget.labelText),
              items: items,
              onChanged: widget.onChanged,
            ),
            if (selected != null) ...[
              const SizedBox(height: 4),
              Text(
                'المسار: ${selected.code} | الطبيعة: ${selected.normalSide} | ${selected.isGroup ? "تجميعي" : "قابل للترحيل"}',
                style: Theme.of(context).textTheme.bodySmall,
              ),
            ],
          ],
        );
      },
    );
  }
}
