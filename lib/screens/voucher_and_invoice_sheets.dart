import 'package:decimal/decimal.dart';
import 'package:drift/drift.dart' as drift;
import 'package:flutter/material.dart';
import '../database/app_database.dart';

class VoucherAndInvoiceSheets {
  static Future<void> openNewVoucherDialog(
    BuildContext context,
    AppDatabase db, {
    String initialModuleKey = 'customers',
    int? initialAccountId,
  }) async {
    final titleCtrl = TextEditingController();
    final amountCtrl = TextEditingController();
    final notesCtrl = TextEditingController();
    String moduleKey = initialModuleKey;
    int? selectedAccountId = initialAccountId;
    String side = 'DEBIT'; // مدين | دائن
    String currency = 'LOCAL';

    await showDialog(
      context: context,
      builder: (ctx) => Directionality(
        textDirection: TextDirection.rtl,
        child: StatefulBuilder(
          builder: (ctx, setLocal) => AlertDialog(
            title: const Text('سند جديد'),
            content: SingleChildScrollView(
              child: Column(
                mainAxisSize: MainAxisSize.min,
                children: [
                  DropdownButtonFormField<String>(
                    value: moduleKey,
                    decoration: const InputDecoration(labelText: 'القسم'),
                    items: const [
                      DropdownMenuItem(value: 'customers', child: Text('العملاء')),
                      DropdownMenuItem(value: 'suppliers', child: Text('الموردين')),
                      DropdownMenuItem(value: 'employees', child: Text('الموظفين')),
                      DropdownMenuItem(value: 'expenses', child: Text('المصاريف')),
                      DropdownMenuItem(value: 'cash_banks', child: Text('الصناديق والبنوك')),
                    ],
                    onChanged: (v) => setLocal(() {
                      moduleKey = v ?? 'customers';
                      selectedAccountId = null;
                    }),
                  ),
                  StreamBuilder<List<Account>>(
                    stream: db.watchAccountsByModule(moduleKey, includeInactive: false),
                    builder: (_, snap) {
                      final accs = snap.data ?? const [];
                      return DropdownButtonFormField<int?>(
                        value: accs.any((a) => a.id == selectedAccountId) ? selectedAccountId : null,
                        decoration: const InputDecoration(labelText: 'الحساب المرتبط'),
                        items: [
                          const DropdownMenuItem<int?>(value: null, child: Text('بدون ربط بحساب محدد')),
                          ...accs.map((a) => DropdownMenuItem<int?>(value: a.id, child: Text(a.name))),
                        ],
                        onChanged: (v) => setLocal(() => selectedAccountId = v),
                      );
                    },
                  ),
                  DropdownButtonFormField<String>(
                    value: currency,
                    decoration: const InputDecoration(labelText: 'العملة'),
                    items: const [
                      DropdownMenuItem(value: 'LOCAL', child: Text('عملة محلية')),
                      DropdownMenuItem(value: 'SAR', child: Text('ريال سعودي')),
                      DropdownMenuItem(value: 'USD', child: Text('دولار')),
                    ],
                    onChanged: (v) => setLocal(() => currency = v ?? 'LOCAL'),
                  ),
                  Row(
                    children: [
                      Expanded(
                        child: RadioListTile<String>(
                          title: const Text('مدين'),
                          value: 'DEBIT',
                          groupValue: side,
                          onChanged: (v) => setLocal(() => side = v ?? 'DEBIT'),
                        ),
                      ),
                      Expanded(
                        child: RadioListTile<String>(
                          title: const Text('دائن'),
                          value: 'CREDIT',
                          groupValue: side,
                          onChanged: (v) => setLocal(() => side = v ?? 'CREDIT'),
                        ),
                      ),
                    ],
                  ),
                  TextField(controller: titleCtrl, decoration: const InputDecoration(labelText: 'البيان / الحساب')),
                  TextField(
                    controller: amountCtrl,
                    keyboardType: const TextInputType.numberWithOptions(decimal: true),
                    decoration: const InputDecoration(labelText: 'المبلغ'),
                  ),
                  TextField(controller: notesCtrl, decoration: const InputDecoration(labelText: 'ملاحظات')),
                ],
              ),
            ),
            actions: [
              TextButton(onPressed: () => Navigator.pop(ctx), child: const Text('إغلاق')),
              ElevatedButton(
                onPressed: () async {
                  final amt = Decimal.tryParse(amountCtrl.text.trim());
                  if (amt == null || amt <= Decimal.zero) return;
                  final now = DateTime.now();
                  final key = 'VCH_${now.microsecondsSinceEpoch}';
                  final offsetModule = moduleKey == 'cash_banks' ? 'general_journal' : 'cash_banks';
                  final offsetSide = side == 'DEBIT' ? 'CREDIT' : 'DEBIT';
                  final title = titleCtrl.text.trim().isEmpty ? 'سند محاسبي' : titleCtrl.text.trim();

                  await db.insertBalancedJournal([
                    LedgerEntriesCompanion.insert(
                      idempotencyKey: '${key}_MAIN',
                      moduleKey: moduleKey,
                      accountId: drift.Value(selectedAccountId),
                      entryType: 'VOUCHER',
                      currencyCode: drift.Value(currency),
                      title: title,
                      side: side,
                      amountDecimal: amt.toString(),
                      notes: drift.Value(notesCtrl.text.trim()),
                      createdAt: now.toIso8601String(),
                    ),
                    LedgerEntriesCompanion.insert(
                      idempotencyKey: '${key}_OFFSET',
                      moduleKey: offsetModule,
                      entryType: 'VOUCHER_OFFSET',
                      currencyCode: drift.Value(currency),
                      title: 'مقابل: $title',
                      side: offsetSide,
                      amountDecimal: amt.toString(),
                      notes: drift.Value(notesCtrl.text.trim()),
                      createdAt: now.toIso8601String(),
                    ),
                  ]);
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

  static Future<void> openMultiJournalDialog(BuildContext context, AppDatabase db) async {
    final rows = <_JournalRowInput>[_JournalRowInput(), _JournalRowInput()..side = 'CREDIT'];
    String currency = 'LOCAL';

    await showDialog(
      context: context,
      builder: (ctx) => Directionality(
        textDirection: TextDirection.rtl,
        child: StatefulBuilder(
          builder: (ctx, setLocal) {
            var sumDebit = Decimal.zero;
            var sumCredit = Decimal.zero;
            for (final r in rows) {
              final v = Decimal.tryParse(r.amountCtrl.text.trim()) ?? Decimal.zero;
              if (r.side == 'DEBIT') {
                sumDebit += v;
              } else {
                sumCredit += v;
              }
            }
            final balanced = sumDebit == sumCredit && sumDebit > Decimal.zero;

            return AlertDialog(
              title: const Text('قيد متعدد'),
              content: SizedBox(
                width: double.maxFinite,
                child: SingleChildScrollView(
                  child: Column(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      DropdownButtonFormField<String>(
                        value: currency,
                        decoration: const InputDecoration(labelText: 'العملة'),
                        items: const [
                          DropdownMenuItem(value: 'LOCAL', child: Text('عملة محلية')),
                          DropdownMenuItem(value: 'SAR', child: Text('ريال سعودي')),
                          DropdownMenuItem(value: 'USD', child: Text('دولار')),
                        ],
                        onChanged: (v) => setLocal(() => currency = v ?? 'LOCAL'),
                      ),
                      const SizedBox(height: 8),
                      ...rows.asMap().entries.map((entry) {
                        final idx = entry.key;
                        final r = entry.value;
                        return Card(
                          margin: const EdgeInsets.only(bottom: 8),
                          child: Padding(
                            padding: const EdgeInsets.all(8),
                            child: Column(
                              children: [
                                TextField(
                                  controller: r.titleCtrl,
                                  decoration: InputDecoration(labelText: 'حساب / بيان #${idx + 1}'),
                                ),
                                Row(
                                  children: [
                                    Expanded(
                                      child: TextField(
                                        controller: r.amountCtrl,
                                        keyboardType: const TextInputType.numberWithOptions(decimal: true),
                                        decoration: const InputDecoration(labelText: 'المبلغ'),
                                        onChanged: (_) => setLocal(() {}),
                                      ),
                                    ),
                                    const SizedBox(width: 8),
                                    DropdownButton<String>(
                                      value: r.side,
                                      items: const [
                                        DropdownMenuItem(value: 'DEBIT', child: Text('مدين')),
                                        DropdownMenuItem(value: 'CREDIT', child: Text('دائن')),
                                      ],
                                      onChanged: (v) => setLocal(() => r.side = v ?? 'DEBIT'),
                                    ),
                                  ],
                                ),
                              ],
                            ),
                          ),
                        );
                      }),
                      TextButton.icon(
                        onPressed: () => setLocal(() => rows.add(_JournalRowInput())),
                        icon: const Icon(Icons.add),
                        label: const Text('إضافة سطر'),
                      ),
                      const Divider(),
                      Text('مدين: ${sumDebit.toStringAsFixed(2)} | دائن: ${sumCredit.toStringAsFixed(2)}'),
                      Text(
                        balanced ? 'القيد متوازن' : 'القيد غير متوازن (يجب تساوي الطرفين)',
                        style: TextStyle(color: balanced ? Colors.green : Colors.red, fontSize: 12),
                      ),
                    ],
                  ),
                ),
              ),
              actions: [
                TextButton(onPressed: () => Navigator.pop(ctx), child: const Text('إغلاق')),
                ElevatedButton(
                  onPressed: !balanced
                      ? null
                      : () async {
                          final now = DateTime.now();
                          final batchKey = 'MJ_${now.microsecondsSinceEpoch}';
                          final companions = <LedgerEntriesCompanion>[];
                          for (var i = 0; i < rows.length; i++) {
                            final r = rows[i];
                            final v = Decimal.tryParse(r.amountCtrl.text.trim()) ?? Decimal.zero;
                            if (v <= Decimal.zero) continue;
                            companions.add(
                              LedgerEntriesCompanion.insert(
                                idempotencyKey: '${batchKey}_$i',
                                moduleKey: 'general_journal',
                                entryType: 'JOURNAL_MULTI',
                                currencyCode: drift.Value(currency),
                                title: r.titleCtrl.text.trim().isEmpty ? 'سطر قيد ${i + 1}' : r.titleCtrl.text.trim(),
                                side: r.side,
                                amountDecimal: v.toString(),
                                createdAt: now.toIso8601String(),
                              ),
                            );
                          }
                          await db.insertMultiJournalLines(companions);
                          if (ctx.mounted) Navigator.pop(ctx);
                        },
                  child: const Text('حفظ'),
                ),
              ],
            );
          },
        ),
      ),
    );
  }

  static Future<void> openInvoiceDialog(
    BuildContext context,
    AppDatabase db, {
    String documentType = 'INVOICE',
    String kind = 'SALE',
  }) async {
    final docNoCtrl = TextEditingController();
    final itemNameCtrl = TextEditingController();
    final qtyCtrl = TextEditingController(text: '1');
    final costCtrl = TextEditingController(text: '0.00');
    final priceCtrl = TextEditingController(text: '0.00');
    final discountPctCtrl = TextEditingController(text: '0');
    final taxPctCtrl = TextEditingController(text: '0');
    final shippingCtrl = TextEditingController(text: '0.00');
    final paidCtrl = TextEditingController(text: '0.00');
    String paymentMode = 'CASH';
    String paperSize = '80mm';
    String currency = 'LOCAL';
    int? selectedAccountId;
    int? selectedItemId;
    int? selectedWarehouseId;

    final settings = await db.watchSettings().first;
    final allowNegativeStock = settings?.allowNegativeStock ?? false;
    final allowSellBelowCost = settings?.allowSellBelowCost ?? false;
    final useWeightedAverage = settings?.useWeightedAverage ?? true;
    final accountModule = kind == 'PURCHASE' ? 'suppliers' : 'customers';

    await showDialog(
      context: context,
      builder: (ctx) => Directionality(
        textDirection: TextDirection.rtl,
        child: StatefulBuilder(
          builder: (ctx, setLocal) {
            final qty = Decimal.tryParse(qtyCtrl.text.trim()) ?? Decimal.zero;
            final cost = Decimal.tryParse(costCtrl.text.trim()) ?? Decimal.zero;
            final price = Decimal.tryParse(priceCtrl.text.trim()) ?? Decimal.zero;
            final discPct = Decimal.tryParse(discountPctCtrl.text.trim()) ?? Decimal.zero;
            final taxPct = Decimal.tryParse(taxPctCtrl.text.trim()) ?? Decimal.zero;
            final shipping = Decimal.tryParse(shippingCtrl.text.trim()) ?? Decimal.zero;

            final gross = qty * price;
            final hundred = Decimal.fromInt(100);
            final discount = ((gross * discPct) / hundred).toDecimal(scaleOnInfinitePrecision: 6);
            final afterDisc = gross - discount;
            final tax = ((afterDisc * taxPct) / hundred).toDecimal(scaleOnInfinitePrecision: 6);
            final net = afterDisc + tax + shipping;
            final profit = (price - cost) * qty - discount;

            return AlertDialog(
              title: Text(documentType == 'QUOTE'
                  ? 'عروض / طلبيات'
                  : (kind == 'SALE' ? 'فاتورة بيع' : 'فاتورة شراء')),
              content: SingleChildScrollView(
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    Row(
                      children: [
                        ChoiceChip(
                          label: const Text('80mm'),
                          selected: paperSize == '80mm',
                          onSelected: (_) => setLocal(() => paperSize = '80mm'),
                        ),
                        const SizedBox(width: 8),
                        ChoiceChip(
                          label: const Text('A4'),
                          selected: paperSize == 'A4',
                          onSelected: (_) => setLocal(() => paperSize = 'A4'),
                        ),
                        const Spacer(),
                        DropdownButton<String>(
                          value: currency,
                          items: const [
                            DropdownMenuItem(value: 'LOCAL', child: Text('ر.ي')),
                            DropdownMenuItem(value: 'SAR', child: Text('ر.س')),
                            DropdownMenuItem(value: 'USD', child: Text('\$')),
                          ],
                          onChanged: (v) => setLocal(() => currency = v ?? 'LOCAL'),
                        ),
                      ],
                    ),
                    StreamBuilder<List<Account>>(
                      stream: db.watchAccountsByModule(accountModule, includeInactive: false),
                      builder: (_, snap) {
                        final accs = snap.data ?? const [];
                        return DropdownButtonFormField<int?>(
                          value: accs.any((a) => a.id == selectedAccountId) ? selectedAccountId : null,
                          decoration: InputDecoration(
                            labelText: kind == 'PURCHASE' ? 'المورد' : 'العميل',
                          ),
                          items: [
                            const DropdownMenuItem<int?>(value: null, child: Text('نقدي / عام')),
                            ...accs.map((a) => DropdownMenuItem<int?>(value: a.id, child: Text(a.name))),
                          ],
                          onChanged: (v) => setLocal(() => selectedAccountId = v),
                        );
                      },
                    ),
                    StreamBuilder<List<Warehouse>>(
                      stream: db.watchWarehouses(),
                      builder: (_, snap) {
                        final whs = snap.data ?? const [];
                        return DropdownButtonFormField<int?>(
                          value: whs.any((w) => w.id == selectedWarehouseId) ? selectedWarehouseId : null,
                          decoration: const InputDecoration(labelText: 'المخزن'),
                          items: [
                            const DropdownMenuItem<int?>(value: null, child: Text('المخزن الافتراضي')),
                            ...whs.map((w) => DropdownMenuItem<int?>(value: w.id, child: Text(w.name))),
                          ],
                          onChanged: (v) => setLocal(() => selectedWarehouseId = v),
                        );
                      },
                    ),
                    StreamBuilder<List<Item>>(
                      stream: db.watchItems(),
                      builder: (_, snap) {
                        final items = snap.data ?? const [];
                        return DropdownButtonFormField<int?>(
                          value: items.any((it) => it.id == selectedItemId) ? selectedItemId : null,
                          decoration: const InputDecoration(labelText: 'اختيار صنف من الملف'),
                          items: [
                            const DropdownMenuItem<int?>(value: null, child: Text('إدخال يدوي')),
                            ...items.map((it) => DropdownMenuItem<int?>(value: it.id, child: Text(it.name))),
                          ],
                          onChanged: (v) {
                            setLocal(() {
                              selectedItemId = v;
                              if (v != null) {
                                final chosen = items.firstWhere((it) => it.id == v);
                                itemNameCtrl.text = chosen.name;
                                costCtrl.text = chosen.costDecimal;
                                priceCtrl.text = chosen.sellPriceDecimal;
                              }
                            });
                          },
                        );
                      },
                    ),
                    TextField(controller: docNoCtrl, decoration: const InputDecoration(labelText: 'رقم الفاتورة')),
                    if (documentType == 'INVOICE')
                      Row(
                        children: [
                          Expanded(
                            child: RadioListTile<String>(
                              title: const Text('نقداً'),
                              value: 'CASH',
                              groupValue: paymentMode,
                              onChanged: (v) => setLocal(() => paymentMode = v ?? 'CASH'),
                            ),
                          ),
                          Expanded(
                            child: RadioListTile<String>(
                              title: const Text('آجل'),
                              value: 'CREDIT',
                              groupValue: paymentMode,
                              onChanged: (v) => setLocal(() => paymentMode = v ?? 'CREDIT'),
                            ),
                          ),
                        ],
                      ),
                    TextField(controller: itemNameCtrl, decoration: const InputDecoration(labelText: 'اسم الصنف')),
                    Row(
                      children: [
                        Expanded(
                          child: TextField(
                            controller: qtyCtrl,
                            keyboardType: const TextInputType.numberWithOptions(decimal: true),
                            decoration: const InputDecoration(labelText: 'العدد'),
                            onChanged: (_) => setLocal(() {}),
                          ),
                        ),
                        const SizedBox(width: 8),
                        Expanded(
                          child: TextField(
                            controller: costCtrl,
                            keyboardType: const TextInputType.numberWithOptions(decimal: true),
                            decoration: const InputDecoration(labelText: 'التكلفة'),
                            onChanged: (_) => setLocal(() {}),
                          ),
                        ),
                        const SizedBox(width: 8),
                        Expanded(
                          child: TextField(
                            controller: priceCtrl,
                            keyboardType: const TextInputType.numberWithOptions(decimal: true),
                            decoration: const InputDecoration(labelText: 'السعر'),
                            onChanged: (_) => setLocal(() {}),
                          ),
                        ),
                      ],
                    ),
                    Row(
                      children: [
                        Expanded(
                          child: TextField(
                            controller: discountPctCtrl,
                            keyboardType: const TextInputType.numberWithOptions(decimal: true),
                            decoration: const InputDecoration(labelText: 'نسبة الخصم %'),
                            onChanged: (_) => setLocal(() {}),
                          ),
                        ),
                        const SizedBox(width: 8),
                        Expanded(
                          child: TextField(
                            controller: taxPctCtrl,
                            keyboardType: const TextInputType.numberWithOptions(decimal: true),
                            decoration: const InputDecoration(labelText: 'نسبة الضريبة %'),
                            onChanged: (_) => setLocal(() {}),
                          ),
                        ),
                      ],
                    ),
                    Row(
                      children: [
                        Expanded(
                          child: TextField(
                            controller: shippingCtrl,
                            keyboardType: const TextInputType.numberWithOptions(decimal: true),
                            decoration: const InputDecoration(labelText: 'أجور النقل'),
                            onChanged: (_) => setLocal(() {}),
                          ),
                        ),
                        const SizedBox(width: 8),
                        Expanded(
                          child: TextField(
                            controller: paidCtrl,
                            keyboardType: const TextInputType.numberWithOptions(decimal: true),
                            decoration: const InputDecoration(labelText: 'المبلغ المستلم/المدفوع'),
                          ),
                        ),
                      ],
                    ),
                    const SizedBox(height: 8),
                    Text('الإجمالي: ${gross.toStringAsFixed(2)} | صافي الفاتورة: ${net.toStringAsFixed(2)}'),
                    Text(
                      'الربح التقديري: ${profit.toStringAsFixed(2)}',
                      style: TextStyle(
                        fontWeight: FontWeight.bold,
                        color: profit >= Decimal.zero ? Colors.green : Colors.red,
                      ),
                    ),
                  ],
                ),
              ),
              actions: [
                TextButton(onPressed: () => Navigator.pop(ctx), child: const Text('إغلاق')),
                ElevatedButton(
                  onPressed: () async {
                    if (qty <= Decimal.zero || net <= Decimal.zero) return;

                    if (documentType == 'INVOICE' && kind == 'SALE' && !allowSellBelowCost && price < cost) {
                      if (ctx.mounted) {
                        ScaffoldMessenger.of(context).showSnackBar(
                          const SnackBar(content: Text('البيع بأقل من التكلفة معطّل في الإعدادات')),
                        );
                      }
                      return;
                    }

                    final now = DateTime.now();
                    final docNum = docNoCtrl.text.trim().isEmpty
                        ? '${now.millisecondsSinceEpoch}'
                        : docNoCtrl.text.trim();

                    final line = InvoiceLinesCompanion.insert(
                      documentType: documentType,
                      docNumber: docNum,
                      kind: kind,
                      paymentMode: drift.Value(paymentMode),
                      warehouseId: drift.Value(selectedWarehouseId),
                      accountId: drift.Value(selectedAccountId),
                      itemId: drift.Value(selectedItemId),
                      itemName: itemNameCtrl.text.trim().isEmpty ? 'صنف ملابس' : itemNameCtrl.text.trim(),
                      qtyDecimal: qty.toString(),
                      unitCostDecimal: drift.Value(cost.toString()),
                      unitPriceDecimal: price.toString(),
                      discountPercentDecimal: drift.Value(discPct.toString()),
                      taxPercentDecimal: drift.Value(taxPct.toString()),
                      shippingDecimal: drift.Value(shipping.toString()),
                      paidAmountDecimal: drift.Value(
                        (Decimal.tryParse(paidCtrl.text.trim()) ?? Decimal.zero).toString(),
                      ),
                      currencyCode: drift.Value(currency),
                      createdAt: now.toIso8601String(),
                    );

                    if (documentType != 'INVOICE') {
                      await db.saveInvoiceTransaction(
                        lines: [line],
                        journalEntries: [
                          LedgerEntriesCompanion.insert(
                            idempotencyKey: 'QUOTE_${docNum}_DR',
                            moduleKey: 'quotes',
                            accountId: drift.Value(selectedAccountId),
                            entryType: 'QUOTE',
                            currencyCode: drift.Value(currency),
                            title: 'عرض/طلبية #$docNum',
                            side: 'DEBIT',
                            amountDecimal: net.toString(),
                            createdAt: now.toIso8601String(),
                          ),
                          LedgerEntriesCompanion.insert(
                            idempotencyKey: 'QUOTE_${docNum}_CR',
                            moduleKey: 'quotes',
                            entryType: 'QUOTE_MEMO',
                            currencyCode: drift.Value(currency),
                            title: 'مقابل عرض/طلبية #$docNum',
                            side: 'CREDIT',
                            amountDecimal: net.toString(),
                            createdAt: now.toIso8601String(),
                          ),
                        ],
                      );
                      if (ctx.mounted) Navigator.pop(ctx);
                      return;
                    }

                    final movements = <StockMovementsCompanion>[];
                    if (selectedItemId != null) {
                      final isPurchase = kind == 'PURCHASE';
                      final delta = isPurchase ? qty : -qty;
                      if (!isPurchase && !allowNegativeStock) {
                        final currentQty = await db.getItemCurrentStock(
                          selectedItemId!,
                          warehouseId: selectedWarehouseId,
                        );
                        if (currentQty < qty) {
                          if (ctx.mounted) {
                            ScaffoldMessenger.of(context).showSnackBar(
                              SnackBar(content: Text('الرصيد المتاح ($currentQty) لا يكفي لإتمام البيع')),
                            );
                          }
                          return;
                        }
                      }
                      movements.add(
                        StockMovementsCompanion.insert(
                          idempotencyKey: 'MOV_${kind}_$docNum',
                          itemId: selectedItemId!,
                          warehouseId: drift.Value(selectedWarehouseId),
                          docNumber: drift.Value(docNum),
                          movementType: isPurchase ? 'PURCHASE_IN' : 'SALE_OUT',
                          qtyDeltaDecimal: delta.toString(),
                          unitCostDecimal: drift.Value(cost.toString()),
                          currencyCode: drift.Value(currency),
                          createdAt: now.toIso8601String(),
                        ),
                      );
                    }

                    final journals = <LedgerEntriesCompanion>[];
                    final key = 'INV_${kind}_$docNum';
                    if (kind == 'SALE') {
                      journals.add(
                        LedgerEntriesCompanion.insert(
                          idempotencyKey: '${key}_DR',
                          moduleKey: paymentMode == 'CASH' ? 'cash_banks' : 'customers',
                          accountId: drift.Value(selectedAccountId),
                          entryType: 'INVOICE_SALE',
                          subBucket: drift.Value('${paymentMode}_SALE'),
                          currencyCode: drift.Value(currency),
                          title: 'فاتورة بيع #$docNum ($paperSize)',
                          side: 'DEBIT',
                          amountDecimal: net.toString(),
                          createdAt: now.toIso8601String(),
                        ),
                      );
                      journals.add(
                        LedgerEntriesCompanion.insert(
                          idempotencyKey: '${key}_CR',
                          moduleKey: 'sales',
                          entryType: 'INVOICE_SALE',
                          subBucket: drift.Value('${paymentMode}_SALE'),
                          currencyCode: drift.Value(currency),
                          title: 'إيراد مبيعات #$docNum',
                          side: 'CREDIT',
                          amountDecimal: net.toString(),
                          createdAt: now.toIso8601String(),
                        ),
                      );
                      final cogs = qty * cost;
                      if (cogs > Decimal.zero) {
                        journals.add(
                          LedgerEntriesCompanion.insert(
                            idempotencyKey: '${key}_COGS_DR',
                            moduleKey: 'cogs',
                            entryType: 'COGS',
                            currencyCode: drift.Value(currency),
                            title: 'تكلفة بضاعة مباعة #$docNum',
                            side: 'DEBIT',
                            amountDecimal: cogs.toString(),
                            createdAt: now.toIso8601String(),
                          ),
                        );
                        journals.add(
                          LedgerEntriesCompanion.insert(
                            idempotencyKey: '${key}_COGS_CR',
                            moduleKey: 'inventory',
                            entryType: 'COGS',
                            currencyCode: drift.Value(currency),
                            title: 'تخفيض المخزون لتكلفة #$docNum',
                            side: 'CREDIT',
                            amountDecimal: cogs.toString(),
                            createdAt: now.toIso8601String(),
                          ),
                        );
                      }
                    } else {
                      journals.add(
                        LedgerEntriesCompanion.insert(
                          idempotencyKey: '${key}_DR',
                          moduleKey: 'inventory',
                          entryType: 'INVOICE_PURCHASE',
                          subBucket: drift.Value('${paymentMode}_PURCHASE'),
                          currencyCode: drift.Value(currency),
                          title: 'مشتريات مخزون #$docNum ($paperSize)',
                          side: 'DEBIT',
                          amountDecimal: net.toString(),
                          createdAt: now.toIso8601String(),
                        ),
                      );
                      journals.add(
                        LedgerEntriesCompanion.insert(
                          idempotencyKey: '${key}_CR',
                          moduleKey: paymentMode == 'CASH' ? 'cash_banks' : 'suppliers',
                          accountId: drift.Value(selectedAccountId),
                          entryType: 'INVOICE_PURCHASE',
                          subBucket: drift.Value('${paymentMode}_PURCHASE'),
                          currencyCode: drift.Value(currency),
                          title: 'فاتورة شراء #$docNum',
                          side: 'CREDIT',
                          amountDecimal: net.toString(),
                          createdAt: now.toIso8601String(),
                        ),
                      );
                    }

                    await db.saveInvoiceTransaction(
                      lines: [line],
                      journalEntries: journals,
                      movements: movements,
                      useWeightedAverage: useWeightedAverage,
                    );
                    if (ctx.mounted) Navigator.pop(ctx);
                  },
                  child: const Text('حفظ'),
                ),
              ],
            );
          },
        ),
      ),
    );
  }

  static Future<void> openRemittanceDialog(BuildContext context, AppDatabase db) async {
    final senderCtrl = TextEditingController();
    final receiverCtrl = TextEditingController();
    final amountCtrl = TextEditingController();
    final feeCtrl = TextEditingController(text: '0.00');
    final companyCtrl = TextEditingController();
    String currency = 'LOCAL';

    await showDialog(
      context: context,
      builder: (ctx) => Directionality(
        textDirection: TextDirection.rtl,
        child: StatefulBuilder(
          builder: (ctx, setLocal) => AlertDialog(
            title: const Text('حوالة جديدة'),
            content: SingleChildScrollView(
              child: Column(
                mainAxisSize: MainAxisSize.min,
                children: [
                  TextField(controller: senderCtrl, decoration: const InputDecoration(labelText: 'المرسل')),
                  TextField(controller: receiverCtrl, decoration: const InputDecoration(labelText: 'المستلم')),
                  TextField(controller: companyCtrl, decoration: const InputDecoration(labelText: 'شركة الصرافة')),
                  TextField(
                    controller: amountCtrl,
                    keyboardType: const TextInputType.numberWithOptions(decimal: true),
                    decoration: const InputDecoration(labelText: 'مبلغ الحوالة'),
                  ),
                  TextField(
                    controller: feeCtrl,
                    keyboardType: const TextInputType.numberWithOptions(decimal: true),
                    decoration: const InputDecoration(labelText: 'العمولة'),
                  ),
                  DropdownButtonFormField<String>(
                    value: currency,
                    decoration: const InputDecoration(labelText: 'العملة'),
                    items: const [
                      DropdownMenuItem(value: 'LOCAL', child: Text('عملة محلية')),
                      DropdownMenuItem(value: 'SAR', child: Text('ريال سعودي')),
                      DropdownMenuItem(value: 'USD', child: Text('دولار')),
                    ],
                    onChanged: (v) => setLocal(() => currency = v ?? 'LOCAL'),
                  ),
                ],
              ),
            ),
            actions: [
              TextButton(onPressed: () => Navigator.pop(ctx), child: const Text('إغلاق')),
              ElevatedButton(
                onPressed: () async {
                  final amt = Decimal.tryParse(amountCtrl.text.trim()) ?? Decimal.zero;
                  final fee = Decimal.tryParse(feeCtrl.text.trim()) ?? Decimal.zero;
                  if (amt <= Decimal.zero) return;
                  final now = DateTime.now();
                  final key = 'REMIT_${now.microsecondsSinceEpoch}';
                  final lines = <LedgerEntriesCompanion>[
                    LedgerEntriesCompanion.insert(
                      idempotencyKey: '${key}_DR',
                      moduleKey: 'customers',
                      entryType: 'REMIT_OUT',
                      currencyCode: drift.Value(currency),
                      title: 'حوالة: ${senderCtrl.text.trim()} -> ${receiverCtrl.text.trim()}',
                      side: 'DEBIT',
                      amountDecimal: amt.toString(),
                      feeDecimal: drift.Value(fee.toString()),
                      partySender: drift.Value(senderCtrl.text.trim()),
                      partyReceiver: drift.Value(receiverCtrl.text.trim()),
                      transferCompany: drift.Value(companyCtrl.text.trim()),
                      createdAt: now.toIso8601String(),
                    ),
                    LedgerEntriesCompanion.insert(
                      idempotencyKey: '${key}_CR',
                      moduleKey: 'cash_banks',
                      entryType: 'REMIT_OUT_CASH',
                      currencyCode: drift.Value(currency),
                      title: 'صرف حوالة عبر ${companyCtrl.text.trim()}',
                      side: 'CREDIT',
                      amountDecimal: amt.toString(),
                      createdAt: now.toIso8601String(),
                    ),
                  ];
                  if (fee > Decimal.zero) {
                    lines.add(
                      LedgerEntriesCompanion.insert(
                        idempotencyKey: '${key}_FEE_DR',
                        moduleKey: 'expenses',
                        entryType: 'REMIT_FEE',
                        subBucket: const drift.Value('REMIT_FEE'),
                        currencyCode: drift.Value(currency),
                        title: 'عمولة حوالة (${companyCtrl.text.trim()})',
                        side: 'DEBIT',
                        amountDecimal: fee.toString(),
                        createdAt: now.toIso8601String(),
                      ),
                    );
                    lines.add(
                      LedgerEntriesCompanion.insert(
                        idempotencyKey: '${key}_FEE_CR',
                        moduleKey: 'cash_banks',
                        entryType: 'REMIT_FEE_CASH',
                        subBucket: const drift.Value('REMIT_FEE'),
                        currencyCode: drift.Value(currency),
                        title: 'خصم عمولة حوالة (${companyCtrl.text.trim()})',
                        side: 'CREDIT',
                        amountDecimal: fee.toString(),
                        createdAt: now.toIso8601String(),
                      ),
                    );
                  }
                  await db.insertMultiJournalLines(lines);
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

  static Future<void> openFxExchangeDialog(BuildContext context, AppDatabase db) async {
    final amountCtrl = TextEditingController();
    final rateCtrl = TextEditingController(text: '1.00');
    String fromCur = 'SAR';
    String toCur = 'LOCAL';

    await showDialog(
      context: context,
      builder: (ctx) => Directionality(
        textDirection: TextDirection.rtl,
        child: StatefulBuilder(
          builder: (ctx, setLocal) => AlertDialog(
            title: const Text('صرف عملات'),
            content: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                Row(
                  children: [
                    Expanded(
                      child: DropdownButtonFormField<String>(
                        value: fromCur,
                        decoration: const InputDecoration(labelText: 'من'),
                        items: const [
                          DropdownMenuItem(value: 'LOCAL', child: Text('عملة محلية')),
                          DropdownMenuItem(value: 'SAR', child: Text('ريال سعودي')),
                          DropdownMenuItem(value: 'USD', child: Text('دولار')),
                        ],
                        onChanged: (v) => setLocal(() => fromCur = v ?? 'SAR'),
                      ),
                    ),
                    const SizedBox(width: 8),
                    Expanded(
                      child: DropdownButtonFormField<String>(
                        value: toCur,
                        decoration: const InputDecoration(labelText: 'إلى'),
                        items: const [
                          DropdownMenuItem(value: 'LOCAL', child: Text('عملة محلية')),
                          DropdownMenuItem(value: 'SAR', child: Text('ريال سعودي')),
                          DropdownMenuItem(value: 'USD', child: Text('دولار')),
                        ],
                        onChanged: (v) => setLocal(() => toCur = v ?? 'LOCAL'),
                      ),
                    ),
                  ],
                ),
                TextField(
                  controller: amountCtrl,
                  keyboardType: const TextInputType.numberWithOptions(decimal: true),
                  decoration: const InputDecoration(labelText: 'المبلغ'),
                ),
                TextField(
                  controller: rateCtrl,
                  keyboardType: const TextInputType.numberWithOptions(decimal: true),
                  decoration: const InputDecoration(labelText: 'سعر الصرف'),
                ),
              ],
            ),
            actions: [
              TextButton(onPressed: () => Navigator.pop(ctx), child: const Text('إغلاق')),
              ElevatedButton(
                onPressed: () async {
                  final amt = Decimal.tryParse(amountCtrl.text.trim()) ?? Decimal.zero;
                  final rate = Decimal.tryParse(rateCtrl.text.trim()) ?? Decimal.one;
                  if (amt <= Decimal.zero) return;
                  final now = DateTime.now();
                  final key = 'FX_${now.microsecondsSinceEpoch}';
                  final converted = amt * rate;
                  await db.insertMultiJournalLines([
                    LedgerEntriesCompanion.insert(
                      idempotencyKey: '${key}_OUT',
                      moduleKey: 'cash_banks',
                      subBucket: const drift.Value('CASH'),
                      entryType: 'FX',
                      currencyCode: drift.Value(fromCur),
                      exchangeRateDecimal: drift.Value(rate.toString()),
                      title: 'صرف عملة من $fromCur إلى $toCur',
                      side: 'DEBIT',
                      amountDecimal: amt.toString(),
                      createdAt: now.toIso8601String(),
                    ),
                    LedgerEntriesCompanion.insert(
                      idempotencyKey: '${key}_IN',
                      moduleKey: 'cash_banks',
                      subBucket: const drift.Value('CASH'),
                      entryType: 'FX',
                      currencyCode: drift.Value(toCur),
                      exchangeRateDecimal: drift.Value(rate.toString()),
                      title: 'مقابل صرف عملة $fromCur',
                      side: 'CREDIT',
                      amountDecimal: amt.toString(),
                      notes: drift.Value('Converted: ${converted.toStringAsFixed(2)} $toCur'),
                      createdAt: now.toIso8601String(),
                    ),
                  ]);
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

class _JournalRowInput {
  final titleCtrl = TextEditingController();
  final amountCtrl = TextEditingController();
  String side = 'DEBIT';
}
