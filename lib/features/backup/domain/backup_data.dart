import 'dart:convert';

class BackupException implements Exception {
  final String message;
  const BackupException(this.message);

  @override
  String toString() => message;
}

class InvalidBackupFormatException extends BackupException {
  const InvalidBackupFormatException([super.message = 'Invalid or corrupt backup file format.']);
}

class IncompatibleBackupException extends BackupException {
  const IncompatibleBackupException([super.message = 'Incompatible backup file version or application.']);
}

/// App names a backup may carry: the current one, then earlier names.
const Set<String> compatibleAppNames = {'Paydial', 'SpendWise', 'money_tracker'};

/// Metadata header describing the backup archive.
class BackupMetadata {
  final int version;
  final int schemaVersion;
  final String appName;
  final DateTime createdAt;
  final String? deviceInfo;

  const BackupMetadata({
    required this.version,
    required this.schemaVersion,
    required this.appName,
    required this.createdAt,
    this.deviceInfo,
  });

  Map<String, dynamic> toJson() => {
    'version': version,
    'schemaVersion': schemaVersion,
    'appName': appName,
    'createdAt': createdAt.toIso8601String(),
    if (deviceInfo != null) 'deviceInfo': deviceInfo,
  };

  factory BackupMetadata.fromJson(Map<String, dynamic> json) {
    final version = json['version'] as int?;
    final schemaVersion = json['schemaVersion'] as int?;
    final appName = json['appName'] as String?;
    final createdAtStr = json['createdAt'] as String?;

    if (version == null || schemaVersion == null || appName == null || createdAtStr == null) {
      throw const InvalidBackupFormatException('Backup metadata missing required fields.');
    }
    if (version != 1) {
      throw IncompatibleBackupException('Unsupported backup format version: $version.');
    }
    if (schemaVersion <= 0) {
      throw InvalidBackupFormatException('Invalid schema version: $schemaVersion.');
    }

    // Paydial was called SpendWise (and money_tracker before that). Their
    // backups are how users move data over to the new app ID, so keep them.
    if (!compatibleAppNames.contains(appName)) {
      throw IncompatibleBackupException('Backup is for app "$appName", expected Paydial.');
    }

    DateTime parsedDate;
    try {
      parsedDate = DateTime.parse(createdAtStr);
    } on FormatException {
      throw const InvalidBackupFormatException('Invalid timestamp in backup metadata.');
    }

    return BackupMetadata(
      version: version,
      schemaVersion: schemaVersion,
      appName: appName,
      createdAt: parsedDate,
      deviceInfo: json['deviceInfo'] as String?,
    );
  }
}

/// Complete backup container payload holding all serialized tables.
class BackupData {
  final BackupMetadata metadata;
  final List<Map<String, dynamic>> categories;
  final List<Map<String, dynamic>> budgetCycles;
  final List<Map<String, dynamic>> categoryBudgets;
  final List<Map<String, dynamic>> transactions;
  final List<Map<String, dynamic>> transactionPresets;
  final List<Map<String, dynamic>> appSettings;
  final List<Map<String, dynamic>> notificationEvents;
  final List<Map<String, dynamic>> recurringBills;
  final List<Map<String, dynamic>> billOccurrences;
  final List<Map<String, dynamic>> savingsGoals;
  final List<Map<String, dynamic>> savingsMovements;
  final List<Map<String, dynamic>> accounts;
  final List<Map<String, dynamic>> accountTransfers;

  const BackupData({
    required this.metadata,
    required this.categories,
    required this.budgetCycles,
    required this.categoryBudgets,
    required this.transactions,
    required this.transactionPresets,
    required this.appSettings,
    this.notificationEvents = const [],
    this.recurringBills = const [],
    this.billOccurrences = const [],
    this.savingsGoals = const [],
    this.savingsMovements = const [],
    this.accounts = const [],
    this.accountTransfers = const [],
  });

  int get transactionCount => transactions.length;
  int get categoryCount => categories.length;
  int get budgetCycleCount => budgetCycles.length;
  int get presetCount => transactionPresets.length;
  int get billCount => recurringBills.length;
  int get savingsGoalCount => savingsGoals.length;
  int get accountCount => accounts.length;

  Map<String, dynamic> toJson() => {
    'metadata': metadata.toJson(),
    'data': {
      'categories': categories,
      'budgetCycles': budgetCycles,
      'categoryBudgets': categoryBudgets,
      'transactions': transactions,
      'transactionPresets': transactionPresets,
      'appSettings': appSettings,
      'notificationEvents': notificationEvents,
      'recurringBills': recurringBills,
      'billOccurrences': billOccurrences,
      'savingsGoals': savingsGoals,
      'savingsMovements': savingsMovements,
      'accounts': accounts,
      'accountTransfers': accountTransfers,
    },
  };

