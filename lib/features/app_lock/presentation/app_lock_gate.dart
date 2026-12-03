import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';

import '../../../core/theme/app_theme.dart';
import '../application/app_lock_controller.dart';
import 'lock_screen.dart';

/// Shows [child] (the whole app) only when it is unlocked. Locks again
/// after the app was in the background for a while.
class AppLockGate extends ConsumerStatefulWidget {
  const AppLockGate({super.key, required this.child});

  final Widget child;

  @override
  ConsumerState<AppLockGate> createState() => _AppLockGateState();
}

class _AppLockGateState extends ConsumerState<AppLockGate> {
  late final AppLifecycleListener _lifecycle;

  @override
  void initState() {
    super.initState();
    _lifecycle = AppLifecycleListener(
      onHide: () => ref.read(appLockProvider.notifier).onBackground(),
      onShow: () => ref.read(appLockProvider.notifier).onForeground(),
    );
  }

  @override
  void dispose() {
    _lifecycle.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final lock = ref.watch(appLockProvider);
    final locked = switch (lock) {
      AsyncData(:final value) => value.locked,
      AsyncError() => false, // Never lock the owner out on a storage error.
      _ => true, // Still loading: show nothing of the app yet.
    };
    return Stack(
      children: [
        Offstage(
          offstage: locked,
          child: TickerMode(enabled: !locked, child: widget.child),
        ),
        if (lock is AsyncData<AppLockState> && locked) const LockScreen(),
        if (lock.isLoading && !lock.hasValue)
          const ColoredBox(
            color: AppColors.background,
            child: SizedBox.expand(),
          ),
      ],
    );
  }
}
