import 'package:drift/drift.dart';

@DataClassName('AccountEntry')
class AccountsTable extends Table {
  @override
  String get tableName => 'accounts';

  TextColumn get id => text()();
  TextColumn get name => text()();
  TextColumn get type => text()(); // 'cash', 'bank', 'card', 'wallet'
  TextColumn get currencyCode => text().withDefault(const Constant('EGP'))();
  IntColumn get openingBalanceMinor => integer().withDefault(const Constant(0))();
  TextColumn get icon => text().nullable()();
  BoolColumn get isDefault => boolean().withDefault(const Constant(false))();
  BoolColumn get isArchived => boolean().withDefault(const Constant(false))();
  TextColumn get createdAt => text()();
  TextColumn get updatedAt => text()();

  @override
  Set<Column> get primaryKey => {id};

  @override
  List<String> get customConstraints => [
    "CHECK (type IN ('cash', 'bank', 'card', 'wallet'))",
  ];
}
