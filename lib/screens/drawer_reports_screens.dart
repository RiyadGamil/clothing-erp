import 'dart:convert';
import 'dart:io';

import 'package:archive/archive.dart';
import 'package:decimal/decimal.dart';
import 'package:drift/drift.dart' as drift;
import 'package:flutter/material.dart';
import 'package:path/path.dart' as p;
import 'package:path_provider/path_provider.dart';

import '../database/app_database.dart';
import 'settings_screen.dart';

class AppDrawerMenu extends StatelessWidget {
  final AppDatabase db;
  final VoidCallback onResetLocalData;

  const AppDrawerMenu({
    super.key,
    required this.db,
    required this.onResetLocalData,
  });

  @override
  Widget build(BuildContext context) {
    return Directionality(
      textDirection: TextDirection.rtl,
      child: Drawer(
        child: ListView(
          padding: EdgeInsets.zero,
          children: [
            const DrawerHeader(
              decoration: BoxDecoration(color: Color(0xFF1565C0)),
              child: Align(
                alignment: Alignment.bottomRight,
                child: Text(
                  'نظام محاسبي متكامل',
                  style: TextStyle(color: Colors.white, fontSize: 18, fontWeight: FontWeight.bold),
                ),
              ),
            ),
            ListTile(
              leading: const Icon(Icons.save_alt, color: Color(0xFF1565C0)),
              title: const Text('حفظ نسخه احتياطيه'),
              onTap: () {
                Navigator.pop(context);
                BackupCenter.openSaveBackupDialog(context, db);
              },
            ),
            ListTile(
              leading: const Icon(Icons.restore, color: Color(0xFF1565C0)),
              title: const Text('استعادة نسخه احتياطيه'),
              onTap: () {
                Navigator.pop(context);
                BackupCenter.openRestoreBackupDialog(context, db);
              },
            ),
            const Divider(),
            _navTile(context, Icons.inventory_2, 'ملف الاصناف', ItemsCatalogScreen(db: db)),
            _navTile(context, Icons.warehouse, 'ملف المخازن', WarehousesScreen(db: db)),
            _navTile(context, Icons.receipt_long, 'ملخص الفواتير', InvoicesSummaryScreen(db: db)),
            _navTile(context, Icons.account_balance, 'تقرير رأس المال', CapitalReportScreen(db: db)),
            _navTile(context, Icons.assessment, 'قائمة الدخل - الارباح', IncomeStatementScreen(db: db)),
            _navTile(context, Icons.lock_clock, 'إقفال نهاية السنة', YearEndClosingScreen(db: db)),
            _navTile(context, Icons.account_tree, 'دليل الحسابات', ChartOfAccountsScreen(db: db)),
            _navTile(context, Icons.currency_exchange, 'ملف العملات الاجنبيه', CurrenciesScreen(db: db)),
            _navTile(context, Icons.settings, 'خيارات', SettingsScreen(db: db)),
            const Divider(),
            ListTile(
              leading: const Icon(Icons.restart_alt, color: Colors.red),
              title: const Text('تصفير وإعادة ضبط التطبيق'),
              onTap: () {
                Navigator.pop(context);
                onResetLocalData();
              },
            ),
          ],
        ),
      ),
    );
  }

  ListTile _navTile(BuildContext context, IconData icon, String title, Widget screen) {
    return ListTile(
      leading: Icon(icon, color: const Color(0xFF1565C0)),
      title: Text(title),
      onTap: () {
        Navigator.pop(context);
        Navigator.push(context, MaterialPageRoute(builder: (_) => screen));
      },
    );
  }
}

class BackupCenter {
  static Future<Directory> _resolveBackupDir(AppDatabase db) async {
    final settings = await db.watchSettings().first;
    final customPath = settings?.backupFolderPath.trim() ?? '';
    if (customPath.isNotEmpty) {
      final dir = Directory(customPath);
      if (!await dir.exists()) {
        await dir.create(recursive: true);
      }
      return dir;
    }
    final appDoc = await getApplicationDocumentsDirectory();
    final dir = Directory(p.join(appDoc.path, 'clothing_erp_backups'));
    if (!await dir.exists()) {
      await dir.create(recursive: true);
    }
    return dir;
  }

