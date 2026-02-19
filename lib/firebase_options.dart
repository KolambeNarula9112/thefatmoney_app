import 'package:firebase_core/firebase_core.dart' show FirebaseOptions;
import 'package:flutter/foundation.dart'
    show defaultTargetPlatform, kIsWeb, TargetPlatform;

class DefaultFirebaseOptions {
  static FirebaseOptions get currentPlatform {
    if (kIsWeb) {
      throw UnsupportedError(
        'DefaultFirebaseOptions have not been configured for web.',
      );
    }
    switch (defaultTargetPlatform) {
      case TargetPlatform.android:
        return android;
      case TargetPlatform.iOS:
        return ios;
      default:
        throw UnsupportedError(
          'DefaultFirebaseOptions are not supported for this platform.',
        );
    }
  }

  // ANDROID OPTIONS
  static const FirebaseOptions android = FirebaseOptions(
    apiKey: 'AIzaSyBAAO6YnPNLA2NVSFbGTVIGdpMGWcI0wig',
    appId: '1:529375250234:android:b1c59ed4a6ec7bb9fcb203',
    messagingSenderId: '529375250234',
    projectId: 'fat-money-application',
    storageBucket: 'fat-money-application.firebasestorage.app',
  );

  // IOS OPTIONS
  static const FirebaseOptions ios = FirebaseOptions(
    apiKey: 'AIzaSyDpjJWnkT1AC6-yq_RQjUczoTcAXrKiO4w',
    appId: '1:529375250234:ios:8ad7fca2395e18fbfcb203',
    messagingSenderId: '529375250234',
    projectId: 'fat-money-application',
    storageBucket: 'fat-money-application.firebasestorage.app',
    iosClientId:
        '529375250234-fcrgl8om1sdtdj35athfpi2676mbdb5n.apps.googleusercontent.com',
    iosBundleId: 'com.thefatmoney.app',
  );
}
