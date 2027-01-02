import 'package:decimal/decimal.dart';
import 'package:drift/drift.dart' as drift;
import 'package:flutter/material.dart';
import '../database/app_database.dart';
import 'voucher_and_invoice_sheets.dart';

class AccountLedgerScreen extends StatefulWidget {
  final AppDatabase db;
  final String moduleKey;
  final String title;
  final bool showSubTabs;
  final bool enableAddAccount;

  const AccountLedgerScreen({
    super.key,
    required this.db,
    required this.moduleKey,
    required this.title,
    this.showSubTabs = false,
    this.enableAddAccount = true,
  });

  @override
  State<AccountLedgerScreen> createState() => _AccountLedgerScreenState();
}

class _AccountLedgerScreenState extends State<AccountLedgerScreen> {
  String _periodFilter = 'ALL'; // ALL | DAILY | MONTHLY | YEARLY
  String _sortOrder = 'ASC'; // ASC | DESC
  bool _includeInactive = true;
  bool _searching = false;
  final _searchCtrl = TextEditingController();
  DateTime _fromDate = DateTime(DateTime.now().year, 1, 1);
  DateTime _toDate = DateTime(DateTime.now().year + 1, 1, 1);

  @override
  void dispose() {
    _searchCtrl.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Directionality(
      textDirection: TextDirection.rtl,
      child: Scaffold(
        appBar: AppBar(
          backgroundColor: const Color(0xFF1565C0),
          foregroundColor: Colors.white,
          title: _searching
              ? TextField(
                  controller: _searchCtrl,
                  autofocus: true,
                  style: const TextStyle(color: Colors.white),
                  decoration: const InputDecoration(
                    hintText: 'بحث باسم الحساب أو الهاتف...',
                    hintStyle: TextStyle(color: Colors.white70),
                    border: InputBorder.none,
                  ),
                  onChanged: (_) => setState(() {}),
                )
              : Text(widget.title),
          actions: [
            IconButton(
              tooltip: _includeInactive ? 'إخفاء المعطلة' : 'إظهار المعطلة',
              icon: Icon(_includeInactive ? Icons.visibility : Icons.visibility_off),
              onPressed: () => setState(() => _includeInactive = !_includeInactive),
            ),
            IconButton(
              icon: Icon(_searching ? Icons.close : Icons.search),
              onPressed: () {
                setState(() {
                  _searching = !_searching;
                  if (!_searching) _searchCtrl.clear();
                });
              },
            ),
          ],
        ),
        floatingActionButton: widget.enableAddAccount
            ? FloatingActionButton(
                backgroundColor: const Color(0xFFD500F9),
                foregroundColor: Colors.white,
                onPressed: () => _openAddAccountDialog(context),
                child: const Icon(Icons.add),
              )
            : null,
        body: StreamBuilder<List<Account>>(
          stream: widget.db.watchAccountsByModule(
            widget.moduleKey,
            includeInactive: _includeInactive,
          ),
          builder: (context, accSnap) {
            return StreamBuilder<List<LedgerEntry>>(
              stream: widget.db.watchAllEntries(),
              builder: (context, entrySnap) {
                var accounts = List<Account>.from(accSnap.data ?? const []);
                final q = _searchCtrl.text.trim().toLowerCase();
                if (q.isNotEmpty) {
                  accounts = accounts
                      .where((a) =>
                          a.name.toLowerCase().contains(q) ||
                          a.phone.toLowerCase().contains(q))
                      .toList();
                }
                accounts.sort((a, b) =>
                    _sortOrder == 'ASC' ? a.name.compareTo(b.name) : b.name.compareTo(a.name));

                final entries = (entrySnap.data ?? const [])
                    .where((e) => !e.isVoided && _matchesPeriod(e.createdAt))
                    .toList();

                final balances = <int, Decimal>{};
                for (final acc in accounts) {
                  final open = Decimal.tryParse(acc.openingBalanceDecimal) ?? Decimal.zero;
                  var net = acc.openingSide == 'CREDIT' ? -open : open;
                  for (final e in entries.where((x) => x.accountId == acc.id)) {
                    final amt = Decimal.tryParse(e.amountDecimal) ?? Decimal.zero;
                    net += e.side == 'DEBIT' ? amt : -amt;
                  }
                  balances[acc.id] = net;
                }

                var totalDebit = Decimal.zero;
                var totalCredit = Decimal.zero;
                for (final val in balances.values) {
                  if (val > Decimal.zero) {
                    totalDebit += val;
                  } else if (val < Decimal.zero) {
                    totalCredit += val.abs();
                  }
                }

                return Column(
                  children: [
                    _buildFiltersBar(context),
                    Expanded(
                      child: accounts.isEmpty
                          ? const Center(
                              child: Text('لا توجد حسابات — اضغط (+) لإضافة حساب جديد'),
                            )
                          : ListView.builder(
                              padding: const EdgeInsets.only(bottom: 84),
                              itemCount: accounts.length,
                              itemBuilder: (context, i) {
                                final acc = accounts[i];
                                final net = balances[acc.id] ?? Decimal.zero;
                                final sideLabel = net >= Decimal.zero ? 'مدين' : 'دائن';
                                final sideColor = net >= Decimal.zero
                                    ? const Color(0xFF1565C0)
                                    : const Color(0xFFC62828);

                                return Card(
                                  margin: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
                                  child: ListTile(
                                    onTap: () => _openStatement(context, acc),
                                    leading: CircleAvatar(
                                      backgroundColor: acc.isActive
                                          ? const Color(0xFF1565C0).withOpacity(0.12)
                                          : Colors.grey.shade300,
                                      child: Icon(
                                        acc.isActive ? Icons.account_balance_wallet : Icons.block,
                                        color: acc.isActive ? const Color(0xFF1565C0) : Colors.grey.shade700,
                                      ),
                                    ),
                                    title: Row(
                                      children: [
                                        Expanded(
                                          child: Text(
                                            acc.name,
                                            style: TextStyle(
                                              fontWeight: FontWeight.bold,
                                              decoration: acc.isActive ? null : TextDecoration.lineThrough,
                                            ),
                                          ),
                                        ),
                                        if (!acc.isActive)
                                          const Chip(
                                            label: Text('معطّل', style: TextStyle(fontSize: 11)),
                                            visualDensity: VisualDensity.compact,
                                          ),
                                      ],
                                    ),
                                    subtitle: Text(
                                      'سقف المديونية: ${acc.creditLimitDecimal}'
                                      '${acc.phone.isNotEmpty ? ' • ${acc.phone}' : ''}',
                                    ),
                                    trailing: Row(
                                      mainAxisSize: MainAxisSize.min,
                                      children: [
                                        Column(
                                          mainAxisAlignment: MainAxisAlignment.center,
                                          crossAxisAlignment: CrossAxisAlignment.end,
                                          children: [
                                            Text(
                                              net.abs().toStringAsFixed(2),
                                              style: TextStyle(
                                                fontWeight: FontWeight.bold,
                                                color: sideColor,
                                              ),
                                            ),
                                            Text(
                                              sideLabel,
                                              style: TextStyle(fontSize: 11, color: sideColor),
                                            ),
                                          ],
                                        ),
                                        PopupMenuButton<String>(
                                          onSelected: (action) => _onAccountAction(context, acc, action),
                                          itemBuilder: (_) => [
                                            const PopupMenuItem(
                                              value: 'statement',
                                              child: Text('فتح كشف الحساب'),
                                            ),
                                            const PopupMenuItem(
                                              value: 'voucher',
                                              child: Text('إضافة سند / قيد للحساب'),
                                            ),
                                            PopupMenuItem(
                                              value: 'toggle',
                                              child: Text(acc.isActive ? 'تعطيل الحساب' : 'إعادة تفعيل'),
                                            ),
                                            const PopupMenuItem(
                                              value: 'void',
                                              child: Text('إبطال الحساب وقيوده', style: TextStyle(color: Colors.red)),
                                            ),
                                          ],
                                        ),
                                      ],
                                    ),
                                  ),
                                );
                              },
                            ),
                    ),
                    Container(
                      color: const Color(0xFF1565C0),
                      padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 10),
                      child: Row(
                        children: [
                          Expanded(
                            child: Text(
                              'إجمالي مدين: ${totalDebit.toStringAsFixed(2)}',
                              style: const TextStyle(color: Colors.white, fontWeight: FontWeight.bold),
                            ),
                          ),
                          Expanded(
                            child: Text(
                              'إجمالي دائن: ${totalCredit.toStringAsFixed(2)}',
                              textAlign: TextAlign.end,
                              style: const TextStyle(color: Colors.white, fontWeight: FontWeight.bold),
                            ),
                          ),
                        ],
                      ),
                    ),
                  ],
                );
              },
            );
          },
        ),
      ),
    );
  }

  bool _matchesPeriod(String isoDate) {
    if (_periodFilter == 'ALL') return true;
    final dt = DateTime.tryParse(isoDate);
    if (dt == null) return true;
    final now = DateTime.now();
    if (_periodFilter == 'DAILY') {
      return dt.year == now.year && dt.month == now.month && dt.day == now.day;
    }
    if (_periodFilter == 'MONTHLY') {
      return dt.year == now.year && dt.month == now.month;
    }
    if (_periodFilter == 'YEARLY') {
      return dt.year == now.year;
    }
    return !dt.isBefore(_fromDate) && !dt.isAfter(_toDate);
  }

  Widget _buildFiltersBar(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.all(8),
      child: Column(
        children: [
          SingleChildScrollView(
            scrollDirection: Axis.horizontal,
            child: Row(
              children: [
                _periodChip('ALL', 'الجميع'),
                const SizedBox(width: 6),
                _periodChip('DAILY', 'يومي'),
                const SizedBox(width: 6),
                _periodChip('MONTHLY', 'شهري'),
                const SizedBox(width: 6),
                _periodChip('YEARLY', 'سنوي'),
                const SizedBox(width: 10),
                DropdownButton<String>(
                  value: _sortOrder,
                  items: const [
                    DropdownMenuItem(value: 'ASC', child: Text('↑ تصاعدي')),
                    DropdownMenuItem(value: 'DESC', child: Text('↓ تنازلي')),
                  ],
                  onChanged: (v) => setState(() => _sortOrder = v ?? 'ASC'),
                ),
              ],
            ),
          ),
          const SizedBox(height: 6),
          Row(
            children: [
              Expanded(
                child: OutlinedButton(
                  onPressed: () async {
                    final picked = await showDatePicker(
                      context: context,
                      initialDate: _fromDate,
                      firstDate: DateTime(2020),
                      lastDate: DateTime(2035),
                    );
                    if (picked != null) setState(() => _fromDate = picked);
                  },
                  child: Text('من: ${_fmtDate(_fromDate)}'),
                ),
              ),
              const SizedBox(width: 8),
              Expanded(
                child: OutlinedButton(
                  onPressed: () async {
                    final picked = await showDatePicker(
                      context: context,
                      initialDate: _toDate,
                      firstDate: DateTime(2020),
                      lastDate: DateTime(2035),
                    );
                    if (picked != null) setState(() => _toDate = picked);
                  },
                  child: Text('إلى: ${_fmtDate(_toDate)}'),
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }

  Widget _periodChip(String key, String label) {
    return ChoiceChip(
      label: Text(label),
      selected: _periodFilter == key,
      onSelected: (_) => setState(() => _periodFilter = key),
    );
  }

  String _fmtDate(DateTime d) =>
      '${d.day.toString().padLeft(2, '0')}/${d.month.toString().padLeft(2, '0')}/${d.year}';

  void _openStatement(BuildContext context, Account acc) {
    Navigator.push(
      context,
      MaterialPageRoute(
        builder: (_) => AccountStatementScreen(db: widget.db, account: acc),
      ),
    );
  }

  Future<void> _onAccountAction(BuildContext context, Account acc, String action) async {
    if (action == 'statement') {
      _openStatement(context, acc);
      return;
    }
    if (action == 'voucher') {
      await VoucherAndInvoiceSheets.openNewVoucherDialog(
        context,
        widget.db,
        initialModuleKey: acc.moduleKey,
        initialAccountId: acc.id,
      );
      return;
    }
    if (action == 'toggle') {
      await widget.db.setAccountActive(acc.id, !acc.isActive);
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text(acc.isActive ? 'تم تعطيل الحساب' : 'تم إعادة تفعيل الحساب')),
      );
      return;
    }
    if (action == 'void') {
      final confirm = await showDialog<bool>(
        context: context,
        builder: (ctx) => Directionality(
          textDirection: TextDirection.rtl,
          child: AlertDialog(
            title: const Text('تأكيد الإبطال الآمن'),
            content: Text('سيتم تعطيل "${acc.name}" وإبطال قيوده دون حذف تاريخي. هل تتابع؟'),
            actions: [
              TextButton(onPressed: () => Navigator.pop(ctx, false), child: const Text('إلغاء')),
              ElevatedButton(
                style: ElevatedButton.styleFrom(backgroundColor: Colors.red, foregroundColor: Colors.white),
                onPressed: () => Navigator.pop(ctx, true),
                child: const Text('إبطال'),
              ),
            ],
          ),
        ),
      );
      if (confirm == true) {
        await widget.db.voidAccountSafely(acc.id);
      }
    }
  }

  Future<void> _openAddAccountDialog(BuildContext context) async {
    final nameCtrl = TextEditingController();
    final phoneCtrl = TextEditingController();
    final limitCtrl = TextEditingController(text: '0.00');
    final openCtrl = TextEditingController(text: '0.00');
    String openingSide = 'DEBIT';

    await showDialog(
      context: context,
      builder: (ctx) => Directionality(
        textDirection: TextDirection.rtl,
        child: StatefulBuilder(
          builder: (ctx, setLocal) => AlertDialog(
            title: Text('إضافة حساب (${widget.title})'),
            content: SingleChildScrollView(
              child: Column(
                mainAxisSize: MainAxisSize.min,
                children: [
                  TextField(controller: nameCtrl, decoration: const InputDecoration(labelText: 'اسم الحساب')),
                  TextField(controller: phoneCtrl, keyboardType: TextInputType.phone, decoration: const InputDecoration(labelText: 'رقم الجوال')),
                  TextField(
                    controller: limitCtrl,
                    keyboardType: const TextInputType.numberWithOptions(decimal: true),
                    decoration: const InputDecoration(labelText: 'سقف المديونية'),
                  ),
                  TextField(
                    controller: openCtrl,
                    keyboardType: const TextInputType.numberWithOptions(decimal: true),
                    decoration: const InputDecoration(labelText: 'الرصيد الافتتاحي'),
                  ),
                  Row(
                    children: [
                      Expanded(
                        child: RadioListTile<String>(
                          title: const Text('مدين'),
                          value: 'DEBIT',
                          groupValue: openingSide,
                          onChanged: (v) => setLocal(() => openingSide = v ?? 'DEBIT'),
                        ),
                      ),
                      Expanded(
                        child: RadioListTile<String>(
                          title: const Text('دائن'),
                          value: 'CREDIT',
                          groupValue: openingSide,
                          onChanged: (v) => setLocal(() => openingSide = v ?? 'CREDIT'),
                        ),
                      ),
                    ],
                  ),
                ],
              ),
            ),
            actions: [
              TextButton(onPressed: () => Navigator.pop(ctx), child: const Text('إغلاق')),
              ElevatedButton(
                onPressed: () async {
                  final name = nameCtrl.text.trim();
                  if (name.isEmpty) return;
                  final open = Decimal.tryParse(openCtrl.text.trim()) ?? Decimal.zero;
                  final limit = Decimal.tryParse(limitCtrl.text.trim()) ?? Decimal.zero;
                  await widget.db.insertAccount(
                    AccountsCompanion.insert(
                      moduleKey: widget.moduleKey,
                      name: name,
                      phone: drift.Value(phoneCtrl.text.trim()),
                      creditLimitDecimal: drift.Value(limit.toString()),
                      openingBalanceDecimal: drift.Value(open.toString()),
                      openingSide: drift.Value(openingSide),
                      createdAt: DateTime.now().toIso8601String(),
                    ),
                  );
                  if (ctx.mounted) Navigator.pop(ctx);
                },
                child: const Text('حفظ'),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class AccountStatementScreen extends StatelessWidget {
  final AppDatabase db;
  final Account account;

  const AccountStatementScreen({super.key, required this.db, required this.account});

  @override
  Widget build(BuildContext context) {
    final open = Decimal.tryParse(account.openingBalanceDecimal) ?? Decimal.zero;
    var running = account.openingSide == 'CREDIT' ? -open : open;

    return Directionality(
      textDirection: TextDirection.rtl,
      child: Scaffold(
        appBar: AppBar(
          backgroundColor: const Color(0xFF1565C0),
          foregroundColor: Colors.white,
          title: Text('كشف حساب: ${account.name}'),
          actions: [
            IconButton(
              icon: const Icon(Icons.add_card),
              tooltip: 'إضافة سند / قيد',
              onPressed: () => VoucherAndInvoiceSheets.openNewVoucherDialog(
                context,
                db,
                initialModuleKey: account.moduleKey,
                initialAccountId: account.id,
              ),
            ),
          ],
        ),
        body: StreamBuilder<List<LedgerEntry>>(
          stream: db.watchAccountEntries(account.id),
          builder: (context, snap) {
            final entries = snap.data ?? const [];
            running = account.openingSide == 'CREDIT' ? -open : open;

            return Column(
              children: [
                ListTile(
                  tileColor: Colors.blue.shade50,
                  title: const Text('الرصيد الافتتاحي'),
                  trailing: Text(
                    '${open.toStringAsFixed(2)} (${account.openingSide == 'CREDIT' ? 'دائن' : 'مدين'})',
                    style: const TextStyle(fontWeight: FontWeight.bold),
                  ),
                ),
                Expanded(
                  child: entries.isEmpty
                      ? const Center(child: Text('لا توجد حركات مسجلة على هذا الحساب'))
                      : ListView.builder(
                          itemCount: entries.length,
                          itemBuilder: (ctx, i) {
                            final e = entries[i];
                            final amt = Decimal.tryParse(e.amountDecimal) ?? Decimal.zero;
                            running += e.side == 'DEBIT' ? amt : -amt;
                            final isDebit = e.side == 'DEBIT';
                            return ListTile(
                              title: Text(e.title),
                              subtitle: Text(
                                '${e.entryType} • ${e.currencyCode} • ${e.createdAt.split('T').first}',
                              ),
                              trailing: Row(
                                mainAxisSize: MainAxisSize.min,
                                children: [
                                  Column(
                                    mainAxisAlignment: MainAxisAlignment.center,
                                    crossAxisAlignment: CrossAxisAlignment.end,
                                    children: [
                                      Text(
                                        '${amt.toStringAsFixed(2)} (${isDebit ? 'مدين' : 'دائن'})',
                                        style: TextStyle(
                                          color: isDebit ? const Color(0xFF1565C0) : const Color(0xFFC62828),
                                          fontWeight: FontWeight.bold,
                                        ),
                                      ),
                                      Text(
                                        'الرصيد: ${running.abs().toStringAsFixed(2)} ${running >= Decimal.zero ? 'مدين' : 'دائن'}',
                                        style: const TextStyle(fontSize: 11),
                                      ),
                                    ],
                                  ),
                                  IconButton(
                                    icon: const Icon(Icons.block, size: 20, color: Colors.red),
                                    tooltip: 'إبطال الحركة',
                                    onPressed: () async => db.voidLedgerEntry(e.id),
                                  ),
                                ],
                              ),
                            );
                          },
                        ),
                ),
              ],
            );
          },
        ),
      ),
    );
  }
}
