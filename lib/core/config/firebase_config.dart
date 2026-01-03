import 'package:firebase_core/firebase_core.dart';
import 'package:flutter/foundation.dart';

class FirebaseConfig {
  static Future<void> initialize() async {
    // For web, Firebase is initialized in index.html
    // For mobile, we need to initialize here
    if (kIsWeb) {
      // Skip - already initialized in index.html
      return;
    }

    await Firebase.initializeApp(
      options: _getFirebaseOptions(),
    );
  }

  static FirebaseOptions _getFirebaseOptions() {
    if (defaultTargetPlatform == TargetPlatform.android) {
      return const FirebaseOptions(
        apiKey: 'AIzaSyCTer4EnXfVb3egDTymMc_doPfnaoH6Lgs',
        appId: '1:708312480824:android:1ded4497a5c4709751bacd',
        messagingSenderId: '708312480824',
        projectId: 'smart-city-23',
        storageBucket: 'smart-city-23.firebasestorage.app',
      );
    } else if (defaultTargetPlatform == TargetPlatform.iOS) {
      return const FirebaseOptions(
        apiKey: 'YOUR_IOS_API_KEY',
        appId: 'YOUR_IOS_APP_ID',
        messagingSenderId: '708312480824',
        projectId: 'smart-city-23',
        storageBucket: 'smart-city-23.firebasestorage.app',
        iosBundleId: 'com.smartcity.app',
      );
    } else {
      throw UnsupportedError('Unsupported platform');
    }
  }
}
