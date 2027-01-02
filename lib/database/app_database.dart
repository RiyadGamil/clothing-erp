import 'dart:io';

import 'package:decimal/decimal.dart';
import 'package:drift/drift.dart';
import 'package:drift/native.dart';
import 'package:path/path.dart' as p;
import 'package:path_provider/path_provider.dart';

part 'app_database.g.dart';

class Accounts extends Table {
  IntColumn get id => integer().autoIncrement()();
  TextColumn get moduleKey => text()();
  TextColumn get name => text()();
  TextColumn get phone => text().withDefault(const Constant(''))();
  TextColumn get creditLimitDecimal => text().withDefault(const Constant('0.00'))();
  TextColumn get openingBalanceDecimal => text().withDefault(const Constant('0.00'))();
  TextColumn get openingSide => text().withDefault(const Constant('DEBIT'))();
  TextColumn get messageChannel => text().withDefault(const Constant('WHATSAPP'))();
  TextColumn get address => text().withDefault(const Constant(''))();
  TextColumn get taxNumber => text().withDefault(const Constant(''))();
  TextColumn get salaryDecimal => text().withDefault(const Constant('0.00'))();
  TextColumn get groupName => text().withDefault(const Constant(''))();
  IntColumn get sortOrder => integer().withDefault(const Constant(0))();
  TextColumn get createdAt => text()();
  BoolColumn get isActive => boolean().withDefault(const Constant(true))();
}

class Currencies extends Table {
  IntColumn get id => integer().autoIncrement()();
  TextColumn get code => text().unique()();
  TextColumn get name => text()();
  TextColumn get symbol => text()();
  TextColumn get rateDecimal => text().withDefault(const Constant('1.00'))();
  BoolColumn get isDefault => boolean().withDefault(const Constant(false))();
}

class Warehouses extends Table {
  IntColumn get id => integer().autoIncrement()();
  TextColumn get name => text()();
  TextColumn get createdAt => text()();
  BoolColumn get isActive => boolean().withDefault(const Constant(true))();
}

class Items extends Table {
  IntColumn get id => integer().autoIncrement()();
  TextColumn get barcode => text().withDefault(const Constant(''))();
  TextColumn get pieceCode => text().withDefault(const Constant(''))();
  TextColumn get name => text()();
  TextColumn get unit => text().withDefault(const Constant('قطعة'))();
  TextColumn get currencyCode => text().withDefault(const Constant('LOCAL'))();
  TextColumn get category => text().withDefault(const Constant('عام'))();
  TextColumn get costDecimal => text().withDefault(const Constant('0.00'))();
  TextColumn get sellPriceDecimal => text().withDefault(const Constant('0.00'))();
  TextColumn get openingStockDecimal => text().withDefault(const Constant('0.00'))();
  TextColumn get expiryDate => text().withDefault(const Constant(''))();
  TextColumn get createdAt => text()();
  BoolColumn get isActive => boolean().withDefault(const Constant(true))();
}

class LedgerEntries extends Table {
  IntColumn get id => integer().autoIncrement()();
  TextColumn get idempotencyKey => text().unique()();
  TextColumn get moduleKey => text()();
  IntColumn get accountId => integer().nullable()();
  TextColumn get entryType => text()();
  TextColumn get subBucket => text().withDefault(const Constant('GENERAL'))();
  TextColumn get currencyCode => text().withDefault(const Constant('LOCAL'))();
  TextColumn get title => text()();
  TextColumn get side => text()(); // DEBIT | CREDIT
  TextColumn get amountDecimal => text()();
  TextColumn get feeDecimal => text().withDefault(const Constant('0.00'))();
  TextColumn get exchangeRateDecimal => text().withDefault(const Constant('1.00'))();
  TextColumn get partySender => text().withDefault(const Constant(''))();
  TextColumn get partyReceiver => text().withDefault(const Constant(''))();
  TextColumn get transferCompany => text().withDefault(const Constant(''))();
  TextColumn get transferRef => text().withDefault(const Constant(''))();
  TextColumn get notes => text().withDefault(const Constant(''))();
  TextColumn get createdAt => text()();
  BoolColumn get isVoided => boolean().withDefault(const Constant(false))();
}

