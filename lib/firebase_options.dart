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
    apiKey: 'AIzaSyAXQf_h7DyI2D7illBOARH1Gg3XOcQxq3k',
    appId: '1:146438217654:web:897b8c08e01842a8b9ab17',
    messagingSenderId: '146438217654',
    projectId: 'qafh-mad-project',
    authDomain: 'qafh-mad-project.firebaseapp.com',
    storageBucket: 'qafh-mad-project.firebasestorage.app',
    measurementId: 'G-VND8ZC2VS6',
  );

  static const FirebaseOptions android = FirebaseOptions(
    apiKey: 'AIzaSyBAV6uutMycjR7iolZFklOM3x51rDt62Dk',
    appId: '1:146438217654:android:010474e888dffaceb9ab17',
    messagingSenderId: '146438217654',
    projectId: 'qafh-mad-project',
    storageBucket: 'qafh-mad-project.firebasestorage.app',
  );

  static const FirebaseOptions ios = FirebaseOptions(
    apiKey: 'AIzaSyCju8i_YbPhZBSTW6ENzjk_q_f5ghRYu6s',
    appId: '1:146438217654:ios:015a72080ee95d6db9ab17',
    messagingSenderId: '146438217654',
    projectId: 'qafh-mad-project',
    storageBucket: 'qafh-mad-project.firebasestorage.app',
    iosBundleId: 'com.example.hawahawa',
  );

  static const FirebaseOptions macos = FirebaseOptions(
    apiKey: 'AIzaSyCju8i_YbPhZBSTW6ENzjk_q_f5ghRYu6s',
    appId: '1:146438217654:ios:015a72080ee95d6db9ab17',
    messagingSenderId: '146438217654',
    projectId: 'qafh-mad-project',
    storageBucket: 'qafh-mad-project.firebasestorage.app',
    iosBundleId: 'com.example.hawahawa',
  );

  static const FirebaseOptions windows = FirebaseOptions(
    apiKey: 'AIzaSyAXQf_h7DyI2D7illBOARH1Gg3XOcQxq3k',
    appId: '1:146438217654:web:bc0aafcfa66b72b8b9ab17',
    messagingSenderId: '146438217654',
    projectId: 'qafh-mad-project',
    authDomain: 'qafh-mad-project.firebaseapp.com',
    storageBucket: 'qafh-mad-project.firebasestorage.app',
    measurementId: 'G-B531HRRDW3',
  );

}