
import 'package:firebase_core/firebase_core.dart' show FirebaseOptions;
import 'package:flutter/foundation.dart'
    show defaultTargetPlatform, kIsWeb, TargetPlatform;
class DefaultFirebaseOptions {
  static FirebaseOptions get currentPlatform {
    if (kIsWeb) {
      throw UnsupportedError(
        'DefaultFirebaseOptions have not been configured for web - '
        'you can reconfigure this by running the FlutterFire CLI again.',
      );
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

  static const FirebaseOptions android = FirebaseOptions(
    apiKey: 'AIzaSyBB4FYL_mBZUGKTWGnnN87Ys3e75gkruxo',
    appId: '1:163822700879:android:d59052129b96a84fa2dd3a',
    messagingSenderId: '163822700879',
    projectId: 'gkdanentang-e6d95',
    storageBucket: 'gkdanentang-e6d95.firebasestorage.app',
  );

  static const FirebaseOptions ios = FirebaseOptions(
    apiKey: 'AIzaSyBuCvJn6wUn66FdYEdNKbakYVXQyFBX4FY',
    appId: '1:163822700879:ios:18f1262ad1d4b6e6a2dd3a',
    messagingSenderId: '163822700879',
    projectId: 'gkdanentang-e6d95',
    storageBucket: 'gkdanentang-e6d95.firebasestorage.app',
    iosBundleId: 'com.example.gkDanentang',
  );

}