class InvoiceLines extends Table {
  IntColumn get id => integer().autoIncrement()();
  TextColumn get documentType => text()();
  TextColumn get docNumber => text()();
  TextColumn get kind => text()(); // SALE | PURCHASE | SALE_RETURN | PURCHASE_RETURN
  TextColumn get paymentMode => text().withDefault(const Constant('CASH'))();
  IntColumn get warehouseId => integer().nullable()();
  IntColumn get accountId => integer().nullable()();
  IntColumn get itemId => integer().nullable()();
  TextColumn get itemName => text()();
  TextColumn get unit => text().withDefault(const Constant('قطعة'))();
  TextColumn get qtyDecimal => text()();
  TextColumn get unitCostDecimal => text().withDefault(const Constant('0.00'))();
  TextColumn get unitPriceDecimal => text()();
  TextColumn get discountPercentDecimal => text().withDefault(const Constant('0.00'))();
  TextColumn get taxPercentDecimal => text().withDefault(const Constant('0.00'))();
  TextColumn get shippingDecimal => text().withDefault(const Constant('0.00'))();
  TextColumn get paidAmountDecimal => text().withDefault(const Constant('0.00'))();
  TextColumn get currencyCode => text().withDefault(const Constant('LOCAL'))();
  TextColumn get createdAt => text()();
  BoolColumn get isVoided => boolean().withDefault(const Constant(false))();
}

class StockMovements extends Table {
  IntColumn get id => integer().autoIncrement()();
  TextColumn get idempotencyKey => text().unique()();
  IntColumn get itemId => integer()();
  IntColumn get warehouseId => integer().nullable()();
  TextColumn get docNumber => text().withDefault(const Constant(''))();
  TextColumn get movementType => text()(); // OPENING | PURCHASE_IN | SALE_OUT | RETURN_IN | RETURN_OUT | ADJUST
  TextColumn get qtyDeltaDecimal => text()();
  TextColumn get unitCostDecimal => text().withDefault(const Constant('0.00'))();
  TextColumn get currencyCode => text().withDefault(const Constant('LOCAL'))();
  TextColumn get createdAt => text()();
  BoolColumn get isVoided => boolean().withDefault(const Constant(false))();
}

class FiscalClosings extends Table {
  IntColumn get id => integer().autoIncrement()();
  IntColumn get fiscalYear => integer().unique()();
  TextColumn get closingJournalKey => text()();
  TextColumn get netIncomeDecimal => text()();
  TextColumn get closedAt => text()();
  TextColumn get notes => text().withDefault(const Constant(''))();
}

class BackupLogs extends Table {
  IntColumn get id => integer().autoIncrement()();
  TextColumn get fileName => text()();
  TextColumn get targetType => text()();
  TextColumn get filePath => text()();
  IntColumn get sizeBytes => integer().withDefault(const Constant(0))();
  TextColumn get createdAt => text()();
}

class AppSettings extends Table {
  IntColumn get id => integer()();
  TextColumn get storeNameAr => text().withDefault(const Constant(''))();
  TextColumn get storeNameEn => text().withDefault(const Constant(''))();
  TextColumn get addressAr => text().withDefault(const Constant(''))();
  TextColumn get addressEn => text().withDefault(const Constant(''))();
  TextColumn get phone => text().withDefault(const Constant(''))();
  TextColumn get taxNumber => text().withDefault(const Constant(''))();
  TextColumn get defaultCurrency => text().withDefault(const Constant('LOCAL'))();
  TextColumn get printTarget => text().withDefault(const Constant('PDF'))();
  IntColumn get invoiceTemplate => integer().withDefault(const Constant(1))();
  IntColumn get fontScale => integer().withDefault(const Constant(4))();
  BoolColumn get yellowPaper => boolean().withDefault(const Constant(false))();
  BoolColumn get backupReminderOnExit => boolean().withDefault(const Constant(true))();
  BoolColumn get useWeightedAverage => boolean().withDefault(const Constant(true))();
  BoolColumn get allowNegativeStock => boolean().withDefault(const Constant(false))();
  BoolColumn get allowSellBelowCost => boolean().withDefault(const Constant(false))();
  BoolColumn get showDecimals => boolean().withDefault(const Constant(true))();
  BoolColumn get autoWhatsApp => boolean().withDefault(const Constant(false))();
  BoolColumn get showSignature => boolean().withDefault(const Constant(false))();
  TextColumn get statementFooterNote => text()
      .withDefault(const Constant('الرصيد صحيح إذا لم تتم المراجعة خلال سبعة أيام'))();
  TextColumn get invoiceFooterNote => text().withDefault(const Constant(''))();
  TextColumn get backupFolderPath => text().withDefault(const Constant(''))();

