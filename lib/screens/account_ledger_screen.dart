import 'package:decimal/decimal.dart';
import 'package:drift/drift.dart' as drift;
import 'package:flutter/material.dart';
import '../database/app_database.dart';

class AccountLedgerScreen extends StatefulWidget {
  final AppDatabase db;
  final String moduleKey;
  final String title;

  const AccountLedgerScreen({
    super.key,
    required this.db,
    required this.moduleKey,
    required this.title,
  });

  @override
  State<AccountLedgerScreen> createState() => _AccountLedgerScreenState();
}

class _AccountLedgerScreenState extends State<AccountLedgerScreen> {
  String _period = 'ALL';
  String _currencyCode = 'LOCAL';
  bool _ascending = true;
  String _searchQuery = '';
  DateTime _fromDate = DateTime(DateTime.now().year, 1, 1);
  DateTime _toDate = DateTime(DateTime.now().year + 1, 1, 1);

  bool get _isEmployees => widget.moduleKey == 'employees';
  bool get _isCashBanks => widget.moduleKey == 'cash_banks';
  bool get _isPurchases => widget.moduleKey == 'purchases';

  @override
  Widget build(BuildContext context) {
    return Directionality(
      textDirection: TextDirection.rtl,
      child: Scaffold(
        appBar: AppBar(
          backgroundColor: const Color(0xFF1565C0),
          foregroundColor: Colors.white,
          title: Text(widget.title),
          actions: [
            IconButton(
              icon: const Icon(Icons.search),
              onPressed: _openSearchDialog,
            ),
            if (_isEmployees)
              IconButton(
                icon: const Icon(Icons.payments_outlined),
                tooltip: 'تكوين قيد رواتب الموظفين',
                onPressed: () => _openPayrollDialog(context),
              ),
          ],
        ),
        floatingActionButton: FloatingActionButton(
          backgroundColor: const Color(0xFFD500F9),
          foregroundColor: Colors.white,
          onPressed: () => _openAddAccountSheet(context),
          child: const Icon(Icons.add),
        ),
        body: StreamBuilder<List<Account>>(
          stream: widget.db.watchAccountsByModule(widget.moduleKey),
          builder: (context, accSnap) {
            return StreamBuilder<List<LedgerEntry>>(
              stream: widget.db.watchAllEntries(),
              builder: (context, entrySnap) {
                final accounts = (accSnap.data ?? const []).where((a) {
                  if (_searchQuery.isEmpty) return true;
                  return a.name.contains(_searchQuery) || a.phone.contains(_searchQuery);
                }).toList();

                final allEntries = (entrySnap.data ?? const []).where((e) {
                  if (e.moduleKey != widget.moduleKey) return false;
                  if (e.currencyCode != _currencyCode && _currencyCode != 'ALL') {
                    return false;
                  }
                  final dt = DateTime.tryParse(e.createdAt) ?? DateTime.now();
                  final now = DateTime.now();
                  if (_period == 'DAY' &&
                      (dt.year != now.year || dt.month != now.month || dt.day != now.day)) {
                    return false;
                  }
                  if (_period == 'MONTH' && (dt.year != now.year || dt.month != now.month)) {
                    return false;
                  }
                  if (_period == 'YEAR' && dt.year != now.year) {
                    return false;
                  }
                  return !dt.isBefore(_fromDate) && !dt.isAfter(_toDate);
                }).toList();

                allEntries.sort((a, b) => _ascending
                    ? a.createdAt.compareTo(b.createdAt)
                    : b.createdAt.compareTo(a.createdAt));

                var totalCredit = Decimal.zero; // له
                var totalDebit = Decimal.zero; // عليه

                for (final acc in accounts) {
                  final open = Decimal.tryParse(acc.openingBalanceDecimal) ?? Decimal.zero;
                  if (acc.openingSide == 'CREDIT') {
                    totalCredit += open;
                  } else {
                    totalDebit += open;
                  }
                }

                for (final e in allEntries) {
                  final val = Decimal.tryParse(e.amountDecimal) ?? Decimal.zero;
                  if (e.side == 'CREDIT') {
                    totalCredit += val;
                  } else {
                    totalDebit += val;
                  }
                }

                final netBalance = totalCredit - totalDebit;

                return Column(
                  children: [
                    _buildFiltersBar(context),
                    if (_isCashBanks)
                      _buildSubBucketsCard(
                        context,
                        const [
                          ('CASH', 'الصندوق'),
                          ('BANK', 'البنك'),
                          ('REMIT_FEE', 'عمولة الحوالات'),
                        ],
                        allEntries,
                      ),
                    if (_isPurchases)
                      _buildSubBucketsCard(
                        context,
                        const [
                          ('CASH_PURCHASE', 'مشتريات نقدا'),
                          ('RETURN_CASH_PURCHASE', 'مرتجع مشتريات نقدا'),
                          ('CREDIT_PURCHASE', 'مشتريات اجل'),
                          ('RETURN_CREDIT_PURCHASE', 'مرتجع مشتريات اجل'),
                        ],
                        allEntries,
                      ),
                    Expanded(
                      child: accounts.isEmpty
                          ? const Center(
                              child: Text('لا توجد حسابات مضافة بعد — اضغط (+) للإضافة'),
                            )
                          : ListView.builder(
                              padding: const EdgeInsets.only(bottom: 84),
                              itemCount: accounts.length,
                              itemBuilder: (context, i) {
                                final acc = accounts[i];
                                final open =
                                    Decimal.tryParse(acc.openingBalanceDecimal) ?? Decimal.zero;
                                var bal = acc.openingSide == 'CREDIT' ? open : -open;
                                for (final e in allEntries.where((x) => x.accountId == acc.id)) {
                                  final v = Decimal.tryParse(e.amountDecimal) ?? Decimal.zero;
                                  bal += e.side == 'CREDIT' ? v : -v;
                                }
                                return Card(
                                  margin: const EdgeInsets.symmetric(horizontal: 10, vertical: 5),
                                  child: ListTile(
                                    leading: Text(
                                      bal.toStringAsFixed(2),
                                      style: TextStyle(
                                        color: bal < Decimal.zero
                                            ? Colors.red
                                            : Colors.green.shade800,
                                        fontWeight: FontWeight.bold,
                                      ),
                                    ),
                                    title: Text(
                                      acc.name,
                                      style: const TextStyle(fontWeight: FontWeight.bold),
                                    ),
                                    subtitle: Text(
                                      _isEmployees
                                          ? 'الراتب: ${acc.salaryDecimal} • سقف المديونية: ${acc.creditLimitDecimal}'
                                          : 'سقف المديونية: ${acc.creditLimitDecimal}',
                                    ),
                                  ),
                                );
                              },
                            ),
                    ),
                    _buildBottomSummary(totalCredit, totalDebit, netBalance),
                  ],
                );
              },
            );
          },
        ),
      ),
    );
  }

