import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';

import '../../../core/theme/app_theme.dart';
import '../../../core/widgets/empty_state.dart';
import '../../auth/application/auth_providers.dart';
import '../application/quick_voice_providers.dart';
import 'lock_voice_screen.dart';

/// The whole app when opened from the notification: only the record
/// screen, nothing else of the shop's data.
class LockVoiceApp extends StatelessWidget {
  const LockVoiceApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'حسابي',
      debugShowCheckedModeBanner: false,
      theme: AppTheme.dark(),
      themeMode: ThemeMode.dark,
      locale: const Locale('ar'),
      supportedLocales: const [Locale('ar')],
      localizationsDelegates: GlobalMaterialLocalizations.delegates,
      builder: (context, child) =>
          Directionality(textDirection: TextDirection.rtl, child: child!),
      home: const _LockVoiceGate(),
    );
  }
}

class _LockVoiceGate extends ConsumerWidget {
  const _LockVoiceGate();

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final auth = ref.watch(authStateProvider);
    return switch (auth) {
      AsyncData(value: final uid?) when uid.isNotEmpty =>
        const LockVoiceScreen(),
      AsyncData() || AsyncError() => Scaffold(
        appBar: AppBar(
          automaticallyImplyLeading: false,
          leading: IconButton(
            tooltip: 'إغلاق',
            onPressed: ref.read(quickVoiceServiceProvider).close,
            icon: const Icon(Icons.close_rounded),
          ),
        ),
        body: const EmptyState(
          icon: Icons.lock_outline_rounded,
          title: 'سجّل الدخول أولاً',
          subtitle: 'افتح تطبيق حسابي وسجّل الدخول، ثم استخدم زر الميكروفون.',
        ),
      ),
      _ => const Scaffold(
        body: Center(child: CircularProgressIndicator(color: AppColors.orange)),
      ),
    };
  }
}