  static Future<void> openSaveBackupDialog(BuildContext context, AppDatabase db) async {
    final now = DateTime.now();
    final defaultName =
        '${now.day.toString().padLeft(2, '0')}_${now.month.toString().padLeft(2, '0')}_${now.year}_${now.hour.toString().padLeft(2, '0')}_${now.minute.toString().padLeft(2, '0')}_${now.second.toString().padLeft(2, '0')}';
    final nameCtrl = TextEditingController(text: defaultName);

    await showDialog(
      context: context,
      builder: (ctx) => Directionality(
        textDirection: TextDirection.rtl,
        child: AlertDialog(
          title: const Text('اسم النسخه الاحتياطيه'),
          content: TextField(
            controller: nameCtrl,
            decoration: const InputDecoration(labelText: 'اسم النسخه الاحتياطيه'),
          ),
          actions: [
            TextButton(onPressed: () => Navigator.pop(ctx), child: const Text('اغلاق')),
            ElevatedButton(
              onPressed: () async {
                final rawName = nameCtrl.text.trim().isEmpty ? defaultName : nameCtrl.text.trim();
                final fileName = rawName.endsWith('.zip') ? rawName : '$rawName.zip';
                await _createLocalZipBackup(db, fileName, targetType: 'LOCAL');
                if (ctx.mounted) {
                  Navigator.pop(ctx);
                  ScaffoldMessenger.of(context).showSnackBar(
                    SnackBar(content: Text('تم حفظ النسخة الاحتياطية: $fileName')),
                  );
                }
              },
              child: const Text('حفظ'),
            ),
            ElevatedButton(
              style: ElevatedButton.styleFrom(backgroundColor: Colors.green, foregroundColor: Colors.white),
              onPressed: () async {
                final rawName = nameCtrl.text.trim().isEmpty ? defaultName : nameCtrl.text.trim();
                final fileName = rawName.endsWith('.zip') ? rawName : '$rawName.zip';
                await _createLocalZipBackup(db, fileName, targetType: 'GOOGLE');
                if (ctx.mounted) {
                  Navigator.pop(ctx);
                  ScaffoldMessenger.of(context).showSnackBar(
                    const SnackBar(content: Text('تم تجهيز حزمة النسخة السحابية محلياً (اربط Google Drive لاحقاً)')),
                  );
                }
              },
              child: const Text('حفظ الى جوجل'),
            ),
          ],
        ),
      ),
    );
  }

  static Future<File> _createLocalZipBackup(
    AppDatabase db,
    String fileName, {
    required String targetType,
  }) async {
    final backupDir = await _resolveBackupDir(db);
    final docDir = await getApplicationDocumentsDirectory();
    final dbFile = File(p.join(docDir.path, 'clothing_erp.sqlite'));

    final archive = Archive();
    if (await dbFile.exists()) {
      final bytes = await dbFile.readAsBytes();
      archive.addFile(ArchiveFile('clothing_erp.sqlite', bytes.length, bytes));
    }

    final manifest = jsonEncode({
      'app': 'clothing_erp',
      'schemaVersion': db.schemaVersion,
      'createdAt': DateTime.now().toIso8601String(),
      'targetType': targetType,
    });
    final manifestBytes = utf8.encode(manifest);
    archive.addFile(ArchiveFile('manifest.json', manifestBytes.length, manifestBytes));

    final zipBytes = ZipEncoder().encode(archive);
    if (zipBytes == null) {
      throw StateError('تعذر ضغط ملف النسخة الاحتياطية');
    }
    final outFile = File(p.join(backupDir.path, fileName));
    await outFile.writeAsBytes(zipBytes, flush: true);

    await db.insertBackupLog(
      BackupLogsCompanion.insert(
        fileName: fileName,
        targetType: targetType,
        filePath: outFile.path,
        sizeBytes: drift.Value(zipBytes.length),
        createdAt: DateTime.now().toIso8601String(),
      ),
    );
    return outFile;
  }

