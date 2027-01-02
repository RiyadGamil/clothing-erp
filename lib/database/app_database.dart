import 'dart:io';

import 'package:decimal/decimal.dart';
import 'package:drift/drift.dart';
import 'package:drift/native.dart';
import 'package:path/path.dart' as p;
import 'package:path_provider/path_provider.dart';

part 'app_database.g.dart';

class ChartAccounts extends Table {
  IntColumn get id => integer().autoIncrement()();
  TextColumn get code => text().unique()();
  TextColumn get parentCode => text().nullable()();
  TextColumn get nameAr => text()();
  TextColumn get categoryRoot => text()(); // 1, 2, 3, 4, 5, 9
  TextColumn get normalSide => text().withDefault(const Constant('DEBIT'))(); // DEBIT | CREDIT
  TextColumn get moduleKey => text().withDefault(const Constant('general_journal'))();
  BoolColumn get isGroup => boolean().withDefault(const Constant(false))();
  BoolColumn get isActive => boolean().withDefault(const Constant(true))();
  IntColumn get level => integer().withDefault(const Constant(1))();
}

class Accounts extends Table {
  IntColumn get id => integer().autoIncrement()();
  TextColumn get moduleKey => text()();
  TextColumn get chartCode => text().withDefault(const Constant(''))();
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
  TextColumn get inventoryChartCode => text().withDefault(const Constant('1221'))();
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
  TextColumn get inventoryChartCode => text().withDefault(const Constant('1221'))();
  TextColumn get cogsChartCode => text().withDefault(const Constant('5111'))();
  TextColumn get revenueChartCode => text().withDefault(const Constant('4111'))();
  TextColumn get costDecimal => text().withDefault(const Constant('0.00'))();
  TextColumn get sellPriceDecimal => text().withDefault(const Constant('0.00'))();
  TextColumn get openingStockDecimal => text().withDefault(const Constant('0.00'))();
  TextColumn get expiryDate => text().withDefault(const Constant(''))();
  TextColumn get createdAt => text()();
  BoolColumn get isActive => boolean().withDefault(const Constant(true))();
}

class ItemWarehouseStocks extends Table {
  IntColumn get id => integer().autoIncrement()();
  IntColumn get itemId => integer()();
  IntColumn get warehouseId => integer()();
  TextColumn get qtyDecimal => text().withDefault(const Constant('0.00'))();
  TextColumn get avgCostDecimal => text().withDefault(const Constant('0.00'))();
  TextColumn get updatedAt => text()();

  @override
  List<Set<Column>> get uniqueKeys => [
        {itemId, warehouseId},
      ];
}

class LedgerEntries extends Table {
  IntColumn get id => integer().autoIncrement()();
  TextColumn get idempotencyKey => text().unique()();
  TextColumn get moduleKey => text()();
  TextColumn get accountCode => text().withDefault(const Constant(''))();
  IntColumn get accountId => integer().nullable()();
  TextColumn get entryType => text()();
  TextColumn get subBucket => text().withDefault(const Constant('GENERAL'))();
  TextColumn get currencyCode => text().withDefault(const Constant('LOCAL'))();
  TextColumn get title => text()();
  TextColumn get side => text()(); // DEBIT | CREDIT
  TextColumn get amountDecimal => text()();
  TextColumn get feeDecimal => text().withDefault(const Constant('0.00'))();
  TextColumn get exchangeRateDecimal => text().withDefault(const Constant('1.00'))();
  TextColumn get functionalAmountDecimal => text().withDefault(const Constant('0.00'))();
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
  TextColumn get kind => text()();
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
  TextColumn get movementType => text()();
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
  BoolColumn get isSetupCompleted => boolean().withDefault(const Constant(false))();
  IntColumn get fiscalYearStartMonth => integer().withDefault(const Constant(1))();
  TextColumn get functionalCurrencyCode => text().withDefault(const Constant('YER'))();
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
  ChartAccounts,
  Accounts,
  Currencies,
  Warehouses,
  Items,
  ItemWarehouseStocks,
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
  int get schemaVersion => 5;

