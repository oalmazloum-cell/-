import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';

import '../../../core/widgets/app_logo.dart';
import '../../shell/presentation/main_shell.dart';
import '../../shop/application/shop_providers.dart';
import '../application/auth_providers.dart';
import 'login_screen.dart';

/// Shows the login screen until the owner is signed in, then the app.
class AuthGate extends ConsumerWidget {
  const AuthGate({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final auth = ref.watch(authStateProvider);
    return auth.when(
      loading: () => const _Splash(),
      error: (_, _) => const LoginScreen(),
      data: (uid) {
        if (uid == null) return const LoginScreen();
        // Make sure the shop document exists (works offline too).
        ref.watch(shopSetupProvider);
        return const MainShell();
      },
    );
  }
}

class _Splash extends StatelessWidget {
  const _Splash();

  @override
  Widget build(BuildContext context) =>
      const Scaffold(body: Center(child: AppLogo(size: 84)));
}
