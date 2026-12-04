import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:paydial/core/providers/database_providers.dart';
import 'package:paydial/core/security/secure_credential_store.dart';
import 'package:paydial/features/backup/data/backup_service.dart';

final backupServiceProvider = Provider<BackupService>((ref) {
  final db = ref.watch(appDatabaseProvider);
  final secureStore = ref.watch(secureCredentialStoreProvider);
  return BackupService(db, secureStore: secureStore);
});
