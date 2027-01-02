import 'package:decimal/decimal.dart';
import 'package:drift/drift.dart' as drift;
import 'package:flutter/material.dart';

import '../database/app_database.dart';
import '../widgets/account_code_picker.dart';

class ChartOfAccountsManagementScreen extends StatefulWidget {
  final AppDatabase db;
  const ChartOfAccountsManagementScreen({super.key, required this.db});

  @override
  State<ChartOfAccountsManagementScreen> createState() => _ChartOfAccountsManagementScreenState();
}

class _ChartOfAccountsManagementScreenState extends State<ChartOfAccountsManagementScreen> {
  String _search = '';
  String _rootFilter = 'ALL';

  @override
  Widget build(BuildContext context) {
    return Directionality(
      textDirection: TextDirection.rtl,
      child: Scaffold(
        appBar: AppBar(
          backgroundColor: const Color(0xFF1565C0),
          foregroundColor: Colors.white,
          title: const Text('دليل وشجرة الحسابات'),
        ),
        floatingActionButton: FloatingActionButton(
          backgroundColor: const Color(0xFFD500F9),
          foregroundColor: Colors.white,
          onPressed: () => _openAddAccountDialog(context),
          child: const Icon(Icons.add),
        ),
        body: Column(
          children: [
            Padding(
              padding: const EdgeInsets.all(8),
              child: Row(
                children: [
                  Expanded(
                    child: TextField(
                      decoration: const InputDecoration(
                        prefixIcon: Icon(Icons.search),
                        hintText: 'بحث برقم الحساب أو الاسم...',
                      ),
                      onChanged: (v) => setState(() => _search = v.trim()),
                    ),
                  ),
                  const SizedBox(width: 8),
                  DropdownButton<String>(
                    value: _rootFilter,
                    items: const [
                      DropdownMenuItem(value: 'ALL', child: Text('الكل')),
                      DropdownMenuItem(value: '1', child: Text('1 - الأصول')),
                      DropdownMenuItem(value: '2', child: Text('2 - الالتزامات')),
                      DropdownMenuItem(value: '3', child: Text('3 - حقوق الملكية')),
                      DropdownMenuItem(value: '4', child: Text('4 - الإيرادات')),
                      DropdownMenuItem(value: '5', child: Text('5 - المصروفات')),
                      DropdownMenuItem(value: '9', child: Text('9 - الفنية')),
                    ],
                    onChanged: (v) => setState(() => _rootFilter = v ?? 'ALL'),
                  ),
                ],
              ),
            ),
            Expanded(
              child: StreamBuilder<List<ChartAccount>>(
                stream: widget.db.watchChartAccounts(includeInactive: true),
                builder: (context, snap) {
                  final list = (snap.data ?? const []).where((a) {
                    if (_rootFilter != 'ALL' && a.categoryRoot != _rootFilter) return false;
                    if (_search.isNotEmpty) {
                      final q = _search.toLowerCase();
                      if (!a.code.toLowerCase().contains(q) && !a.nameAr.toLowerCase().contains(q)) {
                        return false;
                      }
                    }
                    return true;
                  }).toList();

                  if (list.isEmpty) {
                    return const Center(child: Text('لا توجد حسابات مطابقة'));
                  }

                  return ListView.builder(
                    itemCount: list.length,
                    itemBuilder: (_, i) {
                      final a = list[i];
                      final indent = ((a.level - 1).clamp(0, 5)) * 12.0;
                      return Padding(
                        padding: EdgeInsets.only(right: indent),
                        child: ListTile(
                          dense: true,
                          title: Text(
                            '${a.code} — ${a.nameAr}',
                            style: TextStyle(
                              fontWeight: a.isGroup ? FontWeight.bold : FontWeight.normal,
                            ),
                          ),
                          subtitle: Text(
                            '${a.isGroup ? "حساب تجميعي" : "قابل للترحيل"} • ${a.normalSide == "CREDIT" ? "دائن" : "مدين"} • ${a.moduleKey}',
                          ),
                          trailing: Switch(
                            value: a.isActive,
                            onChanged: (val) => widget.db.setChartAccountActive(a.id, val),
                          ),
                        ),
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

  Future<void> _openAddAccountDialog(BuildContext context) async {
    final codeCtrl = TextEditingController();
    final nameCtrl = TextEditingController();
    String parentCode = '122';
    String normalSide = 'DEBIT';
    String moduleKey = 'inventory';
    bool isGroup = false;

    await showDialog(
      context: context,
      builder: (ctx) => Directionality(
        textDirection: TextDirection.rtl,
        child: StatefulBuilder(
          builder: (ctx, setLocal) => AlertDialog(
            title: const Text('إضافة حساب جديد إلى الشجرة'),
            content: SingleChildScrollView(
              child: Column(
                mainAxisSize: MainAxisSize.min,
                children: [
                  AccountCodePicker(
                    db: widget.db,
                    value: parentCode,
                    label: 'الحساب الأب (التجميعي)',
                    allowGroupSelection: true,
                    onChanged: (v) => setLocal(() => parentCode = v),
                  ),
                  TextField(
                    controller: codeCtrl,
                    keyboardType: TextInputType.number,
                    decoration: const InputDecoration(labelText: 'رقم الحساب الجديد *', hintText: 'مثال: 1226'),
                  ),
                  TextField(
                    controller: nameCtrl,
                    decoration: const InputDecoration(labelText: 'اسم الحساب *'),
                  ),
                  DropdownButtonFormField<String>(
                    value: normalSide,
                    decoration: const InputDecoration(labelText: 'الطبيعة المحاسبية'),
                    items: const [
                      DropdownMenuItem(value: 'DEBIT', child: Text('مدين (DEBIT)')),
                      DropdownMenuItem(value: 'CREDIT', child: Text('دائن (CREDIT)')),
                    ],
                    onChanged: (v) => setLocal(() => normalSide = v ?? 'DEBIT'),
                  ),
                  DropdownButtonFormField<String>(
                    value: moduleKey,
                    decoration: const InputDecoration(labelText: 'التصنيف التشغيلي'),
                    items: const [
                      DropdownMenuItem(value: 'inventory', child: Text('المخزون (inventory)')),
                      DropdownMenuItem(value: 'cash_banks', child: Text('الصناديق والبنوك (cash_banks)')),
                      DropdownMenuItem(value: 'customers', child: Text('العملاء (customers)')),
                      DropdownMenuItem(value: 'suppliers', child: Text('الموردون (suppliers)')),
                      DropdownMenuItem(value: 'equity', child: Text('حقوق الملكية (equity)')),
                      DropdownMenuItem(value: 'sales', child: Text('الإيرادات (sales)')),
                      DropdownMenuItem(value: 'cogs', child: Text('تكلفة البضاعة (cogs)')),
                      DropdownMenuItem(value: 'expenses', child: Text('المصروفات (expenses)')),
                      DropdownMenuItem(value: 'technical', child: Text('فني/رقابي (technical)')),
                    ],
                    onChanged: (v) => setLocal(() => moduleKey = v ?? 'expenses'),
                  ),
                  CheckboxListTile(
                    value: isGroup,
                    title: const Text('حساب تجميعي (غير قابل للترحيل المباشر)'),
                    onChanged: (v) => setLocal(() => isGroup = v ?? false),
                  ),
                ],
              ),
            ),
            actions: [
              TextButton(onPressed: () => Navigator.pop(ctx), child: const Text('إلغاء')),
              ElevatedButton(
                onPressed: () async {
                  final code = codeCtrl.text.trim();
                  final name = nameCtrl.text.trim();
                  if (code.isEmpty || name.isEmpty) return;
                  final root = code.substring(0, 1);
                  final level = code.length.clamp(1, 6);
                  await widget.db.insertChartAccount(
                    ChartAccountsCompanion.insert(
                      code: code,
                      parentCode: drift.Value(parentCode.isEmpty ? null : parentCode),
                      nameAr: name,
                      categoryRoot: root,
                      normalSide: drift.Value(normalSide),
                      moduleKey: drift.Value(moduleKey),
                      isGroup: drift.Value(isGroup),
                      level: drift.Value(level),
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

class WarehouseStockLinkScreen extends StatefulWidget {
  final AppDatabase db;
  const WarehouseStockLinkScreen({super.key, required this.db});

  @override
  State<WarehouseStockLinkScreen> createState() => _WarehouseStockLinkScreenState();
}

class _WarehouseStockLinkScreenState extends State<WarehouseStockLinkScreen> {
  int? _selectedWarehouseId;

  @override
  Widget build(BuildContext context) {
    return Directionality(
      textDirection: TextDirection.rtl,
      child: Scaffold(
        appBar: AppBar(
          backgroundColor: const Color(0xFF1565C0),
          foregroundColor: Colors.white,
          title: const Text('أرصدة الأصناف حسب المخزن'),
        ),
        floatingActionButton: FloatingActionButton.extended(
          backgroundColor: const Color(0xFFD500F9),
          foregroundColor: Colors.white,
          icon: const Icon(Icons.swap_horiz),
          label: const Text('تحويل مخزني'),
          onPressed: () => _openTransferDialog(context),
        ),
        body: StreamBuilder<List<Warehouse>>(
          stream: widget.db.watchWarehouses(),
          builder: (context, whSnap) {
            final warehouses = whSnap.data ?? const [];
            if (warehouses.isEmpty) {
              return const Center(child: Text('لا توجد مخازن مضافة'));
            }
            final activeWhId = _selectedWarehouseId ?? warehouses.first.id;

            return Column(
              children: [
                Padding(
                  padding: const EdgeInsets.all(8),
                  child: DropdownButtonFormField<int>(
                    value: activeWhId,
                    decoration: const InputDecoration(labelText: 'اختر المخزن لعرض الأرصدة'),
                    items: warehouses
                        .map((w) => DropdownMenuItem(value: w.id, child: Text('${w.name} (${w.inventoryChartCode})')))
                        .toList(),
                    onChanged: (v) => setState(() => _selectedWarehouseId = v),
                  ),
                ),
                Expanded(
                  child: StreamBuilder<List<Item>>(
                    stream: widget.db.watchItems(includeInactive: true),
                    builder: (context, itemSnap) {
                      return StreamBuilder<List<ItemWarehouseStock>>(
                        stream: widget.db.watchItemWarehouseStocks(),
                        builder: (context, stockSnap) {
                          final items = itemSnap.data ?? const [];
                          final stocks = stockSnap.data ?? const [];
                          final stockMap = <int, Decimal>{};
                          for (final s in stocks.where((x) => x.warehouseId == activeWhId)) {
                            stockMap[s.itemId] = Decimal.tryParse(s.qtyDecimal) ?? Decimal.zero;
                          }

                          var totalQty = Decimal.zero;
                          var totalCost = Decimal.zero;
                          for (final it in items) {
                            final q = stockMap[it.id] ?? Decimal.zero;
                            final c = Decimal.tryParse(it.costDecimal) ?? Decimal.zero;
                            totalQty += q;
                            totalCost += q * c;
                          }

                          return Column(
                            children: [
                              Expanded(
                                child: ListView.builder(
                                  itemCount: items.length,
                                  itemBuilder: (_, i) {
                                    final it = items[i];
                                    final q = stockMap[it.id] ?? Decimal.zero;
                                    return ListTile(
                                      title: Text(it.name),
                                      subtitle: Text('حساب المخزون: ${it.inventoryChartCode} • تكلفة: ${it.costDecimal}'),
                                      trailing: Text('${q.toStringAsFixed(2)} ${it.unit}'),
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
                                    Text('إجمالي الكمية: ${totalQty.toStringAsFixed(2)}', style: const TextStyle(color: Colors.white)),
                                    Text('إجمالي التكلفة: ${totalCost.toStringAsFixed(2)}', style: const TextStyle(color: Colors.white)),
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
              ],
            );
          },
        ),
      ),
    );
  }

  Future<void> _openTransferDialog(BuildContext context) async {
    final warehouses = await widget.db.watchWarehouses().first;
    final items = await widget.db.watchItems(includeInactive: false).first;
    if (warehouses.length < 2 || items.isEmpty) {
      if (!context.mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('يلزم وجود مخزنين على الأقل وصنف واحد للتحويل')),
      );
      return;
    }

    int itemId = items.first.id;
    int fromWh = warehouses.first.id;
    int toWh = warehouses[1].id;
    final qtyCtrl = TextEditingController(text: '1');

    if (!context.mounted) return;
    await showDialog(
      context: context,
      builder: (ctx) => Directionality(
        textDirection: TextDirection.rtl,
        child: StatefulBuilder(
          builder: (ctx, setLocal) => AlertDialog(
            title: const Text('تحويل كمية بين المخازن'),
            content: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                DropdownButtonFormField<int>(
                  value: itemId,
                  decoration: const InputDecoration(labelText: 'الصنف'),
                  items: items.map((it) => DropdownMenuItem(value: it.id, child: Text(it.name))).toList(),
                  onChanged: (v) => setLocal(() => itemId = v ?? itemId),
                ),
                DropdownButtonFormField<int>(
                  value: fromWh,
                  decoration: const InputDecoration(labelText: 'من مخزن'),
                  items: warehouses.map((w) => DropdownMenuItem(value: w.id, child: Text(w.name))).toList(),
                  onChanged: (v) => setLocal(() => fromWh = v ?? fromWh),
                ),
                DropdownButtonFormField<int>(
                  value: toWh,
                  decoration: const InputDecoration(labelText: 'إلى مخزن'),
                  items: warehouses.map((w) => DropdownMenuItem(value: w.id, child: Text(w.name))).toList(),
                  onChanged: (v) => setLocal(() => toWh = v ?? toWh),
                ),
                TextField(
                  controller: qtyCtrl,
                  keyboardType: const TextInputType.numberWithOptions(decimal: true),
                  decoration: const InputDecoration(labelText: 'الكمية'),
                ),
              ],
            ),
            actions: [
              TextButton(onPressed: () => Navigator.pop(ctx), child: const Text('إلغاء')),
              ElevatedButton(
                onPressed: () async {
                  final qty = Decimal.tryParse(qtyCtrl.text.trim()) ?? Decimal.zero;
                  try {
                    await widget.db.transferStockBetweenWarehouses(
                      itemId: itemId,
                      fromWarehouseId: fromWh,
                      toWarehouseId: toWh,
                      qty: qty,
                    );
                    if (ctx.mounted) Navigator.pop(ctx);
                  } catch (e) {
                    if (ctx.mounted) {
                      ScaffoldMessenger.of(ctx).showSnackBar(SnackBar(content: Text('$e')));
                    }
                  }
                },
                child: const Text('تنفيذ التحويل'),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
