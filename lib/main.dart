import 'dart:io';

import 'package:drift/drift.dart' as drift;
import 'package:flutter/material.dart';
import 'package:path/path.dart' as p;
import 'package:path_provider/path_provider.dart';

import 'database/app_database.dart';
import 'screens/account_ledger_screen.dart';
import 'screens/drawer_reports_screens.dart';
import 'screens/settings_screen.dart';
import 'screens/voucher_and_invoice_sheets.dart';

void main() {
  WidgetsFlutterBinding.ensureInitialized();
  final db = AppDatabase();
  runApp(ClothingErpApp(db: db));
}

class ClothingErpApp extends StatelessWidget {
  final AppDatabase db;
  const ClothingErpApp({super.key, required this.db});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      debugShowCheckedModeBanner: false,
      title: 'نظام محاسبي متكامل',
      theme: ThemeData(
        useMaterial3: true,
        colorSchemeSeed: const Color(0xFF1565C0),
        fontFamily: 'Roboto',
      ),
      home: DashboardHomeScreen(db: db),
    );
  }
}

class DashboardHomeScreen extends StatefulWidget {
  final AppDatabase db;
  const DashboardHomeScreen({super.key, required this.db});

  @override
  State<DashboardHomeScreen> createState() => _DashboardHomeScreenState();
}

class _DashboardHomeScreenState extends State<DashboardHomeScreen> {
  final List<_QuickAction> _topActions = const [
    _QuickAction('سند جديد', Icons.note_add, Color(0xFF1565C0)),
    _QuickAction('قيد متعدد', Icons.post_add, Color(0xFF00838F)),
    _QuickAction('فاتورة بيع نقداً', Icons.point_of_sale, Color(0xFF2E7D32)),
    _QuickAction('فاتورة جديدة', Icons.receipt_long, Color(0xFF3949AB)),
    _QuickAction('حوالة جديدة', Icons.send, Color(0xFFEF6C00)),
    _QuickAction('عروض / طلبيات', Icons.request_quote, Color(0xFF6A1B9A)),
    _QuickAction('صرف عملات', Icons.currency_exchange, Color(0xFF00695C)),
    _QuickAction('بحث كشف حساب', Icons.manage_search, Color(0xFF455A64)),
  ];

  final List<_ModuleTile> _modules = const [
    _ModuleTile('العملاء', 'customers', Icons.people, Color(0xFF29B6F6)),
    _ModuleTile('الموردين', 'suppliers', Icons.local_shipping, Color(0xFFEC407A)),
    _ModuleTile('الموظفين', 'employees', Icons.badge, Color(0xFF7E57C2)),
    _ModuleTile('المصاريف', 'expenses', Icons.payments, Color(0xFFEF5350)),
    _ModuleTile('المبيعات', 'sales', Icons.storefront, Color(0xFF66BB6A)),
    _ModuleTile('المشتريات', 'purchases', Icons.shopping_bag, Color(0xFFFFA726)),
    _ModuleTile('الديون', 'debts', Icons.account_balance_wallet, Color(0xFF8D6E63)),
    _ModuleTile('الصناديق والبنوك', 'cash_banks', Icons.account_balance, Color(0xFF26A69A)),
  ];

