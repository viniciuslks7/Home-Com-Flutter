import 'package:firebase_core/firebase_core.dart' show FirebaseOptions;
import 'package:flutter/foundation.dart'
    show defaultTargetPlatform, kIsWeb, TargetPlatform;

class DefaultFirebaseOptions {
  DefaultFirebaseOptions._();

  static FirebaseOptions get currentPlatform {
    if (kIsWeb) {
      return web;
    }
    switch (defaultTargetPlatform) {
      case TargetPlatform.android:
      case TargetPlatform.iOS:
      case TargetPlatform.macOS:
      case TargetPlatform.windows:
      case TargetPlatform.linux:
        throw UnsupportedError(
          'FirebaseOptions nao configurado para esta plataforma. '
          'Execute flutterfire configure para gerar as configuracoes nativas.',
        );
      case TargetPlatform.fuchsia:
        throw UnsupportedError('FirebaseOptions nao suportado para fuchsia.');
    }
  }

  static const FirebaseOptions web = FirebaseOptions(
    apiKey: 'AIzaSyB6m6E4b1Nx8qjJ-o5-LB8fLYE47cNdQlg',
    appId: '1:179675113530:web:163090c5a94baeb5f2ed03',
    messagingSenderId: '179675113530',
    projectId: 'flutter-boer',
    authDomain: 'flutter-boer.firebaseapp.com',
    storageBucket: 'flutter-boer.appspot.com',
  );
}
