// File generated manually for 3elagy app
// Project: dashboared-62321

import 'package:firebase_core/firebase_core.dart' show FirebaseOptions;
import 'package:flutter/foundation.dart'
    show defaultTargetPlatform, kIsWeb, TargetPlatform;

class DefaultFirebaseOptions {
  static FirebaseOptions get currentPlatform {
    if (kIsWeb) {
      return web;
    }
    switch (defaultTargetPlatform) {
      case TargetPlatform.android:
        return android;
      case TargetPlatform.iOS:
        throw UnsupportedError('iOS not configured yet.');
      case TargetPlatform.macOS:
        throw UnsupportedError('macOS not configured yet.');
      case TargetPlatform.windows:
        throw UnsupportedError('Windows not configured yet.');
      case TargetPlatform.linux:
        throw UnsupportedError('Linux not configured yet.');
      default:
        throw UnsupportedError('Unknown platform.');
    }
  }

  // Android app
  static const FirebaseOptions android = FirebaseOptions(
    apiKey:            'AIzaSyBAlDw8I7evqNcJpZuEJRI9gTdE7VsClFU',
    appId:             '1:591347826816:android:5810ee54b46cfe4d4c2665',
    messagingSenderId: '591347826816',
    projectId:         'dashboared-62321',
    storageBucket:     'dashboared-62321.appspot.com',
  );

  // Web app (for dashboard)
  static const FirebaseOptions web = FirebaseOptions(
    apiKey:            'AIzaSyBAlDw8I7evqNcJpZuEJRI9gTdE7VsClFU',
    appId:             '1:591347826816:web:7861ffa39b0245104c2665',
    messagingSenderId: '591347826816',
    projectId:         'dashboared-62321',
    storageBucket:     'dashboared-62321.appspot.com',
    authDomain:        'dashboared-62321.firebaseapp.com',
  );
}