  @override
  Widget build(BuildContext context) {
    return Directionality(
      textDirection: TextDirection.rtl,
      child: PopScope(
        canPop: false,
        onPopInvokedWithResult: (didPop, _) async {
          if (didPop) return;
          await _handleExitWithBackupReminder();
        },
        child: Scaffold(
          backgroundColor: const Color(0xFFF3F6FA),
          appBar: AppBar(
            backgroundColor: const Color(0xFF1565C0),
            foregroundColor: Colors.white,
            title: StreamBuilder<AppSetting?>(
              stream: widget.db.watchSettings(),
              builder: (_, snap) {
                final name = snap.data?.storeNameAr.trim() ?? '';
                return Text(name.isEmpty ? 'نظام محاسبي متكامل' : name);
              },
            ),
            actions: [
              IconButton(
                icon: const Icon(Icons.settings),
                tooltip: 'الإعدادات',
                onPressed: () => Navigator.push(
                  context,
                  MaterialPageRoute(builder: (_) => SettingsScreen(db: widget.db)),
                ),
              ),
              PopupMenuButton<String>(
                onSelected: (val) async {
                  if (val == 'backup') {
                    await BackupCenter.openSaveBackupDialog(context, widget.db);
                  } else if (val == 'restore') {
                    await BackupCenter.openRestoreBackupDialog(context, widget.db);
                  } else if (val == 'items') {
                    Navigator.push(
                      context,
                      MaterialPageRoute(builder: (_) => ItemsCatalogScreen(db: widget.db)),
                    );
                  } else if (val == 'reset') {
                    await _confirmSoftReset();
                  }
                },
                itemBuilder: (_) => const [
                  PopupMenuItem(value: 'backup', child: Text('حفظ نسخة احتياطية')),
                  PopupMenuItem(value: 'restore', child: Text('استعادة نسخة احتياطية')),
                  PopupMenuItem(value: 'items', child: Text('ملف الأصناف')),
                  PopupMenuItem(value: 'reset', child: Text('تصفير وإعادة ضبط')),
                ],
              ),
            ],
          ),
          drawer: AppDrawerMenu(
            db: widget.db,
            onResetLocalData: _confirmSoftReset,
          ),
          body: Column(
            children: [
              SizedBox(
                height: 92,
                child: ListView.separated(
                  scrollDirection: Axis.horizontal,
                  padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 10),
                  itemCount: _topActions.length,
                  separatorBuilder: (_, __) => const SizedBox(width: 8),
                  itemBuilder: (context, i) {
                    final a = _topActions[i];
                    return InkWell(
                      onTap: () => _onTopActionTap(i),
                      borderRadius: BorderRadius.circular(12),
                      child: Container(
                        width: 96,
                        padding: const EdgeInsets.all(8),
                        decoration: BoxDecoration(
                          color: Colors.white,
                          borderRadius: BorderRadius.circular(12),
                          border: Border.all(color: a.color.withValues(alpha: 0.35)),
                        ),
                        child: Column(
                          mainAxisAlignment: MainAxisAlignment.center,
                          children: [
                            Icon(a.icon, color: a.color, size: 24),
                            const SizedBox(height: 4),
                            Text(
                              a.label,
                              maxLines: 1,
                              overflow: TextOverflow.ellipsis,
                              style: const TextStyle(fontSize: 11, fontWeight: FontWeight.w600),
                            ),
                          ],
                        ),
                      ),
                    );
                  },
                ),
              ),
              Expanded(
                child: GridView.builder(
                  padding: const EdgeInsets.all(12),
                  gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
                    crossAxisCount: 2,
                    crossAxisSpacing: 12,
                    mainAxisSpacing: 12,
                    childAspectRatio: 1.25,
                  ),
                  itemCount: _modules.length,
                  itemBuilder: (context, i) {
                    final m = _modules[i];
                    return Card(
                      elevation: 2,
                      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
                      child: InkWell(
                        borderRadius: BorderRadius.circular(16),
                        onTap: () => Navigator.push(
                          context,
                          MaterialPageRoute(
                            builder: (_) => AccountLedgerScreen(
                              db: widget.db,
                              moduleKey: m.key,
                              title: m.title,
                            ),
                          ),
                        ),
                        child: Column(
                          mainAxisAlignment: MainAxisAlignment.center,
                          children: [
                            CircleAvatar(
                              radius: 26,
                              backgroundColor: m.color.withValues(alpha: 0.16),
                              child: Icon(m.icon, color: m.color, size: 30),
                            ),
                            const SizedBox(height: 10),
                            Text(
                              m.title,
                              style: const TextStyle(fontSize: 16, fontWeight: FontWeight.bold),
                            ),
                          ],
                        ),
                      ),
                    );
                  },
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  Future<void> _onTopActionTap(int index) async {
    switch (index) {
      case 0:
        await VoucherAndInvoiceSheets.openNewVoucherDialog(context, widget.db);
        break;
      case 1:
        await VoucherAndInvoiceSheets.openMultiJournalDialog(context, widget.db);
        break;
      case 2:
        await VoucherAndInvoiceSheets.openInvoiceDialog(
          context,
          widget.db,
          documentType: 'INVOICE',
          kind: 'SALE',
        );
        break;
      case 3:
        await VoucherAndInvoiceSheets.openInvoiceDialog(
          context,
          widget.db,
          documentType: 'INVOICE',
          kind: 'PURCHASE',
        );
        break;
      case 4:
        await VoucherAndInvoiceSheets.openRemittanceDialog(context, widget.db);
        break;
      case 5:
        await VoucherAndInvoiceSheets.openInvoiceDialog(
          context,
          widget.db,
          documentType: 'QUOTE',
          kind: 'QUOTE',
        );
        break;
      case 6:
        await VoucherAndInvoiceSheets.openFxExchangeDialog(context, widget.db);
        break;
      case 7:
        if (!mounted) return;
        Navigator.push(
          context,
          MaterialPageRoute(
            builder: (_) => AccountLedgerScreen(
              db: widget.db,
              moduleKey: 'customers',
              title: 'بحث كشف حساب',
            ),
          ),
        );
        break;
    }
  }

  Future<void> _handleExitWithBackupReminder() async {
    final settings = await widget.db.watchSettings().first;
    final remind = settings?.backupReminderOnExit ?? true;
    if (!remind || !mounted) {
      exit(0);
    }
    final shouldBackup = await showDialog<bool>(
      context: context,
      builder: (ctx) => Directionality(
        textDirection: TextDirection.rtl,
        child: AlertDialog(
          title: const Text('تذكير النسخ الاحتياطي'),
          content: const Text('هل تريد حفظ نسخة احتياطية قبل إغلاق التطبيق؟'),
          actions: [
            TextButton(onPressed: () => Navigator.pop(ctx, false), child: const Text('خروج فقط')),
            ElevatedButton(onPressed: () => Navigator.pop(ctx, true), child: const Text('نسخة احتياطية')),
          ],
        ),
      ),
    );
    if (shouldBackup == true && mounted) {
      await BackupCenter.openSaveBackupDialog(context, widget.db);
    }
    exit(0);
  }

  Future<void> _confirmSoftReset() async {
    final ok = await showDialog<bool>(
      context: context,
      builder: (ctx) => Directionality(
        textDirection: TextDirection.rtl,
        child: AlertDialog(
          title: const Text('تصفير وإعادة ضبط'),
          content: const Text(
            'سيتم إلغاء تفعيل الحسابات والأصناف وإبطال القيود غير الملغاة دون حذف السجل التاريخي، أو أخذ نسخة احتياطية أولاً.',
          ),
          actions: [
            TextButton(onPressed: () => Navigator.pop(ctx, false), child: const Text('إلغاء')),
            ElevatedButton(
              style: ElevatedButton.styleFrom(backgroundColor: Colors.red, foregroundColor: Colors.white),
              onPressed: () => Navigator.pop(ctx, true),
              child: const Text('تأكيد'),
            ),
          ],
        ),
      ),
    );
    if (ok != true) return;

    await widget.db.transaction(() async {
      await widget.db.update(widget.db.accounts).write(const AccountsCompanion(isActive: drift.Value(false)));
      await widget.db.update(widget.db.items).write(const ItemsCompanion(isActive: drift.Value(false)));
      await widget.db.update(widget.db.warehouses).write(const WarehousesCompanion(isActive: drift.Value(false)));
      await widget.db.update(widget.db.ledgerEntries).write(const LedgerEntriesCompanion(isVoided: drift.Value(true)));
      await widget.db.update(widget.db.invoiceLines).write(const InvoiceLinesCompanion(isVoided: drift.Value(true)));
    });

    if (!mounted) return;
    ScaffoldMessenger.of(context).showSnackBar(
      const SnackBar(content: Text('تم التصفير الآمن مع الحفاظ على سجل التدقيق')),
    );
  }
}

class _QuickAction {
  final String label;
  final IconData icon;
  final Color color;
  const _QuickAction(this.label, this.icon, this.color);
}

class _ModuleTile {
  final String title;
  final String key;
  final IconData icon;
  final Color color;
  const _ModuleTile(this.title, this.key, this.icon, this.color);
}
