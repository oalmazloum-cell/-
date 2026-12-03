import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_core/firebase_core.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';

import 'app.dart';
import 'features/quick_voice/data/channel_quick_voice_service.dart';
import 'features/quick_voice/presentation/lock_voice_app.dart';
import 'firebase_options.dart';

Future<void> main() async {
  await _initFirebase();
  runApp(const ProviderScope(child: HisabiApp()));
  // Bring back the microphone notification if it is enabled.
  ChannelQuickVoiceService().refresh();
}

/// Entry point of the record-only screen opened from the notification
/// (LockVoiceActivity), possibly over the lock screen.
@pragma('vm:entry-point')
Future<void> lockVoiceMain() async {
  await _initFirebase();
  runApp(const ProviderScope(child: LockVoiceApp()));
}

Future<void> _initFirebase() async {
  WidgetsFlutterBinding.ensureInitialized();
  await Firebase.initializeApp(options: DefaultFirebaseOptions.currentPlatform);

  // Keep everything on the device so the app works fully offline and
  // syncs when the internet comes back.
  try {
    FirebaseFirestore.instance.settings = const Settings(
      persistenceEnabled: true,
      cacheSizeBytes: Settings.CACHE_SIZE_UNLIMITED,
    );
  } on Object {
    // Already started by the other screen in the same process.
  }
}
