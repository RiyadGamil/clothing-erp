import 'dart:io';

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
  TextColumn get side => text()();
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
  BackupLogs,
  AppSettings,
])
class AppDatabase extends _$AppDatabase {
  AppDatabase() : super(_openConnection());

  @override
  int get schemaVersion => 2;

  @override
  MigrationStrategy get migration => MigrationStrategy(
        onCreate: (m) async => m.createAll(),
        onUpgrade: (m, from, to) async {
          if (from < 2) {
            await m.createTable(appSettings);
          }
        },
      );

  Stream<List<Account>> watchAccountsByModule(String moduleKey) {
    return (select(accounts)
          ..where((t) => t.moduleKey.equals(moduleKey) & t.isActive.equals(true))
          ..orderBy([(t) => OrderingTerm.asc(t.sortOrder), (t) => OrderingTerm.desc(t.id)]))
        .watch();
  }

  Stream<List<Account>> watchAllAccounts() {
    return (select(accounts)
          ..where((t) => t.isActive.equals(true))
          ..orderBy([(t) => OrderingTerm.asc(t.sortOrder), (t) => OrderingTerm.desc(t.id)]))
        .watch();
  }

  Future<int> insertAccount(AccountsCompanion entry) => into(accounts).insert(entry);

  Stream<List<Currency>> watchCurrencies() => select(currencies).watch();

  Future<int> insertCurrency(CurrenciesCompanion entry) =>
      into(currencies).insertOnConflictUpdate(entry);

  Stream<List<Warehouse>> watchWarehouses() =>
      (select(warehouses)..where((t) => t.isActive.equals(true))).watch();

  Future<int> insertWarehouse(WarehousesCompanion entry) => into(warehouses).insert(entry);

  Stream<List<Item>> watchItems() =>
      (select(items)..where((t) => t.isActive.equals(true))).watch();

  Future<int> insertItem(ItemsCompanion entry) => into(items).insert(entry);

  Stream<List<LedgerEntry>> watchAllEntries() {
    return (select(ledgerEntries)
          ..where((t) => t.isVoided.equals(false))
          ..orderBy([(t) => OrderingTerm.desc(t.createdAt)]))
        .watch();
  }

  Future<int> insertLedgerEntry(LedgerEntriesCompanion entry) =>
      into(ledgerEntries).insertOnConflictUpdate(entry);

  Future<void> insertMultiJournalLines(List<LedgerEntriesCompanion> lines) async {
    await transaction(() async {
      for (final line in lines) {
        await into(ledgerEntries).insertOnConflictUpdate(line);
      }
    });
  }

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

  Future<void> saveInvoiceTransaction({
    required List<InvoiceLinesCompanion> lines,
    required LedgerEntriesCompanion accountingEntry,
  }) async {
    await transaction(() async {
      for (final line in lines) {
        await into(invoiceLines).insert(line);
      }
      await into(ledgerEntries).insertOnConflictUpdate(accountingEntry);
    });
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
