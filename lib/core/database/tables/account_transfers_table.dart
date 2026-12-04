import 'package:drift/drift.dart';
import 'accounts_table.dart';

@DataClassName('AccountTransferEntry')
class AccountTransfersTable extends Table {
  @override
  String get tableName => 'account_transfers';

  TextColumn get id => text()();
  TextColumn get fromAccountId => text().references(
    AccountsTable,
    #id,
    onDelete: KeyAction.restrict,
  )();
  TextColumn get toAccountId => text().references(
    AccountsTable,
    #id,
    onDelete: KeyAction.restrict,
  )();
  IntColumn get amountMinor => integer()();
  TextColumn get currencyCode => text().withDefault(const Constant('EGP'))();
  TextColumn get transferDate => text()(); // 'YYYY-MM-DD'
  TextColumn get note => text().nullable()();
  TextColumn get createdAt => text()();
  TextColumn get updatedAt => text()();

  @override
  Set<Column> get primaryKey => {id};

  @override
  List<String> get customConstraints => [
    'CHECK (amount_minor > 0)',
    'CHECK (from_account_id != to_account_id)',
  ];
}
