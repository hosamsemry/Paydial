import 'package:paydial/core/money/money.dart';

enum AccountType {
  cash,
  bank,
  card,
  wallet;

  static AccountType fromString(String value) {
    return switch (value.toLowerCase()) {
      'cash' => AccountType.cash,
      'bank' => AccountType.bank,
      'card' => AccountType.card,
      'wallet' => AccountType.wallet,
      _ => AccountType.cash,
    };
  }

  String toDbString() => name;
}

class Account {
  final String id;
  final String name;
  final AccountType type;
  final String currencyCode;
  final Money openingBalance;
  final String? icon;
  final bool isDefault;
  final bool isArchived;
  final DateTime createdAt;
  final DateTime updatedAt;

  const Account({
    required this.id,
    required this.name,
    required this.type,
    required this.currencyCode,
    required this.openingBalance,
    this.icon,
    this.isDefault = false,
    this.isArchived = false,
    required this.createdAt,
    required this.updatedAt,
  });

  AppCurrency get currency => AppCurrency.fromCode(currencyCode);

  @override
  bool operator ==(Object other) =>
      identical(this, other) || (other is Account && other.id == id);

  @override
  int get hashCode => id.hashCode;
}

class AccountWithBalance {
  final Account account;
  final Money currentBalance;
  final Money totalInflow;
  final Money totalOutflow;

  const AccountWithBalance({
    required this.account,
    required this.currentBalance,
    required this.totalInflow,
    required this.totalOutflow,
  });
}

class AccountTransfer {
  final String id;
  final String fromAccountId;
  final String toAccountId;
  final String fromAccountName;
  final String toAccountName;
  final Money amount;
  final String currencyCode;
  final DateTime date;
  final String? note;
  final DateTime createdAt;

  const AccountTransfer({
    required this.id,
    required this.fromAccountId,
    required this.toAccountId,
    required this.fromAccountName,
    required this.toAccountName,
    required this.amount,
    required this.currencyCode,
    required this.date,
    this.note,
    required this.createdAt,
  });
}