  @override
  MigrationStrategy get migration => MigrationStrategy(
        onCreate: (m) async {
          await m.createAll();
          await seedDefaultChartOfAccounts();
          await _ensureDefaultCurrencies();
          await _ensureDefaultWarehouse();
        },
        onUpgrade: (m, from, to) async {
          if (from < 2) await m.createTable(appSettings);
          if (from < 3) {
            await m.createTable(stockMovements);
            await m.createTable(fiscalClosings);
          }
          if (from < 4) {
            await m.createTable(chartAccounts);
            await m.createTable(itemWarehouseStocks);
            await m.addColumn(accounts, accounts.chartCode);
            await m.addColumn(items, items.inventoryChartCode);
            await m.addColumn(items, items.cogsChartCode);
            await m.addColumn(items, items.revenueChartCode);
            await m.addColumn(ledgerEntries, ledgerEntries.accountCode);
            await seedDefaultChartOfAccounts();
            await _ensureDefaultWarehouse();
          }
          if (from < 5) {
            await m.addColumn(warehouses, warehouses.inventoryChartCode);
            await m.addColumn(ledgerEntries, ledgerEntries.exchangeRateDecimal);
            await m.addColumn(ledgerEntries, ledgerEntries.functionalAmountDecimal);
            await m.addColumn(appSettings, appSettings.isSetupCompleted);
            await m.addColumn(appSettings, appSettings.fiscalYearStartMonth);
            await m.addColumn(appSettings, appSettings.functionalCurrencyCode);
            await _ensureDefaultCurrencies();
          }
        },
      );

  Future<void> _ensureDefaultCurrencies() async {
    const defaults = <(String, String, String, String, bool)>[
      ('YER', 'ريال يمني', 'ر.ي', '1.0000', true),
      ('SAR', 'ريال سعودي', 'ر.س', '1.0000', false),
      ('USD', 'دولار أمريكي', '\$', '1.0000', false),
    ];
    await batch((b) {
      for (final d in defaults) {
        b.insert(
          currencies,
          CurrenciesCompanion.insert(
            code: d.$1,
            name: d.$2,
            symbol: d.$3,
            rateDecimal: Value(d.$4),
            isDefault: Value(d.$5),
          ),
          mode: InsertMode.insertOrIgnore,
        );
      }
    });
  }

  Future<void> _ensureDefaultWarehouse() async {
    final existing = await select(warehouses).get();
    if (existing.isEmpty) {
      await into(warehouses).insert(
        WarehousesCompanion.insert(
          name: 'المستودع الرئيسي',
          inventoryChartCode: const Value('1221'),
          createdAt: DateTime.now().toIso8601String(),
        ),
      );
    }
  }

  Future<void> setDefaultFunctionalCurrency(String code) async {
    final normalized = code.trim().toUpperCase();
    await transaction(() async {
      await (update(currencies)).write(const CurrenciesCompanion(isDefault: Value(false)));
      await (update(currencies)..where((t) => t.code.equals(normalized))).write(
        const CurrenciesCompanion(isDefault: Value(true), rateDecimal: Value('1.0000')),
      );
    });
  }

  Future<void> assertPeriodOpen(String isoDate) async {
    final dt = DateTime.tryParse(isoDate);
    if (dt == null) return;
    final closed = await (select(fiscalClosings)
          ..where((t) => t.fiscalYear.equals(dt.year)))
        .getSingleOrNull();
    if (closed != null) {
      throw StateError('السنة المالية ${dt.year} مقفلة؛ لا يمكن ترحيل أو تعديل قيود فيها');
    }
  }

