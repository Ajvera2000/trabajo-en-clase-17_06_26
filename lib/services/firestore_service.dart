import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_core/firebase_core.dart';

import '../firebase_options.dart';
import '../models/report.dart';

class FirestoreService {
  FirestoreService._privateConstructor();
  static final FirestoreService instance = FirestoreService._privateConstructor();

  bool _initialized = false;

  FirebaseFirestore get firestore => FirebaseFirestore.instance;

  bool get isConfigured => _initialized;

  Future<void> init() async {
    try {
      if (DefaultFirebaseOptions.isConfigured) {
        await Firebase.initializeApp(
          options: DefaultFirebaseOptions.currentPlatform,
        );
      } else {
        await Firebase.initializeApp();
      }
      firestore.settings = const Settings(persistenceEnabled: true);
      _initialized = true;
    } catch (_) {
      _initialized = false;
    }
  }

  Future<void> syncReports(List<ReportItem> reports) async {
    for (final report in reports) {
      final data = {
        'title': report.title,
        'summary': report.summary,
        'source': report.source,
        'createdAt': report.createdAt.toIso8601String(),
        'synced': true,
      };
      await firestore.collection('reports').add(data);
    }
  }
}
