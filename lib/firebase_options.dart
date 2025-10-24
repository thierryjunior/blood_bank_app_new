// File generated for your Flutter project
// ignore_for_file: type=lint
import 'package:firebase_core/firebase_core.dart' show FirebaseOptions;
import 'package:flutter/foundation.dart' show defaultTargetPlatform, kIsWeb, TargetPlatform;

/// Default [FirebaseOptions] for your Firebase apps.
///
/// Usage:
/// ```dart
/// import 'firebase_options.dart';
/// await Firebase.initializeApp(
///   options: DefaultFirebaseOptions.currentPlatform,
/// );
/// ```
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
      case TargetPlatform.linux:
        throw UnsupportedError(
          'DefaultFirebaseOptions have not been configured for this platform.',
        );
      default:
        throw UnsupportedError(
          'DefaultFirebaseOptions are not supported for this platform.',
        );
    }
  }

  // WEB CONFIGURATION
  static const FirebaseOptions web = FirebaseOptions(
    apiKey: 'AIzaSyBtIFvZNLtGvf1oDr1_RZIkutRdhmr0GvE', // Remplacer par votre clé Web si disponible
    appId: '1:712882723927:web:f326f5cef573baf3ac1712',
    messagingSenderId: '712882723927',
    projectId: 'bloodbankbf-app',
    authDomain: 'bloodbankbf-app.firebaseapp.com',
    storageBucket: 'bloodbankbf-app.firebasestorage.app',
  );

  // ANDROID CONFIGURATION
  static const FirebaseOptions android = FirebaseOptions(
    apiKey: 'AIzaSyB-h-FrR-LTuR8fYGNtxH6bebbZBvWY3IE',
    appId: '1:712882723927:android:5b00404b569cc60aac1712',
    messagingSenderId: '712882723927',
    projectId: 'bloodbankbf-app',
    storageBucket: 'bloodbankbf-app.firebasestorage.app',
  );

  // iOS CONFIGURATION
  static const FirebaseOptions ios = FirebaseOptions(
    apiKey: 'YOUR_IOS_API_KEY', // Remplacer par votre clé iOS depuis GoogleService-Info.plist
    appId: '1:712882723927:ios:98202c4f6ad61365ac1712',
    messagingSenderId: '712882723927',
    projectId: 'bloodbankbf-app',
    storageBucket: 'bloodbankbf-app.firebasestorage.app',
    iosBundleId: 'com.example.blood_bank_app',
  );

  // macOS CONFIGURATION (identique à iOS)
  static const FirebaseOptions macos = FirebaseOptions(
    apiKey: 'YOUR_IOS_API_KEY', // Remplacer par votre clé iOS
    appId: '1:712882723927:ios:98202c4f6ad61365ac1712',
    messagingSenderId: '712882723927',
    projectId: 'bloodbankbf-app',
    storageBucket: 'bloodbankbf-app.firebasestorage.app',
    iosBundleId: 'com.example.blood_bank_app',
  );
}