  Future<void> completeInitialSetup({
    required String storeNameAr,
    required String storeNameEn,
    required String addressAr,
    required String phone,
    required String taxNumber,
    required int fiscalYearStartMonth,
    required String functionalCurrencyCode,
    required List<CurrenciesCompanion> currencyRates,
    required String warehouseName,
    required String warehouseChartCode,
    required Decimal warehouseOpeningStockValue,
    required String cashAccountName,
    required String cashChartCode,
    required Decimal cashOpeningBalance,
    required String bankAccountName,
    required String bankChartCode,
    required Decimal bankOpeningBalance,
    required Decimal capitalOpeningBalance,
  }) async {
    final nowIso = DateTime.now().toIso8601String();
    final funcCode = functionalCurrencyCode.trim().toUpperCase();

    await transaction(() async {
      for (final c in currencyRates) {
        await into(currencies).insertOnConflictUpdate(c);
      }
      await setDefaultFunctionalCurrency(funcCode);

      final whList = await select(warehouses).get();
      if (whList.isEmpty) {
        await into(warehouses).insert(
          WarehousesCompanion.insert(
            name: warehouseName.trim().isEmpty ? 'المستودع الرئيسي' : warehouseName.trim(),
            inventoryChartCode: Value(warehouseChartCode.trim().isEmpty ? '1221' : warehouseChartCode.trim()),
            createdAt: nowIso,
          ),
        );
      } else {
        await (update(warehouses)..where((t) => t.id.equals(whList.first.id))).write(
          WarehousesCompanion(
            name: Value(warehouseName.trim().isEmpty ? whList.first.name : warehouseName.trim()),
            inventoryChartCode: Value(warehouseChartCode.trim().isEmpty ? '1221' : warehouseChartCode.trim()),
          ),
        );
      }

      final existingCash = await (select(accounts)
            ..where((t) => t.moduleKey.equals('cash_banks') & t.chartCode.equals(cashChartCode)))
          .getSingleOrNull();
      int? cashAccId = existingCash?.id;
      if (existingCash == null && cashAccountName.trim().isNotEmpty) {
        cashAccId = await into(accounts).insert(
          AccountsCompanion.insert(
            moduleKey: 'cash_banks',
            chartCode: Value(cashChartCode),
            name: cashAccountName.trim(),
            openingBalanceDecimal: Value(cashOpeningBalance.toString()),
            openingSide: const Value('DEBIT'),
            createdAt: nowIso,
          ),
        );
      }

      final existingBank = await (select(accounts)
            ..where((t) => t.moduleKey.equals('cash_banks') & t.chartCode.equals(bankChartCode)))
          .getSingleOrNull();
      int? bankAccId = existingBank?.id;
      if (existingBank == null && bankAccountName.trim().isNotEmpty) {
        bankAccId = await into(accounts).insert(
          AccountsCompanion.insert(
            moduleKey: 'cash_banks',
            chartCode: Value(bankChartCode),
            name: bankAccountName.trim(),
            openingBalanceDecimal: Value(bankOpeningBalance.toString()),
            openingSide: const Value('DEBIT'),
            createdAt: nowIso,
          ),
        );
      }

      final totalAssetsOpen = cashOpeningBalance + bankOpeningBalance + warehouseOpeningStockValue;
      final totalEquityOpen = capitalOpeningBalance > Decimal.zero ? capitalOpeningBalance : totalAssetsOpen;
      if (totalAssetsOpen > Decimal.zero && totalAssetsOpen == totalEquityOpen) {
        final key = 'INIT_OPEN_${DateTime.now().microsecondsSinceEpoch}';
        final lines = <LedgerEntriesCompanion>[];
        if (cashOpeningBalance > Decimal.zero) {
          lines.add(LedgerEntriesCompanion.insert(
            idempotencyKey: '${key}_CASH',
            moduleKey: 'cash_banks',
            accountCode: Value(cashChartCode),
            accountId: Value(cashAccId),
            entryType: 'OPENING_BALANCE',
            currencyCode: Value(funcCode),
            exchangeRateDecimal: const Value('1.0000'),
            functionalAmountDecimal: Value(cashOpeningBalance.toString()),
            title: 'رصيد افتتاحي: $cashAccountName',
            side: 'DEBIT',
            amountDecimal: cashOpeningBalance.toString(),
            createdAt: nowIso,
          ));
        }
        if (bankOpeningBalance > Decimal.zero) {
          lines.add(LedgerEntriesCompanion.insert(
            idempotencyKey: '${key}_BANK',
            moduleKey: 'cash_banks',
            accountCode: Value(bankChartCode),
            accountId: Value(bankAccId),
            entryType: 'OPENING_BALANCE',
            currencyCode: Value(funcCode),
            exchangeRateDecimal: const Value('1.0000'),
            functionalAmountDecimal: Value(bankOpeningBalance.toString()),
            title: 'رصيد افتتاحي: $bankAccountName',
            side: 'DEBIT',
            amountDecimal: bankOpeningBalance.toString(),
            createdAt: nowIso,
          ));
        }
        if (warehouseOpeningStockValue > Decimal.zero) {
          lines.add(LedgerEntriesCompanion.insert(
            idempotencyKey: '${key}_INV',
            moduleKey: 'inventory',
            accountCode: Value(warehouseChartCode),
            entryType: 'OPENING_STOCK',
            currencyCode: Value(funcCode),
            exchangeRateDecimal: const Value('1.0000'),
            functionalAmountDecimal: Value(warehouseOpeningStockValue.toString()),
            title: 'رصيد افتتاحي مخزون: $warehouseName',
            side: 'DEBIT',
            amountDecimal: warehouseOpeningStockValue.toString(),
            createdAt: nowIso,
          ));
        }
        lines.add(LedgerEntriesCompanion.insert(
          idempotencyKey: '${key}_CAP',
          moduleKey: 'equity',
          accountCode: const Value('311'),
          entryType: 'OPENING_BALANCE',
          currencyCode: Value(funcCode),
          exchangeRateDecimal: const Value('1.0000'),
          functionalAmountDecimal: Value(totalEquityOpen.toString()),
          title: 'رأس المال الافتتاحي',
          side: 'CREDIT',
          amountDecimal: totalEquityOpen.toString(),
          createdAt: nowIso,
        ));
        await insertBalancedJournal(lines);
      }

      final currentSettings = await (select(appSettings)..where((t) => t.id.equals(1))).getSingleOrNull();
      await saveSettings(
        (currentSettings?.toCompanion(true) ?? const AppSettingsCompanion(id: Value(1))).copyWith(
          id: const Value(1),
          isSetupCompleted: const Value(true),
          fiscalYearStartMonth: Value(fiscalYearStartMonth),
          functionalCurrencyCode: Value(funcCode),
          defaultCurrency: Value(funcCode),
          storeNameAr: Value(storeNameAr.trim()),
          storeNameEn: Value(storeNameEn.trim()),
          addressAr: Value(addressAr.trim()),
          phone: Value(phone.trim()),
          taxNumber: Value(taxNumber.trim()),
        ),
      );
    });
  }