  Widget _buildFiltersBar(BuildContext context) {
    String fmt(DateTime d) =>
        '${d.day.toString().padLeft(2, '0')}/${d.month.toString().padLeft(2, '0')}/${d.year}';

    return Container(
      color: const Color(0xFFF4F7FB),
      padding: const EdgeInsets.all(8),
      child: Column(
        children: [
          Wrap(
            spacing: 6,
            children: [
              ChoiceChip(
                label: const Text('يومي'),
                selected: _period == 'DAY',
                onSelected: (_) => setState(() => _period = 'DAY'),
              ),
              ChoiceChip(
                label: const Text('شهري'),
                selected: _period == 'MONTH',
                onSelected: (_) => setState(() => _period = 'MONTH'),
              ),
              ChoiceChip(
                label: const Text('سنوي'),
                selected: _period == 'YEAR',
                onSelected: (_) => setState(() => _period = 'YEAR'),
              ),
              ChoiceChip(
                label: const Text('الجميع'),
                selected: _period == 'ALL',
                onSelected: (_) => setState(() => _period = 'ALL'),
              ),
            ],
          ),
          Row(
            children: [
              Expanded(
                child: DropdownButton<String>(
                  isExpanded: true,
                  value: _currencyCode,
                  items: const [
                    DropdownMenuItem(value: 'LOCAL', child: Text('عمله محليه')),
                    DropdownMenuItem(value: 'SAR', child: Text('ريال سعودي')),
                    DropdownMenuItem(value: 'USD', child: Text('دولار')),
                    DropdownMenuItem(value: 'ALL', child: Text('كل العملات')),
                  ],
                  onChanged: (v) => setState(() => _currencyCode = v ?? 'LOCAL'),
                ),
              ),
              TextButton.icon(
                onPressed: () => setState(() => _ascending = !_ascending),
                icon: Icon(_ascending ? Icons.arrow_upward : Icons.arrow_downward),
                label: Text(_ascending ? 'تصاعدي' : 'تنازلي'),
              ),
            ],
          ),
          Row(
            children: [
              Expanded(
                child: OutlinedButton(
                  onPressed: () async {
                    final picked = await showDatePicker(
                      context: context,
                      initialDate: _fromDate,
                      firstDate: DateTime(2000),
                      lastDate: DateTime(2100),
                    );
                    if (picked != null) setState(() => _fromDate = picked);
                  },
                  child: Text('من: ${fmt(_fromDate)}'),
                ),
              ),
              const SizedBox(width: 6),
              Expanded(
                child: OutlinedButton(
                  onPressed: () async {
                    final picked = await showDatePicker(
                      context: context,
                      initialDate: _toDate,
                      firstDate: DateTime(2000),
                      lastDate: DateTime(2100),
                    );
                    if (picked != null) setState(() => _toDate = picked);
                  },
                  child: Text('إلى: ${fmt(_toDate)}'),
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }

  Widget _buildSubBucketsCard(
    BuildContext context,
    List<(String, String)> buckets,
    List<LedgerEntry> entries,
  ) {
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 6),
      child: Column(
        children: buckets.map((b) {
          var sum = Decimal.zero;
          for (final e in entries.where((x) => x.subBucket == b.$1)) {
            final v = Decimal.tryParse(e.amountDecimal) ?? Decimal.zero;
            sum += e.side == 'CREDIT' ? v : -v;
          }
          return Card(
            margin: const EdgeInsets.only(bottom: 6),
            child: ListTile(
              leading: Text(
                sum.toStringAsFixed(2),
                style: const TextStyle(color: Colors.red, fontWeight: FontWeight.bold),
              ),
              title: Text(b.$2),
              trailing: const Icon(Icons.expand_more),
            ),
          );
        }).toList(),
      ),
    );
  }

  Widget _buildBottomSummary(Decimal lah, Decimal alayh, Decimal balance) {
    return Container(
      color: const Color(0xFF1565C0),
      padding: const EdgeInsets.symmetric(vertical: 8, horizontal: 12),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          _SummaryBox('له', lah.toStringAsFixed(2)),
          _SummaryBox('عليه', alayh.toStringAsFixed(2)),
          _SummaryBox('الرصيد', balance.toStringAsFixed(2)),
        ],
      ),
    );
  }

  void _openSearchDialog() {
    final ctrl = TextEditingController(text: _searchQuery);
    showDialog(
      context: context,
      builder: (ctx) => Directionality(
        textDirection: TextDirection.rtl,
        child: AlertDialog(
          title: const Text('بحث في الحسابات'),
          content: TextField(
            controller: ctrl,
            decoration: const InputDecoration(hintText: 'الاسم أو رقم الهاتف'),
          ),
          actions: [
            TextButton(onPressed: () => Navigator.pop(ctx), child: const Text('إغلاق')),
            ElevatedButton(
              onPressed: () {
                setState(() => _searchQuery = ctrl.text.trim());
                Navigator.pop(ctx);
              },
              child: const Text('بحث'),
            ),
          ],
        ),
      ),
    );
  }

  void _openAddAccountSheet(BuildContext context) {
    final nameCtrl = TextEditingController();
    final phoneCtrl = TextEditingController();
    final limitCtrl = TextEditingController(text: '0.00');
    final openBalCtrl = TextEditingController(text: '0.00');
    final salaryCtrl = TextEditingController(text: '0.00');
    final addressCtrl = TextEditingController();
    final taxCtrl = TextEditingController();
    String openingSide = 'DEBIT';
    String channel = 'WHATSAPP';

    showDialog(
      context: context,
      builder: (ctx) => Directionality(
        textDirection: TextDirection.rtl,
        child: StatefulBuilder(
          builder: (ctx, setLocal) => AlertDialog(
            title: Text(_isCashBanks ? 'إضافة صندوق جديد' : 'إضافة حساب جديد'),
            content: SingleChildScrollView(
              child: Column(
                mainAxisSize: MainAxisSize.min,
                children: [
                  TextField(
                    controller: nameCtrl,
                    decoration: const InputDecoration(labelText: 'الاسم'),
                  ),
                  if (_isEmployees)
                    TextField(
                      controller: salaryCtrl,
                      keyboardType: const TextInputType.numberWithOptions(decimal: true),
                      decoration: const InputDecoration(labelText: 'الراتب'),
                    ),
                  TextField(
                    controller: phoneCtrl,
                    keyboardType: TextInputType.phone,
                    decoration: const InputDecoration(labelText: 'رقم التلفون'),
                  ),
                  if (!_isCashBanks)
                    TextField(
                      controller: limitCtrl,
                      keyboardType: const TextInputType.numberWithOptions(decimal: true),
                      decoration: const InputDecoration(labelText: 'سقف المديونية'),
                    ),
                  TextField(
                    controller: openBalCtrl,
                    keyboardType: const TextInputType.numberWithOptions(decimal: true),
                    decoration: const InputDecoration(labelText: 'الرصيد الافتتاحي'),
                  ),
                  Row(
                    children: [
                      Expanded(
                        child: RadioListTile<String>(
                          title: const Text('عليه'),
                          value: 'DEBIT',
                          groupValue: openingSide,
                          onChanged: (v) => setLocal(() => openingSide = v ?? 'DEBIT'),
                        ),
                      ),
                      Expanded(
                        child: RadioListTile<String>(
                          title: const Text('له'),
                          value: 'CREDIT',
                          groupValue: openingSide,
                          onChanged: (v) => setLocal(() => openingSide = v ?? 'CREDIT'),
                        ),
                      ),
                    ],
                  ),
                  Row(
                    children: [
                      Expanded(
                        child: RadioListTile<String>(
                          title: const Text('واتساب'),
                          value: 'WHATSAPP',
                          groupValue: channel,
                          onChanged: (v) => setLocal(() => channel = v ?? 'WHATSAPP'),
                        ),
                      ),
                      Expanded(
                        child: RadioListTile<String>(
                          title: const Text('SMS'),
                          value: 'SMS',
                          groupValue: channel,
                          onChanged: (v) => setLocal(() => channel = v ?? 'SMS'),
                        ),
                      ),
                    ],
                  ),
                  TextField(
                    controller: addressCtrl,
                    decoration: const InputDecoration(labelText: 'العنوان'),
                  ),
                  TextField(
                    controller: taxCtrl,
                    decoration: const InputDecoration(labelText: 'الرقم الضريبي'),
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
                  await widget.db.insertAccount(
                    AccountsCompanion.insert(
                      moduleKey: widget.moduleKey,
                      name: name,
                      phone: drift.Value(phoneCtrl.text.trim()),
                      creditLimitDecimal: drift.Value(
                        (Decimal.tryParse(limitCtrl.text.trim()) ?? Decimal.zero).toString(),
                      ),
                      openingBalanceDecimal: drift.Value(
                        (Decimal.tryParse(openBalCtrl.text.trim()) ?? Decimal.zero).toString(),
                      ),
                      openingSide: drift.Value(openingSide),
                      messageChannel: drift.Value(channel),
                      address: drift.Value(addressCtrl.text.trim()),
                      taxNumber: drift.Value(taxCtrl.text.trim()),
                      salaryDecimal: drift.Value(
                        (Decimal.tryParse(salaryCtrl.text.trim()) ?? Decimal.zero).toString(),
                      ),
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

  void _openPayrollDialog(BuildContext context) {
    int month = 1;
    final detailsCtrl = TextEditingController(text: 'راتب شهر 1');
    String actionMode = 'POST';

    showDialog(
      context: context,
      builder: (ctx) => Directionality(
        textDirection: TextDirection.rtl,
        child: StatefulBuilder(
          builder: (ctx, setLocal) => AlertDialog(
            title: const Text('تكوين قيد رواتب الموظفين'),
            content: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                Row(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    IconButton(
                      onPressed: () => setLocal(() {
                        if (month > 1) month--;
                        detailsCtrl.text = 'راتب شهر $month';
                      }),
                      icon: const Icon(Icons.remove_circle),
                    ),
                    Text('الشهر: $month', style: const TextStyle(fontWeight: FontWeight.bold)),
                    IconButton(
                      onPressed: () => setLocal(() {
                        if (month < 12) month++;
                        detailsCtrl.text = 'راتب شهر $month';
                      }),
                      icon: const Icon(Icons.add_circle),
                    ),
                  ],
                ),
                TextField(
                  controller: detailsCtrl,
                  decoration: const InputDecoration(labelText: 'التفاصيل'),
                ),
                RadioListTile<String>(
                  title: const Text('تكوين قيد راتب'),
                  value: 'POST',
                  groupValue: actionMode,
                  onChanged: (v) => setLocal(() => actionMode = v ?? 'POST'),
                ),
                RadioListTile<String>(
                  title: const Text('إلغاء قيد راتب'),
                  value: 'CANCEL',
                  groupValue: actionMode,
                  onChanged: (v) => setLocal(() => actionMode = v ?? 'CANCEL'),
                ),
              ],
            ),
            actions: [
              TextButton(onPressed: () => Navigator.pop(ctx), child: const Text('إغلاق')),
              ElevatedButton(
                onPressed: () async {
                  final employees = await widget.db.watchAccountsByModule('employees').first;
                  final nowIso = DateTime.now().toIso8601String();
                  final lines = <LedgerEntriesCompanion>[];
                  for (final emp in employees) {
                    final sal = Decimal.tryParse(emp.salaryDecimal) ?? Decimal.zero;
                    if (sal <= Decimal.zero) continue;
                    lines.add(
                      LedgerEntriesCompanion.insert(
                        idempotencyKey:
                            'PAYROLL_${actionMode}_${DateTime.now().year}_M${month}_E${emp.id}',
                        moduleKey: 'employees',
                        accountId: drift.Value(emp.id),
                        entryType: const drift.Value('PAYROLL'),
                        currencyCode: drift.Value(
                          _currencyCode == 'ALL' ? 'LOCAL' : _currencyCode,
                        ),
                        title: '${detailsCtrl.text.trim()} - ${emp.name}',
                        side: actionMode == 'POST' ? 'CREDIT' : 'DEBIT',
                        amountDecimal: sal.toString(),
                        createdAt: nowIso,
                      ),
                    );
                  }
                  if (lines.isNotEmpty) {
                    await widget.db.insertMultiJournalLines(lines);
                  }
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

class _SummaryBox extends StatelessWidget {
  final String label;
  final String value;
  const _SummaryBox(this.label, this.value);

  @override
  Widget build(BuildContext context) {
    return Column(
      mainAxisSize: MainAxisSize.min,
      children: [
        Text(label, style: const TextStyle(color: Colors.white70, fontSize: 12)),
        Text(value, style: const TextStyle(color: Colors.white, fontWeight: FontWeight.bold)),
      ],
    );
  }
}
