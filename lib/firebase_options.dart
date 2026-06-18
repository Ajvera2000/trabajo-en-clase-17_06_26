import 'package:firebase_core/firebase_core.dart';

class DefaultFirebaseOptions {
  static const String apiKey = 'AIzaSyDcIgROXrn_wbWPQrdPOTpOs4y36YwUV8U';
  static const String appId = '1:667598405830:android:c2bf48ecbb12bc04a057c7';
  static const String messagingSenderId = '667598405830';
  static const String projectId = 'trabajo-ca407';
  static const String storageBucket = 'trabajo-ca407.firebasestorage.app';

  static FirebaseOptions get currentPlatform => const FirebaseOptions(
        apiKey: apiKey,
        appId: appId,
        messagingSenderId: messagingSenderId,
        projectId: projectId,
        storageBucket: storageBucket,
      );

  static bool get isConfigured {
    return apiKey.isNotEmpty &&
        appId.isNotEmpty &&
        messagingSenderId.isNotEmpty &&
        projectId.isNotEmpty &&
        storageBucket.isNotEmpty;
  }
}