  Future<void> seedDefaultChartOfAccounts() async {
    const rows = <(String, String?, String, String, String, String, bool, bool, int)>[
      ('1', null, 'الأصول (Assets)', '1', 'DEBIT', 'assets', true, true, 1),
      ('11', '1', 'الأصول غير المتداولة', '1', 'DEBIT', 'assets', true, true, 2),
      ('111', '11', 'الممتلكات والآلات والمعدات (IAS 16)', '1', 'DEBIT', 'assets', true, true, 3),
      ('1111', '111', 'مجموعة الديكورات والتجهيزات الداخلية للمحل', '1', 'DEBIT', 'assets', true, true, 4),
      ('11111', '1111', 'ديكورات وتجهيزات المحل العامة', '1', 'DEBIT', 'assets', false, true, 5),
      ('1112', '111', 'مجموعة الأثاث والمكاتب', '1', 'DEBIT', 'assets', true, true, 4),
      ('11121', '1112', 'أثاث ومكاتب الإدارة', '1', 'DEBIT', 'assets', false, true, 5),
      ('1113', '111', 'مجموعة أجهزة الحاسب الآلي وأنظمة نقاط البيع (POS)', '1', 'DEBIT', 'assets', true, true, 4),
      ('11131', '1113', 'أنظمة وأجهزة نقاط البيع (POS)', '1', 'DEBIT', 'assets', false, true, 5),
      ('1114', '111', 'مجموعة الكاميرات وأجهزة الحماية والأمان', '1', 'DEBIT', 'assets', true, true, 4),
      ('11141', '1114', 'نظام كاميرات المراقبة والإنذار', '1', 'DEBIT', 'assets', false, true, 5),
      ('1115', '111', 'مجموعة وسائل النقل والمواصلات (السيارات)', '1', 'DEBIT', 'assets', true, true, 4),
      ('11151', '1115', 'سيارة توصيل بضائع (1) - قديمة', '1', 'DEBIT', 'assets', false, true, 5),
      ('11152', '1115', 'سيارة توصيل بضائع (2) - حديثة', '1', 'DEBIT', 'assets', false, true, 5),
      ('112', '11', 'مجمع الإهلاك (-)', '1', 'CREDIT', 'assets', true, true, 3),
      ('1121', '112', 'مجمع إهلاك الديكورات والتجهيزات (-)', '1', 'CREDIT', 'assets', false, true, 4),
      ('1122', '112', 'مجمع إهلاك الأثاث (-)', '1', 'CREDIT', 'assets', false, true, 4),
      ('1123', '112', 'مجمع إهلاك الأجهزة وأنظمة البيع (-)', '1', 'CREDIT', 'assets', false, true, 4),
      ('1124', '112', 'مجمع إهلاك الكاميرات والأمان (-)', '1', 'CREDIT', 'assets', false, true, 4),
      ('1125', '112', 'مجمع إهلاك وسائل النقل والمواصلات (-)', '1', 'CREDIT', 'assets', true, true, 4),
      ('11251', '1125', 'مجمع إهلاك سيارة توصيل (1) (-)', '1', 'CREDIT', 'assets', false, true, 5),
      ('1