  @override
  Set<Column> get primaryKey => {id};
}

@DriftDatabase(tables: [
  Accounts,
  Currencies,
  Warehouses,
  Items,
  LedgerEntries,
  InvoiceLines,
  StockMovements,
  FiscalClosings,
  BackupLogs,
  AppSettings,
])
class AppDatabase extends _$AppDatabase {
  AppDatabase() : super(_openConnection());

  @override
  int get schemaVersion => 3;

  @override
  MigrationStrategy get migration => MigrationStrategy(
        onCreate: (m) async => m.createAll(),
        onUpgrade: (m, from, to) async {
          if (from < 2) {
            await m.createTable(appSettings);
          }
          if (from < 3) {
            await m.createTable(stockMovements);
            await m.createTable(fiscalClosings);
          }
        },
      );

  Stream<List<Account>> watchAccountsByModule(
    String moduleKey, {
    bool includeInactive = true,
  }) {
    final q = select(accounts)..where((t) => t.moduleKey.equals(moduleKey));
    if (!includeInactive) {
      q.where((t) => t.isActive.equals(true));
    }
    q.orderBy([(t) => OrderingTerm.asc(t.sortOrder), (t) => OrderingTerm.desc(t.id)]);
    return q.watch();
  }

  Stream<List<Account>> watchAllAccounts({bool includeInactive = true}) {
    final q = select(accounts);
    if (!includeInactive) {
      q.where((t) => t.isActive.equals(true));
    }
    q.orderBy([(t) => OrderingTerm.asc(t.sortOrder), (t) => OrderingTerm.desc(t.id)]);
    return q.watch();
  }

  Future<int> insertAccount(AccountsCompanion entry) async {
    return transaction(() async {
      final id = await into(accounts).insert(entry);
      final openBal = Decimal.tryParse(entry.openingBalanceDecimal.value) ?? Decimal.zero;
      if (openBal > Decimal.zero) {
        final side = entry.openingSide.value == 'CREDIT' ? 'CREDIT' : 'DEBIT';
        final offsetSide = side == 'DEBIT' ? 'CREDIT' : 'DEBIT';
        final key = 'OPEN_ACC_${id}_${DateTime.now().microsecondsSinceEpoch}';
        await into(ledgerEntries).insertOnConflictUpdate(
          LedgerEntriesCompanion.insert(
            idempotencyKey: '${key}_MAIN',
            moduleKey: entry.moduleKey.value,
            accountId: Value(id),
            entryType: 'OPENING_BALANCE',
            subBucket: const Value('OPENING'),
            title: 'رصيد افتتاحي: ${entry.name.value}',
            side: side,
            amountDecimal: openBal.toString(),
            createdAt: entry.createdAt.value,
          ),
        );
        await into(ledgerEntries).insertOnConflictUpdate(
          LedgerEntriesCompanion.insert(
            idempotencyKey: '${key}_OFFSET',
            moduleKey: 'equity',
            entryType: 'OPENING_BALANCE',
            subBucket: const Value('OPENING_EQUITY'),
            title: 'مقابل رصيد افتتاحي: ${entry.name.value}',
            side: offsetSide,
            amountDecimal: openBal.toString(),
            createdAt: entry.createdAt.value,
          ),
        );
      }
      return id;
    });
  }

  Future<void> setAccountActive(int accountId, bool isActive) async {
    await (update(accounts)..where((t) => t.id.equals(accountId))).write(
      AccountsCompanion(isActive: Value(isActive)),
    );
  }

  Future<void> voidAccountSafely(int accountId) async {
    await transaction(() async {
      await (update(accounts)..where((t) => t.id.equals(accountId))).write(
        const AccountsCompanion(isActive: Value(false)),
      );
      await (update(ledgerEntries)..where((t) => t.accountId.equals(accountId))).write(
        const LedgerEntriesCompanion(isVoided: Value(true)),
      );
    });
  }

  Stream<List<Currency>> watchCurrencies() => select(currencies).watch();

