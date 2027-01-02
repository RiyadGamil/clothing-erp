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
      // 1. العملات وأسعار الصرف
      for (final c in currencyRates) {
        await into(currencies).insertOnConflictUpdate(c);
      }
      await setDefaultFunctionalCurrency(funcCode);

      // 2. المخزن الرئيسي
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

      // 3. حسابات الصندوق والبنك التشغيلية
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

      // 4. قيد افتتاحي متوازن (إذا وُجدت أرصدة افتتاحية)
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

      // 5. حفظ الإعدادات وتأكيد إتمام التهيئة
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
    const rows = <(String, String?, String, String, String, bool, bool, int)>[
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
      ('11252', '1125', 'مجمع إهلاك سيارة توصيل (2) (-)', '1', 'CREDIT', 'assets', false, true, 5),
      ('113', '11', 'أصول حق الاستخدام (IFRS 16)', '1', 'DEBIT', 'assets', true, true, 3),
      ('1131', '113', 'أصل حق الاستخدام لعقود الإيجار طويل الأجل', '1', 'DEBIT', 'assets', false, true, 4),
      ('114', '11', 'مجمع إهلاك / استهلاك أصل حق الاستخدام (-)', '1', 'CREDIT', 'assets', true, true, 3),
      ('1141', '114', 'مجمع استهلاك أصل حق الاستخدام لعقود الإيجار (-)', '1', 'CREDIT', 'assets', false, true, 4),
      ('115', '11', 'الأصول غير الملموسة (IAS 38)', '1', 'DEBIT', 'assets', true, true, 3),
      ('1151', '115', 'الشهرة الناتجة عن تجميع الأعمال', '1', 'DEBIT', 'assets', false, true, 4),
      ('1152', '115', 'برامج الكمبيوتر والأنظمة الحاسوبية', '1', 'DEBIT', 'assets', true, true, 4),
      ('11521', '1152', 'برامج وأنظمة المحاسبة وERP', '1', 'DEBIT', 'assets', false, true, 5),
      ('11522', '1152', 'برامج وأنظمة تشغيل المحل', '1', 'DEBIT', 'assets', false, true, 5),
      ('1153', '115', 'العلامات التجارية والحقوق المشتراة', '1', 'DEBIT', 'assets', true, true, 4),
      ('11531', '1153', 'العلامات التجارية المشتراة', '1', 'DEBIT', 'assets', false, true, 5),
      ('11532', '1153', 'حقوق الملكية الفكرية والتراخيص المؤهلة', '1', 'DEBIT', 'assets', false, true, 5),
      ('116', '11', 'مجمع إهلاك / استهلاك الأصول غير الملموسة (-)', '1', 'CREDIT', 'assets', true, true, 3),
      ('1161', '116', 'مجمع استهلاك برامج الكمبيوتر والأنظمة (-)', '1', 'CREDIT', 'assets', false, true, 4),
      ('1162', '116', 'مجمع استهلاك العلامات التجارية والحقوق (-)', '1', 'CREDIT', 'assets', false, true, 4),
      ('117', '11', 'الاستثمارات والودائع طويلة الأجل', '1', 'DEBIT', 'assets', true, true, 3),
      ('1171', '117', 'الودائع البنكية لأجل', '1', 'DEBIT', 'assets', false, true, 4),
      ('1172', '117', 'الاستثمارات في أوراق مالية وأسهم', '1', 'DEBIT', 'assets', false, true, 4),
      ('12', '1', 'الأصول المتداولة', '1', 'DEBIT', 'assets', true, true, 2),
      ('121', '12', 'النقدية وما في حكمها', '1', 'DEBIT', 'cash_banks', true, true, 3),
      ('1211', '121', 'الخزينة / الصندوق الرئيسي', '1', 'DEBIT', 'cash_banks', false, true, 4),
      ('1212', '121', 'الخزينة الفرعية (نقطة البيع POS)', '1', 'DEBIT', 'cash_banks', false, true, 4),
      ('1213', '121', 'الحسابات الجارية البنكية', '1', 'DEBIT', 'cash_banks', true, true, 4),
      ('12131', '1213', 'حساب البنك العربي', '1', 'DEBIT', 'cash_banks', false, true, 5),
      ('12132', '1213', 'حساب بنك CAC', '1', 'DEBIT', 'cash_banks', false, true, 5),
      ('1214', '121', 'المحافظ الإلكترونية', '1', 'DEBIT', 'cash_banks', true, true, 4),
      ('12141', '1214', 'حساب محفظة جيب', '1', 'DEBIT', 'cash_banks', false, true, 5),
      ('12142', '1214', 'حساب محفظة جوالي', '1', 'DEBIT', 'cash_banks', false, true, 5),
      ('1215', '121', 'شيكات تحت التحصيل', '1', 'DEBIT', 'cash_banks', false, true, 4),
      ('122', '12', 'المخزون (IAS 2 - الجرد المستمر)', '1', 'DEBIT', 'inventory', true, true, 3),
      ('1221', '122', 'مخزون الملابس الجاهزة (المستودع الرئيسي / المعرض)', '1', 'DEBIT', 'inventory', false, true, 4),
      ('1222', '122', 'مواد التعبئة والتغليف', '1', 'DEBIT', 'inventory', false, true, 4),
      ('1223', '122', 'مخزون البضاعة بالطريق', '1', 'DEBIT', 'inventory', false, true, 4),
      ('1224', '122', 'مخزون البضاعة لدى الغير', '1', 'DEBIT', 'inventory', false, true, 4),
      ('1225', '122', 'مخصص تخفيض قيمة المخزون (-)', '1', 'CREDIT', 'inventory', false, true, 4),
      ('123', '12', 'الذمم المدينة التجارية والعملاء', '1', 'DEBIT', 'customers', true, true, 3),
      ('1231', '123', 'مجموعة العملاء المحليين', '1', 'DEBIT', 'customers', true, true, 4),
      ('12311', '1231', 'عملاء البيع النقدي والآجل', '1', 'DEBIT', 'customers', true, true, 5),
      ('123111', '12311', 'حساب العميل التجريبي 1', '1', 'DEBIT', 'customers', false, true, 6),
      ('123112', '12311', 'حساب العميل التجريبي 2', '1', 'DEBIT', 'customers', false, true, 6),
      ('1232', '123', 'مجموعة العملاء الخارجيين / الشركات', '1', 'DEBIT', 'customers', true, true, 4),
      ('12321', '1232', 'الشركات والجهات المتعاقد معها', '1', 'DEBIT', 'customers', false, true, 5),
      ('1233', '123', 'مخصص خسائر الائتمان المتوقعة ECL (-)', '1', 'CREDIT', 'customers', false, true, 4),
      ('1234', '123', 'أوراق القبض', '1', 'DEBIT', 'customers', true, true, 4),
      ('12341', '1234', 'أوراق القبض التجارية (كمبيالات / سندات لأمر)', '1', 'DEBIT', 'customers', false, true, 5),
      ('124', '12', 'الدفعات المقدمة للموردين', '1', 'DEBIT', 'suppliers', true, true, 3),
      ('1241', '124', 'دفعات مقدمة لموردي الملابس المحليين', '1', 'DEBIT', 'suppliers', false, true, 4),
      ('1242', '124', 'دفعات مقدمة للموردين الدوليين', '1', 'DEBIT', 'suppliers', false, true, 4),
      ('1243', '124', 'دفعات مقدمة لموردين آخرين', '1', 'DEBIT', 'suppliers', false, true, 4),
      ('125', '12', 'سلف وعهد الموظفين', '1', 'DEBIT', 'employees', true, true, 3),
      ('1251', '125', 'حساب سلف الموظفين', '1', 'DEBIT', 'employees', true, true, 4),
      ('12511', '1251', 'سلف الموظفين المالية العامة', '1', 'DEBIT', 'employees', true, true, 5),
      ('125111', '12511', 'حساب سلف الموظف التجريبي 1', '1', 'DEBIT', 'employees', false, true, 6),
      ('125112', '12511', 'حساب سلف الموظف التجريبي 2', '1', 'DEBIT', 'employees', false, true, 6),
      ('1252', '125', 'حساب عهد الموظفين', '1', 'DEBIT', 'employees', true, true, 4),
      ('12521', '1252', 'عهد الموظفين النقدية أو العينية', '1', 'DEBIT', 'employees', true, true, 5),
      ('125211', '12521', 'حساب عهدة الموظف التجريبي 1', '1', 'DEBIT', 'employees', false, true, 6),
      ('125212', '12521', 'حساب عهدة الموظف التجريبي 2', '1', 'DEBIT', 'employees', false, true, 6),
      ('126', '12', 'الأصول المدفوعة مقدماً', '1', 'DEBIT', 'assets', true, true, 3),
      ('1261', '126', 'مصروف إيجار مدفوع مقدماً', '1', 'DEBIT', 'assets', false, true, 4),
      ('1262', '126', 'مصروف تأمين مدفوع مقدماً', '1', 'DEBIT', 'assets', false, true, 4),
      ('127', '12', 'الإيرادات المستحقة', '1', 'DEBIT', 'assets', true, true, 3),
      ('1271', '127', 'إيرادات مستحقة غير مقبوضة', '1', 'DEBIT', 'assets', false, true, 4),
      ('128', '12', 'أصول متداولة أخرى', '1', 'DEBIT', 'assets', true, true, 3),
      ('1281', '128', 'أصل الحق في استرداد البضائع (IFRS 15)', '1', 'DEBIT', 'assets', false, true, 4),
      ('1282', '128', 'حقوق تعاقدية مشروطة (أصول العقود)', '1', 'DEBIT', 'assets', false, true, 4),
      ('129', '12', 'ذمم مدينة من شركات الدفع الإلكتروني', '1', 'DEBIT', 'cash_banks', true, true, 3),
      ('1291', '129', 'مستحقات شبكات البطاقات البنكية', '1', 'DEBIT', 'cash_banks', false, true, 4),
      ('1292', '129', 'مستحقات مزودي خدمات الدفع الإلكتروني', '1', 'DEBIT', 'cash_banks', false, true, 4),
      ('2', null, 'الالتزامات والمخصصات', '2', 'CREDIT', 'liabilities', true, true, 1),
      ('21', '2', 'الالتزامات غير المتداولة والمخصصات', '2', 'CREDIT', 'liabilities', true, true, 2),
      ('211', '21', 'القروض طويلة الأجل', '2', 'CREDIT', 'liabilities', true, true, 3),
      ('2111', '211', 'القروض طويلة الأجل', '2', 'CREDIT', 'liabilities', false, true, 4),
      ('212', '21', 'التزامات عقود الإيجار طويلة الأجل (IFRS 16)', '2', 'CREDIT', 'liabilities', true, true, 3),
      ('2121', '212', 'التزامات عقود الإيجار طويلة الأجل', '2', 'CREDIT', 'liabilities', false, true, 4),
      ('213', '21', 'مخصصات ومنافع الموظفين غير المتداولة', '2', 'CREDIT', 'liabilities', true, true, 3),
      ('2131', '213', 'مخصص مكافأة نهاية الخدمة', '2', 'CREDIT', 'liabilities', false, true, 4),
      ('2132', '213', 'مخصصات طويلة الأجل أخرى', '2', 'CREDIT', 'liabilities', false, true, 4),
      ('22', '2', 'الالتزامات المتداولة', '2', 'CREDIT', 'liabilities', true, true, 2),
      ('221', '22', 'الذمم الدائنة التجارية والموردين', '2', 'CREDIT', 'suppliers', true, true, 3),
      ('2211', '221', 'مجموعة موردو الملابس الجاهزة (المحليون)', '2', 'CREDIT', 'suppliers', true, true, 4),
      ('22111', '2211', 'موردو السوق المحلي', '2', 'CREDIT', 'suppliers', true, true, 5),
      ('221111', '22111', 'حساب المورد التجريبي 1', '2', 'CREDIT', 'suppliers', false, true, 6),
      ('221112', '22111', 'حساب المورد التجريبي 2', '2', 'CREDIT', 'suppliers', false, true, 6),
      ('2212', '221', 'مجموعة موردو الملابس الجاهزة (الدوليون)', '2', 'CREDIT', 'suppliers', true, true, 4),
      ('22121', '2212', 'الموردون الخارجيون', '2', 'CREDIT', 'suppliers', false, true, 5),
      ('2213', '221', 'مجموعة الدائنون المتنوعون', '2', 'CREDIT', 'suppliers', true, true, 4),
      ('22131', '2213', 'دائنون خدمات ومصروفات مختلفة', '2', 'CREDIT', 'suppliers', false, true, 5),
      ('2214', '221', 'أوراق الدفع', '2', 'CREDIT', 'suppliers', true, true, 4),
      ('22141', '2214', 'أوراق الدفع للموردين', '2', 'CREDIT', 'suppliers', false, true, 5),
      ('2215', '221', 'بضاعة مستلمة غير مفوترة (حساب وسيط)', '2', 'CREDIT', 'suppliers', false, true, 4),
      ('222', '22', 'التزامات عقود الإيجار (الجزء المتداول)', '2', 'CREDIT', 'liabilities', true, true, 3),
      ('2221', '222', 'التزامات عقود الإيجار قصيرة الأجل', '2', 'CREDIT', 'liabilities', false, true, 4),
      ('223', '22', 'رواتب وأجور الموظفين المستحقة', '2', 'CREDIT', 'employees', true, true, 3),
      ('2231', '223', 'حساب رواتب وأجور الموظفين المستحقة', '2', 'CREDIT', 'employees', true, true, 4),
      ('22311', '2231', 'حساب راتب مستحق للموظف التجريبي 1', '2', 'CREDIT', 'employees', false, true, 5),
      ('22312', '2231', 'حساب راتب مستحق للموظف التجريبي 2', '2', 'CREDIT', 'employees', false, true, 5),
      ('224', '22', 'المصروفات المستحقة الأخرى', '2', 'CREDIT', 'expenses', true, true, 3),
      ('2241', '224', 'مصروف إيجار مستحق', '2', 'CREDIT', 'expenses', false, true, 4),
      ('2242', '224', 'مصروف كهرباء ومياه مستحق', '2', 'CREDIT', 'expenses', false, true, 4),
      ('2243', '224', 'مصروف اتصالات وإنترنت مستحق', '2', 'CREDIT', 'expenses', false, true, 4),
      ('225', '22', 'التزامات العقود والإيرادات المقبوضة مقدماً', '2', 'CREDIT', 'liabilities', true, true, 3),
      ('2251', '225', 'دفعات مقدمة من العملاء وعربون المبيعات', '2', 'CREDIT', 'liabilities', false, true, 4),
      ('2252', '225', 'التزامات بطاقات الهدايا', '2', 'CREDIT', 'liabilities', false, true, 4),
      ('226', '22', 'الالتزامات الضريبية والحكومية والتأمينات', '2', 'CREDIT', 'liabilities', true, true, 3),
      ('2261', '226', 'ضريبة القيمة المضافة المستحقة', '2', 'CREDIT', 'liabilities', false, true, 4),
      ('2262', '226', 'ضريبة المرتبات والأجور المستحقة', '2', 'CREDIT', 'liabilities', false, true, 4),
      ('2263', '226', 'حصة الموظفين المستقطعة للتأمينات', '2', 'CREDIT', 'liabilities', false, true, 4),
      ('2264', '226', 'حصة المنشأة في التأمينات المستحقة', '2', 'CREDIT', 'liabilities', false, true, 4),
      ('2265', '226', 'الزكاة الشرعية المستحقة', '2', 'CREDIT', 'liabilities', false, true, 4),
      ('2266', '226', 'ضريبة الدخل المستحقة', '2', 'CREDIT', 'liabilities', false, true, 4),
      ('2267', '226', 'رسوم وتراخيص حكومية مستحقة', '2', 'CREDIT', 'liabilities', false, true, 4),
      ('227', '22', 'مخصصات والتزامات متداولة أخرى', '2', 'CREDIT', 'liabilities', true, true, 3),
      ('2271', '227', 'مخصص الالتزامات الضريبية المحتملة', '2', 'CREDIT', 'liabilities', false, true, 4),
      ('3', null, 'حقوق الملكية', '3', 'CREDIT', 'equity', true, true, 1),
      ('31', '3', 'رأس المال', '3', 'CREDIT', 'equity', true, true, 2),
      ('311', '31', 'رأس مال المالك الأساسي أو الشركاء', '3', 'CREDIT', 'equity', false, true, 3),
      ('32', '3', 'المسحوبات الشخصية (-)', '3', 'DEBIT', 'equity', true, true, 2),
      ('321', '32', 'مسحوبات نقدية للمالك', '3', 'DEBIT', 'equity', false, true, 3),
      ('322', '32', 'مسحوبات بضاعة للاستخدام الشخصي', '3', 'DEBIT', 'equity', false, true, 3),
      ('33', '3', 'الأرباح المحتجزة / نتائج الأعمال', '3', 'CREDIT', 'equity', true, true, 2),
      ('331', '33', 'أرباح / خسائر الأعوام السابقة', '3', 'CREDIT', 'equity', false, true, 3),
      ('332', '33', 'أرباح / خسائر العام الحالي', '3', 'CREDIT', 'equity', false, true, 3),
      ('4', null, 'الإيرادات (IFRS 15)', '4', 'CREDIT', 'sales', true, true, 1),
      ('41', '4', 'إيرادات العقود مع العملاء', '4', 'CREDIT', 'sales', true, true, 2),
      ('4111', '41', 'مبيعات الملابس الجاهزة (قطاعي وجملة)', '4', 'CREDIT', 'sales', false, true, 3),
      ('42', '4', 'الخصومات المسموحة وتخفيضات الإيراد (-)', '4', 'DEBIT', 'sales', true, true, 2),
      ('4211', '42', 'خصم مسموح به (-)', '4', 'DEBIT', 'sales', false, true, 3),
      ('4212', '42', 'مردودات ومسموحات المبيعات (-)', '4', 'DEBIT', 'sales', true, true, 3),
      ('42121', '4212', 'مردودات البضاعة المباعة (-)', '4', 'DEBIT', 'sales', false, true, 4),
      ('42122', '4212', 'تخفيضات مالية على المبيعات (-)', '4', 'DEBIT', 'sales', false, true, 4),
      ('43', '4', 'الإيرادات الأخرى وفروق العملة', '4', 'CREDIT', 'sales', true, true, 2),
      ('4311', '43', 'خصم مكتسب (خصم المشتريات)', '4', 'CREDIT', 'sales', false, true, 3),
      ('4312', '43', 'إيرادات الودائع البنكية وعوائد الاستثمار', '4', 'CREDIT', 'sales', false, true, 3),
      ('4313', '43', 'أرباح فوارق العملة', '4', 'CREDIT', 'sales', false, true, 3),
      ('44', '4', 'إيرادات متنوعة أخرى', '4', 'CREDIT', 'sales', true, true, 2),
      ('4411', '44', 'إيراد زيادة الصندوق وفروقات الجرد', '4', 'CREDIT', 'sales', false, true, 3),
      ('4412', '44', 'إيراد فروق التقريب النقدي (غير مستخدم)', '4', 'CREDIT', 'sales', false, false, 3),
      ('5', null, 'المصروفات وتكلفة البضاعة', '5', 'DEBIT', 'expenses', true, true, 1),
      ('51', '5', 'تكلفة البضاعة المباعة (COGS)', '5', 'DEBIT', 'cogs', true, true, 2),
      ('5111', '51', 'تكلفة بضاعة الملابس الجاهزة المباعة', '5', 'DEBIT', 'cogs', false, true, 3),
      ('5112', '51', 'مصاريف الشحن والنقل الجمركي للواردات', '5', 'DEBIT', 'cogs', false, true, 3),
      ('52', '5', 'المصروفات التشغيلية والإدارية', '5', 'DEBIT', 'expenses', true, true, 2),
      ('5201', '52', 'رواتب وأجور الموظفين', '5', 'DEBIT', 'expenses', false, true, 3),
      ('5202', '52', 'حصة المنشأة في التأمينات الاجتماعية', '5', 'DEBIT', 'expenses', false, true, 3),
      ('5203', '52', 'منافع الموظفين ومكافأة نهاية الخدمة', '5', 'DEBIT', 'expenses', false, true, 3),
      ('5204', '52', 'عمولات المبيعات للبائعين', '5', 'DEBIT', 'expenses', false, true, 3),
      ('5205', '52', 'مصروف الإيجار التشغيلي', '5', 'DEBIT', 'expenses', false, true, 3),
      ('5206', '52', 'استهلاك أصل حق الاستخدام (IFRS 16)', '5', 'DEBIT', 'expenses', false, true, 3),
      ('5207', '52', 'مصروف الكهرباء والمياه', '5', 'DEBIT', 'expenses', false, true, 3),
      ('5208', '52', 'مصروف الاتصالات والإنترنت والكاميرات', '5', 'DEBIT', 'expenses', false, true, 3),
      ('5209', '52', 'مواد التعبئة والتغليف المستهلكة', '5', 'DEBIT', 'expenses', false, true, 3),
      ('5210', '52', 'القرطاسية ومستلزمات المكاتب', '5', 'DEBIT', 'expenses', false, true, 3),
      ('5211', '52', 'الضيافة والنظافة', '5', 'DEBIT', 'expenses', false, true, 3),
      ('5212', '52', 'الرسوم الحكومية وتجديد الرخص', '5', 'DEBIT', 'expenses', false, true, 3),
      ('5213', '52', 'الصيانة والتشغيل', '5', 'DEBIT', 'expenses', false, true, 3),
      ('5214', '52', 'مصروف إهلاك الأصول الثابتة', '5', 'DEBIT', 'expenses', true, true, 3),
      ('52141', '5214', 'إهلاك الديكورات والتجهيزات', '5', 'DEBIT', 'expenses', false, true, 4),
      ('52142', '5214', 'إهلاك الأثاث', '5', 'DEBIT', 'expenses', false, true, 4),
      ('52143', '5214', 'إهلاك الأجهزة ونقاط البيع', '5', 'DEBIT', 'expenses', false, true, 4),
      ('52144', '5214', 'إهلاك الكاميرات والأمان', '5', 'DEBIT', 'expenses', false, true, 4),
      ('52145', '5214', 'إهلاك سيارة توصيل (1)', '5', 'DEBIT', 'expenses', false, true, 4),
      ('52146', '5214', 'إهلاك سيارة توصيل (2)', '5', 'DEBIT', 'expenses', false, true, 4),
      ('5215', '52', 'استهلاك برامج الكمبيوتر والأنظمة (IAS 38)', '5', 'DEBIT', 'expenses', false, true, 3),
      ('5216', '52', 'خسائر الائتمان المتوقعة (IFRS 9)', '5', 'DEBIT', 'expenses', false, true, 3),
      ('5217', '52', 'عجز الصندوق وفروقات الجرد', '5', 'DEBIT', 'expenses', false, true, 3),
      ('5218', '52', 'خسائر تلف المخزون', '5', 'DEBIT', 'expenses', true, true, 3),
      ('52181', '5218', 'خسائر تلف الملابس والبضائع', '5', 'DEBIT', 'expenses', false, true, 4),
      ('52182', '5218', 'خسائر فقدان المخزون والعجز غير الطبيعي', '5', 'DEBIT', 'expenses', false, true, 4),
      ('5219', '52', 'خسائر انخفاض قيمة المخزون', '5', 'DEBIT', 'expenses', true, true, 3),
      ('52191', '5219', 'انخفاض قيمة المخزون إلى صافي القيمة القابلة للتحقق', '5', 'DEBIT', 'expenses', false, true, 4),
      ('5221', '52', 'خسائر تلف وانخفاض قيمة المخزون', '5', 'DEBIT', 'expenses', false, true, 3),
      ('53', '5', 'المصروفات التسويقية والبيعية', '5', 'DEBIT', 'expenses', true, true, 2),
      ('5311', '53', 'الإعلانات والحملات التسويقية', '5', 'DEBIT', 'expenses', false, true, 3),
      ('5312', '53', 'التوصيل والدليفري للعملاء', '5', 'DEBIT', 'expenses', false, true, 3),
      ('54', '5', 'المصروفات المالية والتمويلية', '5', 'DEBIT', 'expenses', true, true, 2),
      ('5411', '54', 'عمولات شبكات الدفع الإلكتروني (POS)', '5', 'DEBIT', 'expenses', false, true, 3),
      ('5412', '54', 'المصروفات والعمولات البنكية', '5', 'DEBIT', 'expenses', false, true, 3),
      ('5413', '54', 'الفوائد التمويلية لعقود الإيجار (IFRS 16)', '5', 'DEBIT', 'expenses', false, true, 3),
      ('5414', '54', 'خسائر / مصروف فوارق العملة (IAS 21)', '5', 'DEBIT', 'expenses', false, true, 3),
      ('5415', '54', 'مصروف التقريب النقدي', '5', 'DEBIT', 'expenses', false, true, 3),
      ('55', '5', 'مصروف الزكاة وضريبة الدخل', '5', 'DEBIT', 'expenses', true, true, 2),
      ('551', '55', 'مصروف الزكاة الشرعية السنوية', '5', 'DEBIT', 'expenses', false, true, 3),
      ('552', '55', 'مصروف ضريبة الدخل السنوية', '5', 'DEBIT', 'expenses', false, true, 3),
      ('9', null, 'الحسابات الفنية والرقابية', '9', 'DEBIT', 'technical', true, true, 1),
      ('91', '9', 'حسابات التسوية الفنية', '9', 'DEBIT', 'technical', true, true, 2),
      ('911', '91', 'وسيط فوارق العملة', '9', 'DEBIT', 'technical', false, true, 3),
      ('912', '91', 'وسيط فوارق الكسور', '9', 'DEBIT', 'technical', false, true, 3),
      ('913', '91', 'حسابات التسوية الفنية الأخرى', '9', 'DEBIT', 'technical', false, true, 3),
      ('914', '91', 'وسيط تسوية عمليات الدفع الإلكتروني', '9', 'DEBIT', 'technical', false, true, 3),
    ];

    await batch((b) {
      for (final r in rows) {
        b.insert(
          chartAccounts,
          ChartAccountsCompanion.insert(
            code: r.$1,
            parentCode: Value(r.$2),
            nameAr: r.$3,
            categoryRoot: r.$4,
            normalSide: Value(r.$5),
            moduleKey: Value(r.$6),
            isGroup: Value(r.$7),
            isActive: Value(r.$8),
            level: Value(r.$9),
          ),
          mode: InsertMode.insertOrIgnore,
        );
      }
    });
  }

  Stream<List<ChartAccount>> watchChartAccounts({bool includeInactive = true}) {
    final q = select(chartAccounts);
    if (!includeInactive) q.where((t) => t.isActive.equals(true));
    q.orderBy([(t) => OrderingTerm.asc(t.code)]);
    return q.watch();
  }

  Future<int> insertChartAccount(ChartAccountsCompanion entry) => into(chartAccounts).insert(entry);

  Future<void> setChartAccountActive(int id, bool isActive) async {
    await (update(chartAccounts)..where((t) => t.id.equals(id))).write(
      ChartAccountsCompanion(isActive: Value(isActive)),
    );
  }

  Stream<List<Account>> watchAccountsByModule(String moduleKey, {bool includeInactive = true}) {
    final q = select(accounts)..where((t) => t.moduleKey.equals(moduleKey));
    if (!includeInactive) q.where((t) => t.isActive.equals(true));
    q.orderBy([(t) => OrderingTerm.asc(t.sortOrder), (t) => OrderingTerm.desc(t.id)]);
    return q.watch();
  }

  Stream<List<Account>> watchAllAccounts({bool includeInactive = true}) {
    final q = select(accounts);
    if (!includeInactive) q.where((t) => t.isActive.equals(true));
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
        final code = entry.chartCode.value.isNotEmpty ? entry.chartCode.value : '123111';
        await insertBalancedJournal([
          LedgerEntriesCompanion.insert(
            idempotencyKey: '${key}_MAIN',
            moduleKey: entry.moduleKey.value,
            accountCode: Value(code),
            accountId: Value(id),
            entryType: 'OPENING_BALANCE',
            subBucket: const Value('OPENING'),
            title: 'رصيد افتتاحي: ${entry.name.value}',
            side: side,
            amountDecimal: openBal.toString(),
            createdAt: entry.createdAt.value,
          ),
          LedgerEntriesCompanion.insert(
            idempotencyKey: '${key}_OFFSET',
            moduleKey: 'equity',
            accountCode: const Value('311'),
            entryType: 'OPENING_BALANCE',
            subBucket: const Value('OPENING_EQUITY'),
            title: 'مقابل رصيد افتتاحي: ${entry.name.value}',
            side: offsetSide,
            amountDecimal: openBal.toString(),
            createdAt: entry.createdAt.value,
          ),
        ]);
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
    if (!includeInactive) q.where((t) => t.isActive.equals(true));
    return q.watch();
  }

  Stream<List<ItemWarehouseStock>> watchItemWarehouseStocks() =>
      select(itemWarehouseStocks).watch();

  Future<void> upsertItemWarehouseStock({
    required int itemId,
    required int warehouseId,
    required Decimal deltaQty,
    Decimal? newAvgCost,
  }) async {
    final now = DateTime.now().toIso8601String();
    final existing = await (select(itemWarehouseStocks)
          ..where((t) => t.itemId.equals(itemId) & t.warehouseId.equals(warehouseId)))
        .getSingleOrNull();
    if (existing == null) {
      await into(itemWarehouseStocks).insert(
        ItemWarehouseStocksCompanion.insert(
          itemId: itemId,
          warehouseId: warehouseId,
          qtyDecimal: Value(deltaQty.toString()),
          avgCostDecimal: Value((newAvgCost ?? Decimal.zero).toString()),
          updatedAt: now,
        ),
      );
    } else {
      final current = Decimal.tryParse(existing.qtyDecimal) ?? Decimal.zero;
      final nextQty = current + deltaQty;
      await (update(itemWarehouseStocks)..where((t) => t.id.equals(existing.id))).write(
        ItemWarehouseStocksCompanion(
          qtyDecimal: Value(nextQty.toString()),
          avgCostDecimal: newAvgCost != null
              ? Value(newAvgCost.toString())
              : Value(existing.avgCostDecimal),
          updatedAt: Value(now),
        ),
      );
    }
  }

  Future<int> insertItem(ItemsCompanion entry, {int? initialWarehouseId}) async {
    return transaction(() async {
      final id = await into(items).insert(entry);
      final openQty = Decimal.tryParse(entry.openingStockDecimal.value) ?? Decimal.zero;
      final cost = Decimal.tryParse(entry.costDecimal.value) ?? Decimal.zero;
      if (openQty > Decimal.zero) {
        final whList = await select(warehouses).get();
        final whId = initialWarehouseId ?? (whList.isNotEmpty ? whList.first.id : null);
        final key = 'OPEN_ITEM_${id}_${DateTime.now().microsecondsSinceEpoch}';
        await into(stockMovements).insertOnConflictUpdate(
          StockMovementsCompanion.insert(
            idempotencyKey: key,
            itemId: id,
            warehouseId: Value(whId),
            docNumber: const Value('OPEN'),
            movementType: 'OPENING',
            qtyDeltaDecimal: openQty.toString(),
            unitCostDecimal: Value(cost.toString()),
            currencyCode: Value(entry.currencyCode.value),
            createdAt: entry.createdAt.value,
          ),
        );
        if (whId != null) {
          await upsertItemWarehouseStock(
            itemId: id,
            warehouseId: whId,
            deltaQty: openQty,
            newAvgCost: cost,
          );
        }
        final totalVal = openQty * cost;
        if (totalVal > Decimal.zero) {
          await insertBalancedJournal([
            LedgerEntriesCompanion.insert(
              idempotencyKey: '${key}_DR',
              moduleKey: 'inventory',
              accountCode: Value(entry.inventoryChartCode.value),
              entryType: 'OPENING_STOCK',
              title: 'مخزون افتتاحي: ${entry.name.value}',
              side: 'DEBIT',
              amountDecimal: totalVal.toString(),
              createdAt: entry.createdAt.value,
            ),
            LedgerEntriesCompanion.insert(
              idempotencyKey: '${key}_CR',
              moduleKey: 'equity',
              accountCode: const Value('311'),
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

  Future<void> transferStockBetweenWarehouses({
    required int itemId,
    required int fromWarehouseId,
    required int toWarehouseId,
    required Decimal qty,
    bool allowNegativeStock = false,
  }) async {
    if (fromWarehouseId == toWarehouseId || qty <= Decimal.zero) return;
    await transaction(() async {
      final current = await getItemCurrentStock(itemId, warehouseId: fromWarehouseId);
      if (!allowNegativeStock && current < qty) {
        throw StateError('الرصيد في المخزن المصدر ($current) غير كافٍ للتحويل');
      }
      final item = await (select(items)..where((t) => t.id.equals(itemId))).getSingleOrNull();
      final cost = Decimal.tryParse(item?.costDecimal ?? '0') ?? Decimal.zero;
      final now = DateTime.now().toIso8601String();
      final key = 'TRF_${itemId}_${DateTime.now().microsecondsSinceEpoch}';

      await into(stockMovements).insert(
        StockMovementsCompanion.insert(
          idempotencyKey: '${key}_OUT',
          itemId: itemId,
          warehouseId: Value(fromWarehouseId),
          docNumber: Value(key),
          movementType: 'TRANSFER_OUT',
          qtyDeltaDecimal: (-qty).toString(),
          unitCostDecimal: Value(cost.toString()),
          createdAt: now,
        ),
      );
      await into(stockMovements).insert(
        StockMovementsCompanion.insert(
          idempotencyKey: '${key}_IN',
          itemId: itemId,
          warehouseId: Value(toWarehouseId),
          docNumber: Value(key),
          movementType: 'TRANSFER_IN',
          qtyDeltaDecimal: qty.toString(),
          unitCostDecimal: Value(cost.toString()),
          createdAt: now,
        ),
      );
      await upsertItemWarehouseStock(itemId: itemId, warehouseId: fromWarehouseId, deltaQty: -qty);
      await upsertItemWarehouseStock(
        itemId: itemId,
        warehouseId: toWarehouseId,
        deltaQty: qty,
        newAvgCost: cost,
      );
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
      await assertPeriodOpen(l.createdAt.value);
      final code = l.accountCode.value.trim();
      if (code.isNotEmpty) {
        final acc = await (select(chartAccounts)..where((t) => t.code.equals(code))).getSingleOrNull();
        if (acc != null && acc.isGroup) {
          throw StateError('لا يجوز الترحيل المباشر على الحساب التجميعي ($code - ${acc.nameAr})');
        }
      }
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
        final amt = Decimal.tryParse(line.amountDecimal.value) ?? Decimal.zero;
        final rate = Decimal.tryParse(line.exchangeRateDecimal.value) ?? Decimal.one;
        final funcAmt = (amt * rate).toDecimal(scaleOnInfinitePrecision: 4);
        final enriched = line.functionalAmountDecimal.present
            ? line
            : line.copyWith(functionalAmountDecimal: Value(funcAmt.toString()));
        await into(ledgerEntries).insertOnConflictUpdate(enriched);
      }
    });
  }

  Future<void> insertMultiJournalLines(List<LedgerEntriesCompanion> lines) =>
      insertBalancedJournal(lines);

  Future<void> voidLedgerEntry(int id) async {
    final entry = await (select(ledgerEntries)..where((t) => t.id.equals(id))).getSingleOrNull();
    if (entry != null) {
      await assertPeriodOpen(entry.createdAt);
    }
    await (update(ledgerEntries)..where((t) => t.id.equals(id)))
        .write(const LedgerEntriesCompanion(isVoided: Value(true)));
  }

  Stream<List<InvoiceLine>> watchInvoiceLines({String? documentType}) {
    final q = select(invoiceLines)..where((t) => t.isVoided.equals(false));
    if (documentType != null) q.where((t) => t.documentType.equals(documentType));
    q.orderBy([(t) => OrderingTerm.desc(t.createdAt)]);
    return q.watch();
  }

  Future<Decimal> getItemCurrentStock(int itemId, {int? warehouseId}) async {
    if (warehouseId != null) {
      final row = await (select(itemWarehouseStocks)
            ..where((t) => t.itemId.equals(itemId) & t.warehouseId.equals(warehouseId)))
          .getSingleOrNull();
      if (row != null) return Decimal.tryParse(row.qtyDecimal) ?? Decimal.zero;
    }
    final movs = await (select(stockMovements)
          ..where((t) => t.itemId.equals(itemId) & t.isVoided.equals(false)))
        .get();
    if (movs.isNotEmpty) {
      var qty = Decimal.zero;
      for (final m in movs) {
        if (warehouseId != null && m.warehouseId != warehouseId) continue;
        qty += Decimal.tryParse(m.qtyDeltaDecimal) ?? Decimal.zero;
      }
      return qty;
    }
    final item = await (select(items)..where((t) => t.id.equals(itemId))).getSingleOrNull();
    return warehouseId == null
        ? (Decimal.tryParse(item?.openingStockDecimal ?? '0') ?? Decimal.zero)
        : Decimal.zero;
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
        final itemId = mov.itemId.value;
        final whId = mov.warehouseId.value;
        final deltaQty = Decimal.tryParse(mov.qtyDeltaDecimal.value) ?? Decimal.zero;
        final inCost = Decimal.tryParse(mov.unitCostDecimal.value) ?? Decimal.zero;

        final item = await (select(items)..where((t) => t.id.equals(itemId))).getSingleOrNull();
        Decimal? updatedAvg;
        if (item != null && useWeightedAverage && mov.movementType.value == 'PURCHASE_IN') {
          final allQty = await getItemCurrentStock(itemId);
          final prevQty = (allQty - deltaQty).clampZero();
          final prevCost = Decimal.tryParse(item.costDecimal) ?? Decimal.zero;
          final denom = prevQty + deltaQty;
          if (denom > Decimal.zero) {
            updatedAvg = ((prevQty * prevCost) + (deltaQty * inCost)) / denom;
            await (update(items)..where((t) => t.id.equals(itemId))).write(
              ItemsCompanion(costDecimal: Value(updatedAvg.toDecimal(scaleOnInfinitePrecision: 4).toString())),
            );
          }
        }
        if (whId != null) {
          await upsertItemWarehouseStock(
            itemId: itemId,
            warehouseId: whId,
            deltaQty: deltaQty,
            newAvgCost: updatedAvg,
          );
        }
      }
    });
  }

  Stream<List<StockMovement>> watchStockMovements({int? itemId}) {
    final q = select(stockMovements)..where((t) => t.isVoided.equals(false));
    if (itemId != null) q.where((t) => t.itemId.equals(itemId));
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
    final entries = await (select(ledgerEntries)..where((t) => t.isVoided.equals(false))).get();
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
        accountCode: const Value('4111'),
        entryType: 'YEAR_CLOSE',
        title: 'إقفال الإيرادات - سنة $fiscalYear',
        side: 'DEBIT',
        amountDecimal: netRevenue.toString(),
        createdAt: now.toIso8601String(),
      ));
      journalLines.add(LedgerEntriesCompanion.insert(
        idempotencyKey: '${key}_REV_CR',
        moduleKey: 'equity',
        accountCode: const Value('331'),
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
        accountCode: const Value('5111'),
        entryType: 'YEAR_CLOSE',
        title: 'إقفال المصروفات والتكاليف - سنة $fiscalYear',
        side: 'CREDIT',
        amountDecimal: netExpense.toString(),
        createdAt: now.toIso8601String(),
      ));
      journalLines.add(LedgerEntriesCompanion.insert(
        idempotencyKey: '${key}_EXP_DR',
        moduleKey: 'equity',
        accountCode: const Value('331'),
        entryType: 'YEAR_CLOSE',
        subBucket: const Value('RETAINED_EARNINGS'),
        title: 'خصم المصروفات من الأرباح المحتجزة - سنة $fiscalYear',
        side: 'DEBIT',
        amountDecimal: netExpense.toString(),
        createdAt: now.toIso8601String(),
      ));
    }
    if (journalLines.isNotEmpty) await insertBalancedJournal(journalLines);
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

  Stream<AppSetting?> watchSettings() =>
      (select(appSettings)..where((t) => t.id.equals(1))).watchSingleOrNull();

  Future<void> saveSettings(AppSettingsCompanion entry) =>
      into(appSettings).insertOnConflictUpdate(entry.copyWith(id: const Value(1)));
}

extension _DecimalClamp on Decimal {
  Decimal clampZero() => this < Decimal.zero ? Decimal.zero : this;
}

LazyDatabase _openConnection() {
  return LazyDatabase(() async {
    final dir = await getApplicationDocumentsDirectory();
    final file = File(p.join(dir.path, 'clothing_erp.sqlite'));
    return NativeDatabase.createInBackground(file);
  });
}
