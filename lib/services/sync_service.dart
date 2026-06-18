import 'package:dio/dio.dart';

import 'database_service.dart';
import 'firestore_service.dart';

class SyncService {
  SyncService._privateConstructor();
  static final SyncService instance = SyncService._privateConstructor();

  final Dio dio = Dio();

  // Replace this URL with your backend sync endpoint when Firestore is not configured.
  static const String remoteSyncUrl = 'https://your-backend.example.com/api/reports/sync';

  Future<void> syncPendingReports() async {
    final pending = await DatabaseService.instance.getPendingReports();
    if (pending.isEmpty) return;

    if (FirestoreService.instance.isConfigured) {
      await FirestoreService.instance.syncReports(pending);
      for (final report in pending) {
        final updated = report.copyWith(synced: true);
        await DatabaseService.instance.updateReport(updated);
      }
      return;
    }

    try {
      final response = await dio.post(
        remoteSyncUrl,
        data: {
          'reports': pending.map((report) => {
                'title': report.title,
                'summary': report.summary,
                'source': report.source,
                'createdAt': report.createdAt.toIso8601String(),
              }).toList(),
        },
      );

      if (response.statusCode == 200) {
        for (final report in pending) {
          final updated = report.copyWith(synced: true);
          await DatabaseService.instance.updateReport(updated);
        }
      }
    } catch (_) {
      rethrow;
    }
  }
}