  Future<int> insertCurrency(CurrenciesCompanion entry) =>
      into(currencies).insertOnConflictUpdate(entry);

  Stream<List<Warehouse>> watchWarehouses() =>
      (select(warehouses)..where((t) => t.isActive.equals(true))).watch();

  Future<int> insertWarehouse(WarehousesCompanion entry) => into(warehouses).insert(entry);

  Stream<List<Item>> watchItems({bool includeInactive = false}) {
    final q = select(items);
    if (!includeInactive) {
      q.where((t) => t.isActive.equals(true));
    }
    return q.watch();
  }

  Future<int> insertItem(ItemsCompanion entry) async {
    return transaction(() async {
      final id = await into(items).insert(entry);
      final openQty = Decimal.tryParse(entry.openingStockDecimal.value) ?? Decimal.zero;
      final cost = Decimal.tryParse(entry.costDecimal.value) ?? Decimal.zero;
      if (openQty > Decimal.zero) {
        final key = 'OPEN_ITEM_${id}_${DateTime.now().microsecondsSinceEpoch}';
        await into(stockMovements).insertOnConflictUpdate(
          StockMovementsCompanion.insert(
            idempotencyKey: key,
            itemId: id,
            docNumber: const Value('OPEN'),
            movementType: 'OPENING',
            qtyDeltaDecimal: openQty.toString(),
            unitCostDecimal: Value(cost.toString()),
            currencyCode: Value(entry.currencyCode.value),
            createdAt: entry.createdAt.value,
          ),
        );
        final totalVal = openQty * cost;
        if (totalVal > Decimal.zero) {
          await insertBalancedJournal([
            LedgerEntriesCompanion.insert(
              idempotencyKey: '${key}_DR',
              moduleKey: 'inventory',
              entryType: 'OPENING_STOCK',
              title: 'مخزون افتتاحي: ${entry.name.value}',
              side: 'DEBIT',
              amountDecimal: totalVal.toString(),
              createdAt: entry.createdAt.value,
            ),
            LedgerEntriesCompanion.insert(
              idempotencyKey: '${key}_CR',
              moduleKey: 'equity',
              entryType: 'OPENING_STOCK',
              title: 'مقابل مخزون افتتاحي: ${entry.name.value}',
              side: 'CREDIT',
              amountDecimal: totalVal.toString(),
              createdAt: entry.createdAt.value,
            ),
          ]);
        }
      }
      return id;
    });
  }

  Future<void> setItemActive(int itemId, bool isActive) async {
    await (update(items)..where((t) => t.id.equals(itemId))).write(
      ItemsCompanion(isActive: Value(isActive)),
    );
  }

  Stream<List<LedgerEntry>> watchAllEntries() {
    return (select(ledgerEntries)
          ..where((t) => t.isVoided.equals(false))
          ..orderBy([(t) => OrderingTerm.desc(t.createdAt)]))
        .watch();
  }

  Stream<List<LedgerEntry>> watchAccountEntries(int accountId) {
    return (select(ledgerEntries)
          ..where((t) => t.accountId.equals(accountId) & t.isVoided.equals(false))
          ..orderBy([(t) => OrderingTerm.asc(t.createdAt), (t) => OrderingTerm.asc(t.id)]))
        .watch();
  }

  Future<void> insertBalancedJournal(List<LedgerEntriesCompanion> lines) async {
    var totalDr = Decimal.zero;
    var totalCr = Decimal.zero;
    for (final l in lines) {
      final amt = Decimal.tryParse(l.amountDecimal.value) ?? Decimal.zero;
      if (amt <= Decimal.zero) continue;
      if (l.side.value == 'DEBIT') {
        totalDr += amt;
      } else if (l.side.value == 'CREDIT') {
        totalCr += amt;
      } else {
        throw ArgumentError('Invalid entry side: ${l.side.value}');
      }
    }
    if (totalDr == Decimal.zero || totalDr != totalCr) {
      throw StateError('القيد غير متوازن: مدين ($totalDr) لا يساوي دائن ($totalCr)');
    }
    await transaction(() async {
      for (final line in lines) {
        await into(ledgerEntries).insertOnConflictUpdate(line);
      }
    });
  }

  Future<void> insertMultiJournalLines(List<LedgerEntriesCompanion> lines) =>
      insertBalancedJournal(lines);

