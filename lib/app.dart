import 'package:material_ui/material_ui.dart';

import 'core/navigation/app_routes.dart';
import 'core/theme/app_theme.dart';
import 'features/app_lock/presentation/app_lock_gate.dart';
import 'features/auth/presentation/auth_gate.dart';

/// Root widget: Arabic locale, forced RTL, dark brand theme.
class HisabiApp extends StatelessWidget {
  const HisabiApp({super.key});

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
      builder: (context, child) => Directionality(
        textDirection: TextDirection.rtl,
        child: AppLockGate(child: child!),
      ),
      home: const AuthGate(),
      routes: AppRoutes.table,
    );
  }
}