  static Future<void> openRestoreBackupDialog(BuildContext context, AppDatabase db) async {
    final backupDir = await _resolveBackupDir(db);
    String sourceTab = 'LOCAL';

    await showDialog(
      context: context,
      builder: (ctx) => Directionality(
        textDirection: TextDirection.rtl,
        child: StatefulBuilder(
          builder: (ctx, setLocal) {
            final zipFiles = backupDir.existsSync()
                ? (backupDir
                    .listSync()
                    .whereType<File>()
                    .where((f) => f.path.toLowerCase().endsWith('.zip'))
                    .toList()
                  ..sort((a, b) => b.lastModifiedSync().compareTo(a.lastModifiedSync())))
                : <File>[];

            return AlertDialog(
              title: const Text('استعادة نسخه احتياطيه'),
              content: SizedBox(
                width: double.maxFinite,
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    Text(
                      backupDir.path,
                      style: const TextStyle(fontSize: 12, color: Colors.blue),
                      textDirection: TextDirection.ltr,
                    ),
                    const SizedBox(height: 8),
                    Row(
                      children: [
                        Expanded(
                          child: ChoiceChip(
                            label: const Text('نسخ احتياطيه محليه'),
                            selected: sourceTab == 'LOCAL',
                            onSelected: (_) => setLocal(() => sourceTab = 'LOCAL'),
                          ),
                        ),
                        const SizedBox(width: 6),
                        Expanded(
                          child: ChoiceChip(
                            label: const Text('حزم سحابية محلية'),
                            selected: sourceTab == 'GOOGLE',
                            onSelected: (_) => setLocal(() => sourceTab = 'GOOGLE'),
                          ),
                        ),
                      ],
                    ),
                    const SizedBox(height: 8),
                    SizedBox(
                      height: 240,
                      child: zipFiles.isEmpty
                          ? const Center(child: Text('لا توجد ملفات .zip في هذا المجلد'))
                          : ListView.builder(
                              itemCount: zipFiles.length,
                              itemBuilder: (context, i) {
                                final f = zipFiles[i];
                                final kb = (f.lengthSync() / 1024).toStringAsFixed(1);
                                return ListTile(
                                  title: Text(p.basename(f.path), textDirection: TextDirection.ltr),
                                  subtitle: Text('$kb KB'),
                                  trailing: const Icon(Icons.restore),
                                  onTap: () async {
                                    await _restoreZipBackup(db, f);
                                    if (ctx.mounted) {
                                      Navigator.pop(ctx);
                                      ScaffoldMessenger.of(context).showSnackBar(
                                        const SnackBar(
                                          content: Text('تمت استعادة النسخة الاحتياطية — أعد فتح التطبيق بالكامل'),
                                        ),
                                      );
                                    }
                                  },
                                );
                              },
                            ),
                    ),
                  ],
                ),
              ),
              actions: [
                IconButton(
                  icon: const Icon(Icons.cancel, color: Colors.red),
                  onPressed: () => Navigator.pop(ctx),
                ),
              ],
            );
          },
        ),
      ),
    );
  }

  static Future<void> _restoreZipBackup(AppDatabase db, File zipFile) async {
    final now = DateTime.now();
    await _createLocalZipBackup(
      db,
      'pre_restore_${now.millisecondsSinceEpoch}.zip',
      targetType: 'LOCAL',
    );

    final bytes = await zipFile.readAsBytes();
    final archive = ZipDecoder().decodeBytes(bytes);
    final docDir = await getApplicationDocumentsDirectory();
    final dbFile = File(p.join(docDir.path, 'clothing_erp.sqlite'));

    for (final file in archive) {
      if (file.name == 'clothing_erp.sqlite' && file.isFile) {
        await db.close();
        await dbFile.writeAsBytes(file.content as List<int>, flush: true);
        break;
      }
    }
  }
}

class ItemsCatalogScreen extends StatelessWidget {
  final AppDatabase db;
  const ItemsCatalogScreen({super.key, required this.db});