  Future<void> voidLedgerEntry(int id) async {
    await (update(ledgerEntries)..where((t) => t.id.equals(id)))
        .write(const LedgerEntriesCompanion(isVoided: Value(true)));
  }

  Stream<List<InvoiceLine>> watchInvoiceLines({String? documentType}) {
    final q = select(invoiceLines)..where((t) => t.isVoided.equals(false));
    if (documentType != null) {
      q.where((t) => t.documentType.equals(documentType));
    }
    q.orderBy([(t) => OrderingTerm.desc(t.createdAt)]);
    return q.watch();
  }

  Future<Decimal> getItemCurrentStock(int itemId, {int? warehouseId}) async {
    final item = await (select(items)..where((t) => t.id.equals(itemId))).getSingleOrNull();
    if (item == null) return Decimal.zero;
    final movs = await (select(stockMovements)
          ..where((t) => t.itemId.equals(itemId) & t.isVoided.equals(false)))
        .get();
    if (movs.isEmpty) {
      return warehouseId == null
          ? (Decimal.tryParse(item.openingStockDecimal) ?? Decimal.zero)
          : Decimal.zero;
    }
    var qty = Decimal.zero;
    for (final m in movs) {
      if (warehouseId != null && m.warehouseId != warehouseId) continue;
      qty += Decimal.tryParse(m.qtyDeltaDecimal) ?? Decimal.zero;
    }
    return qty;
  }

  Future<void> saveInvoiceTransaction({
    required List<InvoiceLinesCompanion> lines,
    required List<LedgerEntriesCompanion> journalEntries,
    List<StockMovementsCompanion> movements = const [],
    bool useWeightedAverage = true,
  }) async {
    await insertBalancedJournal(journalEntries);
    await transaction(() async {
      for (final line in lines) {
        await into(invoiceLines).insert(line);
      }
      for (final mov in movements) {
        await into(stockMovements).insertOnConflictUpdate(mov);
        if (useWeightedAverage && mov.movementType.value == 'PURCHASE_IN') {
          final itemId = mov.itemId.value;
          final item = await (select(items)..where((t) => t.id.equals(itemId))).getSingleOrNull();
          if (item != null) {
            final currentQty = await getItemCurrentStock(itemId);
            final prevQty = currentQty - (Decimal.tryParse(mov.qtyDeltaDecimal.value) ?? Decimal.zero);
            final prevCost = Decimal.tryParse(item.costDecimal) ?? Decimal.zero;
            final inQty = Decimal.tryParse(mov.qtyDeltaDecimal.value) ?? Decimal.zero;
            final inCost = Decimal.tryParse(mov.unitCostDecimal.value) ?? Decimal.zero;
            final denom = (prevQty > Decimal.zero ? prevQty : Decimal.zero) + inQty;
            if (denom > Decimal.zero) {
              final num = ((prevQty > Decimal.zero ? prevQty : Decimal.zero) * prevCost) + (inQty * inCost);
              final avg = (num / denom).toDecimal(scaleOnInfinitePrecision: 4);
              await (update(items)..where((t) => t.id.equals(itemId))).write(
                ItemsCompanion(costDecimal: Value(avg.toString())),
              );
            }
          }
        }
      }
    });
  }

  Stream<List<StockMovement>> watchStockMovements({int? itemId}) {
    final q = select(stockMovements)..where((t) => t.isVoided.equals(false));
    if (itemId != null) {
      q.where((t) => t.itemId.equals(itemId));
    }
    q.orderBy([(t) => OrderingTerm.desc(t.createdAt)]);
    return q.watch();
  }

  Stream<List<FiscalClosing>> watchFiscalClosings() =>
      (select(fiscalClosings)..orderBy([(t) => OrderingTerm.desc(t.fiscalYear)])).watch();