  factory BackupData.fromJson(Map<String, dynamic> json) {
    final metaJson = json['metadata'];
    if (metaJson == null || metaJson is! Map<String, dynamic>) {
      throw const InvalidBackupFormatException('Missing backup metadata.');
    }
    final metadata = BackupMetadata.fromJson(metaJson);

    final dataJson = json['data'];
    if (dataJson == null || dataJson is! Map<String, dynamic>) {
      throw const InvalidBackupFormatException('Missing backup data payload.');
    }

    List<Map<String, dynamic>> parseList(
      String key, {
      Map<String, Type> requiredFields = const {},
    }) {
      final list = dataJson[key];
      if (list == null) return [];
      if (list is! List) {
        throw InvalidBackupFormatException('Invalid data type for key: $key');
      }
      final rows = <Map<String, dynamic>>[];
      for (var i = 0; i < list.length; i++) {
        final item = list[i];
        if (item is! Map) {
          throw InvalidBackupFormatException(
            'Row $i in "$key" must be a JSON object.',
          );
        }
        final map = Map<String, dynamic>.from(item);
        for (final entry in requiredFields.entries) {
          final val = map[entry.key];
          final valid = switch (entry.value) {
            const (String) => val is String,
            const (int) => val is int,
            const (bool) => val is bool,
            _ => val != null,
          };
          if (!valid) {
            throw InvalidBackupFormatException(
              'Row $i in "$key" has missing or invalid field "${entry.key}".',
            );
          }
        }
        rows.add(map);
      }
      return rows;
    }

    return BackupData(
      metadata: metadata,
      categories: parseList(
        'categories',
        requiredFields: const {'id': String, 'name': String},
      ),
      budgetCycles: parseList(
        'budgetCycles',
        requiredFields: const {
          'id': String,
          'startDate': String,
          'endDate': String,
        },
      ),
      categoryBudgets: parseList(
        'categoryBudgets',
        requiredFields: const {
          'id': String,
          'cycleId': String,
          'categoryId': String,
          'budgetAmountMinor': int,
        },
      ),
      transactions: parseList(
        'transactions',
        requiredFields: const {
          'id': String,
          'amountMinor': int,
          'transactionDate': String,
          'type': String,
        },
      ),
      transactionPresets: parseList(
        'transactionPresets',
        requiredFields: const {
          'id': String,
          'title': String,
          'amountMinor': int,
        },
      ),
      appSettings: parseList(
        'appSettings',
        requiredFields: const {'key': String, 'value': String},
      ),
      notificationEvents: parseList(
        'notificationEvents',
        requiredFields: const {
          'id': String,
          'cycleId': String,
          'eventType': String,
        },
      ),
      recurringBills: parseList(
        'recurringBills',
        requiredFields: const {
          'id': String,
          'title': String,
          'amountMinor': int,
          'frequency': String,
          'anchorDate': String,
        },
      ),
      billOccurrences: parseList(
        'billOccurrences',
        requiredFields: const {
          'id': String,
          'billId': String,
          'dueDate': String,
          'status': String,
        },
      ),
      savingsGoals: parseList(
        'savingsGoals',
        requiredFields: const {
          'id': String,
          'name': String,
          'targetMinor': int,
        },
      ),
      savingsMovements: parseList(
        'savingsMovements',
        requiredFields: const {
          'id': String,
          'amountMinor': int,
          'kind': String,
        },
      ),
      accounts: parseList(
        'accounts',
        requiredFields: const {
          'id': String,
          'name': String,
          'type': String,
        },
      ),
      accountTransfers: parseList(
        'accountTransfers',
        requiredFields: const {
          'id': String,
          'fromAccountId': String,
          'toAccountId': String,
          'amountMinor': int,
          'transferDate': String,
        },
      ),
    );
  }

  factory BackupData.fromJsonString(String rawJson) {
    try {
      final decoded = jsonDecode(rawJson);
      if (decoded is! Map<String, dynamic>) {
        throw const InvalidBackupFormatException('Backup root must be a JSON object.');
      }
      return BackupData.fromJson(decoded);
    } on FormatException catch (e) {
      throw InvalidBackupFormatException('Corrupt JSON string: ${e.message}');
    }
  }

  String toFormattedJsonString() {
    return const JsonEncoder.withIndent('  ').convert(toJson());
  }
}
