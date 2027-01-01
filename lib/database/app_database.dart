import 'dart:io';
import 'package:drift/drift.dart';
import 'package:drift/native.dart';
import 'package:path/path.dart' as p;
import 'package:path_provider/path_provider.dart';

part 'app_database.g.dart';

class SetupEntries extends Table {
  IntColumn get id => integer().autoIncrement()();
  TextColumn get moduleKey => text()();
  TextColumn get title => text()();
  TextColumn get subtype => text().withDefault(const Constant('GENERAL'))();
  TextColumn get amountDecimal => text().withDefault(const Constant('0.00'))();
  TextColumn get notes => text().nullable()();
  TextColumn get createdAt => text()();
}

@DriftDatabase(tables: [SetupEntries])
class AppDatabase extends _$AppDatabase {
  AppDatabase() : super(_openConnection());

  @override
  int get schemaVersion => 1;

  @override
  MigrationStrategy get migration => MigrationStrategy(
        beforeOpen: (details) async {
          await customStatement('PRAGMA foreign_keys = ON;');
        },
      );

  Stream<List<SetupEntry>> watchEntries(String moduleKey) {
    return (select(setupEntries)
          ..where((t) => t.moduleKey.equals(moduleKey))
          ..orderBy([(t) => OrderingTerm.desc(t.id)]))
        .watch();
  }

  Future<int> insertEntry({
    required String moduleKey,
    required String title,
    required String subtype,
    required String amountDecimal,
    String? notes,
  }) {
    return into(setupEntries).insert(
      SetupEntriesCompanion.insert(
        moduleKey: moduleKey,
        title: title,
        subtype: Value(subtype),
        amountDecimal: Value(amountDecimal),
        notes: Value(notes),
        createdAt: DateTime.now().toIso8601String(),
      ),
    );
  }
}

LazyDatabase _openConnection() {
  return LazyDatabase(() async {
    final dir = await getApplicationDocumentsDirectory();
    final file = File(p.join(dir.path, 'clothing_erp.sqlite'));
    return NativeDatabase.createInBackground(file);
  });
}
