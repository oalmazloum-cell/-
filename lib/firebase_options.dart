// Firebase settings for the "hisabi-alsalam" project.
// Generated from the project's Android app config (same as FlutterFire).
// These values are not secret: they identify the project, while access is
// controlled by the Firestore security rules.
import 'package:firebase_core/firebase_core.dart';
import 'package:flutter/foundation.dart';

abstract final class DefaultFirebaseOptions {
  static FirebaseOptions get currentPlatform {
    if (!kIsWeb && defaultTargetPlatform == TargetPlatform.android) {
      return android;
    }
    throw UnsupportedError(
      'Firebase is configured for Android only. Run "flutterfire configure" '
      'to add iOS.',
    );
  }

  static const FirebaseOptions android = FirebaseOptions(
    apiKey: 'AIzaSyB6dqBoFLlgbIgGtPhc2T_991R4U_ChL-M',
    appId: '1:617369435515:android:5da3ffd52a653f228451de',
    messagingSenderId: '617369435515',
    projectId: 'hisabi-alsalam',
    storageBucket: 'hisabi-alsalam.firebasestorage.app',
  );
}
