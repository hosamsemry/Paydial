import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:paydial/core/providers/database_providers.dart';
import 'package:paydial/features/backup/data/backup_service.dart';

final backupServiceProvider = Provider<BackupService>((ref) {
  final db = ref.watch(appDatabaseProvider);
  return BackupService(db);
});