  Future<void> closeFiscalYear(int fiscalYear, {String notes = ''}) async {
    final existing = await (select(fiscalClosings)
          ..where((t) => t.fiscalYear.equals(fiscalYear)))
        .getSingleOrNull();
    if (existing != null) {
      throw StateError('السنة المالية $fiscalYear مقفلة مسبقاً');
    }

    final entries = await (select(ledgerEntries)
          ..where((t) => t.isVoided.equals(false)))
        .get();

    var revenueCredit = Decimal.zero;
    var revenueDebit = Decimal.zero;
    var expenseDebit = Decimal.zero;
    var expenseCredit = Decimal.zero;

    for (final e in entries) {
      final dt = DateTime.tryParse(e.createdAt);
      if (dt == null || dt.year != fiscalYear) continue;
      final amt = Decimal.tryParse(e.amountDecimal) ?? Decimal.zero;
      if (e.moduleKey == 'sales') {
        if (e.side == 'CREDIT') revenueCredit += amt;
        if (e.side == 'DEBIT') revenueDebit += amt;
      } else if (e.moduleKey == 'expenses' || e.moduleKey == 'cogs') {
        if (e.side == 'DEBIT') expenseDebit += amt;
        if (e.side == 'CREDIT') expenseCredit += amt;
      }
    }

    final netRevenue = revenueCredit - revenueDebit;
    final netExpense = expenseDebit - expenseCredit;
    final netIncome = netRevenue - netExpense;
    final now = DateTime.now();
    final key = 'CLOSE_${fiscalYear}_${now.millisecondsSinceEpoch}';
    final journalLines = <LedgerEntriesCompanion>[];

    if (netRevenue > Decimal.zero) {
      journalLines.add(LedgerEntriesCompanion.insert(
        idempotencyKey: '${key}_REV_DR',
        moduleKey: 'sales',
        entryType: 'YEAR_CLOSE',
        title: 'إقفال الإيرادات - سنة $fiscalYear',
        side: 'DEBIT',
        amountDecimal: netRevenue.toString(),
        createdAt: now.toIso8601String(),
      ));
      journalLines.add(LedgerEntriesCompanion.insert(
        idempotencyKey: '${key}_REV_CR',
        moduleKey: 'equity',
        entryType: 'YEAR_CLOSE',
        subBucket: const Value('RETAINED_EARNINGS'),
        title: 'ترحيل الإيرادات للأرباح المحتجزة - سنة $fiscalYear',
        side: 'CREDIT',
        amountDecimal: netRevenue.toString(),
        createdAt: now.toIso8601String(),
      ));
    }

    if (netExpense > Decimal.zero) {
      journalLines.add(LedgerEntriesCompanion.insert(
        idempotencyKey: '${key}_EXP_CR',
        moduleKey: 'expenses',
        entryType: 'YEAR_CLOSE',
        title: 'إقفال المصروفات والتكاليف - سنة $fiscalYear',
        side: 'CREDIT',
        amountDecimal: netExpense.toString(),
        createdAt: now.toIso8601String(),
      ));
      journalLines.add(LedgerEntriesCompanion.insert(
        idempotencyKey: '${key}_EXP_DR',
        moduleKey: 'equity',
        entryType: 'YEAR_CLOSE',
        subBucket: const Value('RETAINED_EARNINGS'),
        title: 'خصم المصروفات من الأرباح المحتجزة - سنة $fiscalYear',
        side: 'DEBIT',
        amountDecimal: netExpense.toString(),
        createdAt: now.toIso8601String(),
      ));
    }

    if (journalLines.isNotEmpty) {
      await insertBalancedJournal(journalLines);
    }

    await into(fiscalClosings).insert(
      FiscalClosingsCompanion.insert(
        fiscalYear: fiscalYear,
        closingJournalKey: key,
        netIncomeDecimal: netIncome.toString(),
        closedAt: now.toIso8601String(),
        notes: Value(notes),
      ),
    );
  }

  Stream<List<BackupLog>> watchBackupLogs() =>
      (select(backupLogs)..orderBy([(t) => OrderingTerm.desc(t.id)])).watch();

  Future<int> insertBackupLog(BackupLogsCompanion entry) => into(backupLogs).insert(entry);

  Stream<AppSetting?> watchSettings() {
    return (select(appSettings)..where((t) => t.id.equals(1))).watchSingleOrNull();
  }

  Future<void> saveSettings(AppSettingsCompanion entry) async {
    await into(appSettings).insertOnConflictUpdate(entry.copyWith(id: const Value(1)));
  }
}

LazyDatabase _openConnection() {
  return LazyDatabase(() async {
    final dir = await getApplicationDocumentsDirectory();
    final file = File(p.join(dir.path, 'clothing_erp.sqlite'));
    return NativeDatabase.createInBackground(file);
  });
}
