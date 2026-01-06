import 'package:firebase_core/firebase_core.dart' show FirebaseOptions;
import 'package:flutter/foundation.dart'
    show defaultTargetPlatform, TargetPlatform, kIsWeb;

class DefaultFirebaseOptions {
  static FirebaseOptions get currentPlatform {
    if (kIsWeb) {
      return web;
    }
    switch (defaultTargetPlatform) {
      case TargetPlatform.android:
        return android;
      case TargetPlatform.iOS:
        return ios;
      case TargetPlatform.macOS:
        return macos;
      case TargetPlatform.windows:
        return windows;
      case TargetPlatform.linux:
        throw UnsupportedError(
          'DefaultFirebaseOptions have not been configured for linux - '
          'you can reconfigure this by running the FlutterFire CLI again.',
        );
      default:
        throw UnsupportedError(
          'DefaultFirebaseOptions are not supported for this platform.',
        );
    }
  }

  static const FirebaseOptions web = FirebaseOptions(
    apiKey: 'YOUR_WEB_API_KEY',
    appId: '1:146438217654:web:897b8c08e01842a8b9ab17',
    messagingSenderId: '146438217654',
    projectId: 'qafh-mad-project',
    authDomain: 'qafh-mad-project.firebaseapp.com',
    storageBucket: 'qafh-mad-project.firebasestorage.app',
    measurementId: 'G-VND8ZC2VS6',
  );

  static const FirebaseOptions android = FirebaseOptions(
    apiKey: 'YOUR_ANDROID_API_KEY',
    appId: '1:146438217654:android:010474e888dffaceb9ab17',
    messagingSenderId: '146438217654',
    projectId: 'qafh-mad-project',
    storageBucket: 'qafh-mad-project.firebasestorage.app',
  );

  static const FirebaseOptions ios = FirebaseOptions(
    apiKey: 'YOUR_IOS_API_KEY',
    appId: '1:146438217654:ios:015a72080ee95d6db9ab17',
    messagingSenderId: '146438217654',
    projectId: 'qafh-mad-project',
    storageBucket: 'qafh-mad-project.firebasestorage.app',
    iosBundleId: 'com.example.hawahawa',
  );

  static const FirebaseOptions macos = FirebaseOptions(
    apiKey: 'YOUR_IOS_API_KEY',
    appId: '1:146438217654:ios:015a72080ee95d6db9ab17',
    messagingSenderId: '146438217654',
    projectId: 'qafh-mad-project',
    storageBucket: 'qafh-mad-project.firebasestorage.app',
    iosBundleId: 'com.example.hawahawa',
  );

  static const FirebaseOptions windows = FirebaseOptions(
    apiKey: 'YOUR_WEB_API_KEY',
    appId: '1:146438217654:web:bc0aafcfa66b72b8b9ab17',
    messagingSenderId: '146438217654',
    projectId: 'qafh-mad-project',
    authDomain: 'qafh-mad-project.firebaseapp.com',
    storageBucket: 'qafh-mad-project.firebasestorage.app',
    measurementId: 'G-B531HRRDW3',
  );

}