  @override
  Widget build(BuildContext context) {
    return Directionality(
      textDirection: TextDirection.rtl,
      child: Scaffold(
        appBar: AppBar(
          backgroundColor: const Color(0xFF1565C0),
          foregroundColor: Colors.white,
          title: const Text('ملف الأصناف'),
        ),
        floatingActionButton: FloatingActionButton(
          backgroundColor: const Color(0xFFD500F9),
          foregroundColor: Colors.white,
          onPressed: () => _openAddItemDialog(context),
          child: const Icon(Icons.add),
        ),
        body: StreamBuilder<List<Item>>(
          stream: db.watchItems(includeInactive: true),
          builder: (context, snap) {
            return StreamBuilder<List<StockMovement>>(
              stream: db.watchStockMovements(),
              builder: (context, movSnap) {
                final items = snap.data ?? const [];
                final movements = movSnap.data ?? const [];

                var totalCost = Decimal.zero;
                var totalSell = Decimal.zero;
                var totalStock = Decimal.zero;
                final stockByItem = <int, Decimal>{};

                for (final it in items) {
                  final itemMovs = movements.where((m) => m.itemId == it.id).toList();
                  var qty = Decimal.zero;
                  if (itemMovs.isEmpty) {
                    qty = Decimal.tryParse(it.openingStockDecimal) ?? Decimal.zero;
                  } else {
                    for (final m in itemMovs) {
                      qty += Decimal.tryParse(m.qtyDeltaDecimal) ?? Decimal.zero;
                    }
                  }
                  stockByItem[it.id] = qty;
                  final cost = Decimal.tryParse(it.costDecimal) ?? Decimal.zero;
                  final sell = Decimal.tryParse(it.sellPriceDecimal) ?? Decimal.zero;
                  totalStock += qty;
                  totalCost += qty * cost;
                  totalSell += qty * sell;
                }

                return Column(
                  children: [
                    Expanded(
                      child: items.isEmpty
                          ? const Center(child: Text('لا توجد أصناف — اضغط (+) لإضافة صنف جديد'))
                          : ListView.builder(
                              itemCount: items.length,
                              itemBuilder: (_, i) {
                                final it = items[i];
                                final qty = stockByItem[it.id] ?? Decimal.zero;
                                return ListTile(
                                  title: Text(it.name),
                                  subtitle: Text(
                                    'الرصيد: ${qty.toStringAsFixed(2)} ${it.unit} • باركود: ${it.barcode}',
                                  ),
                                  trailing: Row(
                                    mainAxisSize: MainAxisSize.min,
                                    children: [
                                      Text('تكلفة: ${it.costDecimal} | بيع: ${it.sellPriceDecimal}'),
                                      IconButton(
                                        icon: Icon(it.isActive ? Icons.toggle_on : Icons.toggle_off),
                                        onPressed: () => db.setItemActive(it.id, !it.isActive),
                                      ),
                                    ],
                                  ),
                                );
                              },
                            ),
                    ),
                    Container(
                      color: const Color(0xFF1565C0),
                      padding: const EdgeInsets.all(10),
                      child: Row(
                        mainAxisAlignment: MainAxisAlignment.spaceBetween,
                        children: [
                          Text('الرصيد س التكلفة: ${totalCost.toStringAsFixed(2)}', style: const TextStyle(color: Colors.white)),
                          Text('الرصيد س البيع: ${totalSell.toStringAsFixed(2)}', style: const TextStyle(color: Colors.white)),
                          Text('الرصيد: ${totalStock.toStringAsFixed(2)}', style: const TextStyle(color: Colors.white)),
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

  Future<void> _openAddItemDialog(BuildContext context) async {
    final barcodeCtrl = TextEditingController();
    final pieceCtrl = TextEditingController();
    final nameCtrl = TextEditingController();
    final unitCtrl = TextEditingController(text: 'قطعة');
    final costCtrl = TextEditingController(text: '0.00');
    final sellCtrl = TextEditingController(text: '0.00');
    final openCtrl = TextEditingController(text: '0.00');

    await showDialog(
      context: context,
      builder: (ctx) => Directionality(
        textDirection: TextDirection.rtl,
        child: AlertDialog(
          title: const Text('إضافة صنف جديد'),
          content: SingleChildScrollView(
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                TextField(controller: barcodeCtrl, decoration: const InputDecoration(labelText: 'الباركود')),
                TextField(controller: pieceCtrl, decoration: const InputDecoration(labelText: 'رقم القطعة')),
                TextField(controller: nameCtrl, decoration: const InputDecoration(labelText: 'اسم الصنف')),
                TextField(controller: unitCtrl, decoration: const InputDecoration(labelText: 'الوحدة الأساسية')),
                TextField(controller: costCtrl, decoration: const InputDecoration(labelText: 'التكلفة')),
                TextField(controller: sellCtrl, decoration: const InputDecoration(labelText: 'سعر البيع')),
                TextField(controller: openCtrl, decoration: const InputDecoration(labelText: 'الرصيد الافتتاحي')),
              ],
            ),
          ),
          actions: [
            TextButton(onPressed: () => Navigator.pop(ctx), child: const Text('إغلاق')),
            ElevatedButton(
              onPressed: () async {
                if (nameCtrl.text.trim().isEmpty) return;
                await db.insertItem(
                  ItemsCompanion.insert(
                    barcode: drift.Value(barcodeCtrl.text.trim()),
                    pieceCode: drift.Value(pieceCtrl.text.trim()),
                    name: nameCtrl.text.trim(),
                    unit: drift.Value(unitCtrl.text.trim()),
                    costDecimal: drift.Value((Decimal.tryParse(costCtrl.text.trim()) ?? Decimal.zero).toString()),
                    sellPriceDecimal: drift.Value((Decimal.tryParse(sellCtrl.text.trim()) ?? Decimal.zero).toString()),
                    openingStockDecimal: drift.Value((Decimal.tryParse(openCtrl.text.trim()) ?? Decimal.zero).toString()),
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
    );
  }
}

class WarehousesScreen extends StatelessWidget {
  final AppDatabase db;
  const WarehousesScreen({super.key, required this.db});

  @override
  Widget build(BuildContext context) {
    return Directionality(
      textDirection: TextDirection.rtl,
      child: Scaffold(
        appBar: AppBar(
          backgroundColor: const Color(0xFF1565C0),
          foregroundColor: Colors.white,
          title: const Text('ملف المخازن'),
        ),
        floatingActionButton: FloatingActionButton(
          backgroundColor: const Color(0xFFD500F9),
          foregroundColor: Colors.white,
          onPressed: () async {
            final nameCtrl = TextEditingController();
            await showDialog(
              context: context,
              builder: (ctx) => Directionality(
                textDirection: TextDirection.rtl,
                child: AlertDialog(
                  title: const Text('إضافة مخزن جديد'),
                  content: TextField(controller: nameCtrl, decoration: const InputDecoration(labelText: 'اسم المخزن')),
                  actions: [
                    TextButton(onPressed: () => Navigator.pop(ctx), child: const Text('إغلاق')),
                    ElevatedButton(
                      onPressed: () async {
                        if (nameCtrl.text.trim().isEmpty) return;
                        await db.insertWarehouse(
                          WarehousesCompanion.insert(
                            name: nameCtrl.text.trim(),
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
            );
          },
          child: const Icon(Icons.add),
        ),
        body: StreamBuilder<List<Warehouse>>(
          stream: db.watchWarehouses(),
          builder: (_, snap) {
            final list = snap.data ?? const [];
            if (list.isEmpty) {
              return const Center(child: Text('لا توجد مخازن — اضغط (+) لإضافة مخزن'));
            }
            return ListView.builder(
              itemCount: list.length,
              itemBuilder: (_, i) => ListTile(
                leading: Text('${i + 1}'),
                title: Text(list[i].name),
              ),
            );
          },
        ),
      ),
    );
  }
}

class InvoicesSummaryScreen extends StatelessWidget {
  final AppDatabase db;
  const InvoicesSummaryScreen({super.key, required this.db});

  @override
  Widget build(BuildContext context) {
    return Directionality(
      textDirection: TextDirection.rtl,
      child: Scaffold(
        appBar: AppBar(
          backgroundColor: const Color(0xFF1565C0),
          foregroundColor: Colors.white,
          title: const Text('ملخص الفواتير'),
        ),
        body: StreamBuilder<List<InvoiceLine>>(
          stream: db.watchInvoiceLines(),
          builder: (_, snap) {
            final lines = snap.data ?? const [];
            return ListView.builder(
              itemCount: lines.length,
              itemBuilder: (_, i) {
                final l = lines[i];
                return ListTile(
                  title: Text('${l.docNumber} — ${l.itemName}'),
                  subtitle: Text('${l.documentType} | ${l.kind} | ${l.paymentMode}'),
                  trailing: Text('العدد: ${l.qtyDecimal} | السعر: ${l.unitPriceDecimal}'),
                );
              },
            );
          },
        ),
      ),
    );
  }
}

class CapitalReportScreen extends StatelessWidget {
  final AppDatabase db;
  const CapitalReportScreen({super.key, required this.db});

  @override
  Widget build(BuildContext context) {
    return Directionality(
      textDirection: TextDirection.rtl,
      child: Scaffold(
        appBar: AppBar(
          backgroundColor: const Color(0xFF1565C0),
          foregroundColor: Colors.white,
          title: const Text('تقرير رأس المال والمركز المالي'),
        ),
        body: StreamBuilder<List<LedgerEntry>>(
          stream: db.watchAllEntries(),
          builder: (context, entrySnap) {
            var cashBalance = Decimal.zero;
            var inventoryBalance = Decimal.zero;
            var receivables = Decimal.zero;
            var payables = Decimal.zero;
            var equity = Decimal.zero;

            for (final e in (entrySnap.data ?? const [])) {
              final amt = Decimal.tryParse(e.amountDecimal) ?? Decimal.zero;
              final signed = e.side == 'DEBIT' ? amt : -amt;
              switch (e.moduleKey) {
                case 'cash_banks':
                  cashBalance += signed;
                  break;
                case 'inventory':
                  inventoryBalance += signed;
                  break;
                case 'customers':
                  receivables += signed;
                  break;
                case 'suppliers':
                  payables += -signed; // طبيعة الموردين دائنة
                  break;
                case 'equity':
                  equity += -signed; // طبيعة حقوق الملكية دائنة
                  break;
              }
            }

            final totalAssets = cashBalance + inventoryBalance + receivables;
            final netEquity = totalAssets - payables;

            return ListView(
              padding: const EdgeInsets.all(16),
              children: [
                _row('الصناديق والبنوك', cashBalance.toStringAsFixed(2)),
                _row('المخزون (حسب القيود)', inventoryBalance.toStringAsFixed(2)),
                _row('الذمم المدينة (العملاء)', receivables.toStringAsFixed(2)),
                const Divider(),
                _row('إجمالي الأصول', totalAssets.toStringAsFixed(2), bold: true),
                _row('الذمم الدائنة (الموردون)', payables.toStringAsFixed(2)),
                _row('حقوق الملكية المسجلة', equity.toStringAsFixed(2)),
                const Divider(),
                _row('صافي حقوق الملكية / رأس المال', netEquity.toStringAsFixed(2), bold: true),
              ],
            );
          },
        ),
      ),
    );
  }

  Widget _row(String k, String v, {bool bold = false}) => ListTile(
        title: Text(k, style: TextStyle(fontWeight: bold ? FontWeight.bold : null)),
        trailing: Text(v, style: TextStyle(fontWeight: bold ? FontWeight.bold : null)),
      );
}

class IncomeStatementScreen extends StatelessWidget {
  final AppDatabase db;
  const IncomeStatementScreen({super.key, required this.db});

  @override
  Widget build(BuildContext context) {
    return Directionality(
      textDirection: TextDirection.rtl,
      child: Scaffold(
        appBar: AppBar(
          backgroundColor: const Color(0xFF1565C0),
          foregroundColor: Colors.white,
          title: const Text('قائمة الدخل - الأرباح'),
        ),
        body: StreamBuilder<List<LedgerEntry>>(
          stream: db.watchAllEntries(),
          builder: (_, snap) {
            var sales = Decimal.zero;
            var cogs = Decimal.zero;
            var expenses = Decimal.zero;

            for (final e in (snap.data ?? const [])) {
              if (e.entryType == 'YEAR_CLOSE') continue;
              final v = Decimal.tryParse(e.amountDecimal) ?? Decimal.zero;
              if (e.moduleKey == 'sales') {
                sales += e.side == 'CREDIT' ? v : -v;
              } else if (e.moduleKey == 'cogs') {
                cogs += e.side == 'DEBIT' ? v : -v;
              } else if (e.moduleKey == 'expenses') {
                expenses += e.side == 'DEBIT' ? v : -v;
              }
            }

            final grossProfit = sales - cogs;
            final net = grossProfit - expenses;

            return ListView(
              padding: const EdgeInsets.all(16),
              children: [
                ListTile(title: const Text('صافي المبيعات'), trailing: Text(sales.toStringAsFixed(2))),
                ListTile(title: const Text('تكلفة البضاعة المباعة (COGS)'), trailing: Text(cogs.toStringAsFixed(2))),
                const Divider(),
                ListTile(
                  title: const Text('مجمل الربح', style: TextStyle(fontWeight: FontWeight.bold)),
                  trailing: Text(grossProfit.toStringAsFixed(2), style: const TextStyle(fontWeight: FontWeight.bold)),
                ),
                ListTile(title: const Text('إجمالي المصروفات'), trailing: Text(expenses.toStringAsFixed(2))),
                const Divider(),
                ListTile(
                  title: const Text('صافي الأرباح', style: TextStyle(fontWeight: FontWeight.bold)),
                  trailing: Text(net.toStringAsFixed(2), style: const TextStyle(fontWeight: FontWeight.bold)),
                ),
              ],
            );
          },
        ),
      ),
    );
  }
}

class YearEndClosingScreen extends StatefulWidget {
  final AppDatabase db;
  const YearEndClosingScreen({super.key, required this.db});

  @override
  State<YearEndClosingScreen> createState() => _YearEndClosingScreenState();
}

class _YearEndClosingScreenState extends State<YearEndClosingScreen> {
  int _selectedYear = DateTime.now().year - 1;
  final _notesCtrl = TextEditingController();
  bool _busy = false;

  @override
  void dispose() {
    _notesCtrl.dispose();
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
          title: const Text('إقفال نهاية السنة المالية'),
        ),
        body: Padding(
          padding: const EdgeInsets.all(16),
          child: Column(
            children: [
              Row(
                children: [
                  const Expanded(child: Text('السنة المالية المراد إقفالها:')),
                  DropdownButton<int>(
                    value: _selectedYear,
                    items: List.generate(8, (i) => DateTime.now().year - 5 + i)
                        .map((y) => DropdownMenuItem(value: y, child: Text('$y')))
                        .toList(),
                    onChanged: (v) => setState(() => _selectedYear = v ?? _selectedYear),
                  ),
                ],
              ),
              TextField(
                controller: _notesCtrl,
                decoration: const InputDecoration(labelText: 'ملاحظات الإقفال'),
              ),
              const SizedBox(height: 12),
              SizedBox(
                width: double.infinity,
                child: ElevatedButton.icon(
                  onPressed: _busy ? null : _closeYear,
                  icon: const Icon(Icons.lock),
                  label: Text(_busy ? 'جاري الإقفال...' : 'تنفيذ قيد إقفال السنة $_selectedYear'),
                ),
              ),
              const Divider(height: 24),
              const Align(
                alignment: Alignment.centerRight,
                child: Text('سجل السنوات المقفلة:', style: TextStyle(fontWeight: FontWeight.bold)),
              ),
              Expanded(
                child: StreamBuilder<List<FiscalClosing>>(
                  stream: widget.db.watchFiscalClosings(),
                  builder: (_, snap) {
                    final list = snap.data ?? const [];
                    if (list.isEmpty) {
                      return const Center(child: Text('لم يتم إقفال أي سنة مالية بعد'));
                    }
                    return ListView.builder(
                      itemCount: list.length,
                      itemBuilder: (_, i) {
                        final c = list[i];
                        return ListTile(
                          leading: const Icon(Icons.verified, color: Colors.green),
                          title: Text('سنة ${c.fiscalYear} — صافي الدخل: ${c.netIncomeDecimal}'),
                          subtitle: Text('تاريخ الإقفال: ${c.closedAt.split('T').first}'),
                        );
                      },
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

  Future<void> _closeYear() async {
    setState(() => _busy = true);
    try {
      await widget.db.closeFiscalYear(_selectedYear, notes: _notesCtrl.text.trim());
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text('تم إقفال السنة المالية $_selectedYear بنجاح')),
      );
    } catch (e) {
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text('تعذر الإقفال: $e')),
      );
    } finally {
      if (mounted) setState(() => _busy = false);
    }
  }
}

class ChartOfAccountsScreen extends StatelessWidget {
  final AppDatabase db;
  const ChartOfAccountsScreen({super.key, required this.db});

  @override
  Widget build(BuildContext context) {
    return Directionality(
      textDirection: TextDirection.rtl,
      child: Scaffold(
        appBar: AppBar(
          backgroundColor: const Color(0xFF1565C0),
          foregroundColor: Colors.white,
          title: const Text('دليل الحسابات'),
        ),
        body: StreamBuilder<List<Account>>(
          stream: db.watchAllAccounts(includeInactive: true),
          builder: (_, snap) {
            final accs = snap.data ?? const [];
            if (accs.isEmpty) {
              return const Center(child: Text('دليل الحسابات فارغ حالياً'));
            }
            return ListView.builder(
              itemCount: accs.length,
              itemBuilder: (_, i) => ListTile(
                title: Text(accs[i].name),
                subtitle: Text('${accs[i].moduleKey} • ${accs[i].isActive ? 'نشط' : 'معطّل'}'),
                trailing: Text(
                  '${accs[i].openingBalanceDecimal} (${accs[i].openingSide == 'CREDIT' ? 'دائن' : 'مدين'})',
                ),
              ),
            );
          },
        ),
      ),
    );
  }
}

class CurrenciesScreen extends StatelessWidget {
  final AppDatabase db;
  const CurrenciesScreen({super.key, required this.db});

  @override
  Widget build(BuildContext context) {
    return Directionality(
      textDirection: TextDirection.rtl,
      child: Scaffold(
        appBar: AppBar(
          backgroundColor: const Color(0xFF1565C0),
          foregroundColor: Colors.white,
          title: const Text('ملف العملات'),
        ),
        floatingActionButton: FloatingActionButton(
          backgroundColor: const Color(0xFFD500F9),
          foregroundColor: Colors.white,
          onPressed: () async {
            final codeCtrl = TextEditingController();
            final nameCtrl = TextEditingController();
            final symCtrl = TextEditingController();
            final rateCtrl = TextEditingController(text: '1.00');
            await showDialog(
              context: context,
              builder: (ctx) => Directionality(
                textDirection: TextDirection.rtl,
                child: AlertDialog(
                  title: const Text('إضافة عملة'),
                  content: Column(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      TextField(controller: codeCtrl, decoration: const InputDecoration(labelText: 'الرمز (SAR/USD)')),
                      TextField(controller: nameCtrl, decoration: const InputDecoration(labelText: 'الاسم')),
                      TextField(controller: symCtrl, decoration: const InputDecoration(labelText: 'العلامة')),
                      TextField(controller: rateCtrl, decoration: const InputDecoration(labelText: 'سعر الصرف')),
                    ],
                  ),
                  actions: [
                    TextButton(onPressed: () => Navigator.pop(ctx), child: const Text('إغلاق')),
                    ElevatedButton(
                      onPressed: () async {
                        if (codeCtrl.text.trim().isEmpty) return;
                        await db.insertCurrency(
                          CurrenciesCompanion.insert(
                            code: codeCtrl.text.trim().toUpperCase(),
                            name: nameCtrl.text.trim(),
                            symbol: symCtrl.text.trim(),
                            rateDecimal: drift.Value(
                              (Decimal.tryParse(rateCtrl.text.trim()) ?? Decimal.one).toString(),
                            ),
                          ),
                        );
                        if (ctx.mounted) Navigator.pop(ctx);
                      },
                      child: const Text('حفظ'),
                    ),
                  ],
                ),
              ),
            );
          },
          child: const Icon(Icons.add),
        ),
        body: StreamBuilder<List<Currency>>(
          stream: db.watchCurrencies(),
          builder: (_, snap) {
            final list = snap.data ?? const [];
            if (list.isEmpty) {
              return const Center(child: Text('لا توجد عملات مضافة بعد'));
            }
            return ListView.builder(
              itemCount: list.length,
              itemBuilder: (_, i) => ListTile(
                title: Text('${list[i].name} (${list[i].code})'),
                trailing: Text('${list[i].rateDecimal} ${list[i].symbol}'),
              ),
            );
          },
        ),
      ),
    );
  }
}
