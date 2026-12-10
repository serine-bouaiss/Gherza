// Connection settings for the Firebase project "gherza-615a7".
// Same format as the file `flutterfire configure` generates; running
// `flutterfire configure --project=gherza-615a7` later will simply replace it.
//
// These keys are not secret: they only say which Firebase project the app
// talks to. What users may read or write is decided by firestore.rules.
// ignore_for_file: type=lint
import 'package:firebase_core/firebase_core.dart' show FirebaseOptions;
import 'package:flutter/foundation.dart'
    show defaultTargetPlatform, kIsWeb, TargetPlatform;

/// Default [FirebaseOptions] for use with your Firebase apps.
///
/// Example:
/// ```dart
/// import 'firebase_options.dart';
/// // ...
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
        throw UnsupportedError(
          'DefaultFirebaseOptions have not been configured for macos - '
          'you can reconfigure this by running the FlutterFire CLI again.',
        );
      case TargetPlatform.windows:
        throw UnsupportedError(
          'DefaultFirebaseOptions have not been configured for windows - '
          'you can reconfigure this by running the FlutterFire CLI again.',
        );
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
    apiKey: 'AIzaSyBwmfO5j53vhSfBGk-JiNWovao8_aktOpI',
    appId: '1:515593512697:web:5c92d1dc244677bb496428',
    messagingSenderId: '515593512697',
    projectId: 'gherza-615a7',
    authDomain: 'gherza-615a7.firebaseapp.com',
    storageBucket: 'gherza-615a7.firebasestorage.app',
    measurementId: 'G-9QNYV7BCFR',
  );

  static const FirebaseOptions android = FirebaseOptions(
    apiKey: 'AIzaSyBESXcfEQPZNeV0W0WqHc1wkkS4Twp7w9A',
    appId: '1:515593512697:android:a6ff265c5428167b496428',
    messagingSenderId: '515593512697',
    projectId: 'gherza-615a7',
    storageBucket: 'gherza-615a7.firebasestorage.app',
  );

  static const FirebaseOptions ios = FirebaseOptions(
    apiKey: 'AIzaSyD8z8w417jd_57K1I5R37nT4GZLuSqkTng',
    appId: '1:515593512697:ios:ad9eb7366eb71799496428',
    messagingSenderId: '515593512697',
    projectId: 'gherza-615a7',
    storageBucket: 'gherza-615a7.firebasestorage.app',
    iosBundleId: 'com.gherza.app',
  );
}
