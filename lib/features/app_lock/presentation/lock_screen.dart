import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';

import '../../../core/theme/app_theme.dart';
import '../../../core/widgets/app_logo.dart';
import '../application/app_lock_controller.dart';
import 'widgets/pin_pad.dart';

/// Covers the app until the right PIN (or fingerprint) is given.
class LockScreen extends ConsumerStatefulWidget {
  const LockScreen({super.key});

  @override
  ConsumerState<LockScreen> createState() => _LockScreenState();
}

class _LockScreenState extends ConsumerState<LockScreen> {
  String? _message;
  bool _showHelp = false;

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) => _biometric());
  }

  Future<void> _biometric() async {
    final s = ref.read(appLockProvider).value;
    if (s != null && s.canUseBiometric) {
      await ref.read(appLockProvider.notifier).unlockWithBiometric();
    }
  }

  Future<void> _check(String pin) async {
    final notifier = ref.read(appLockProvider.notifier);
    final ok = await notifier.unlockWithPin(pin);
    if (ok || !mounted) return;
    final s = ref.read(appLockProvider).value;
    final blocked = s?.blockedUntil != null;
    setState(
      () => _message = blocked
          ? 'محاولات كثيرة خاطئة. انتظر ${pinLockout.inSeconds} ثانية.'
          : 'الرمز غير صحيح',
    );
  }

  @override
  Widget build(BuildContext context) {
    final s = ref.watch(appLockProvider).value;
    final textTheme = Theme.of(context).textTheme;
    return Material(
      color: AppColors.background,
      child: SafeArea(
        child: Center(
          child: SingleChildScrollView(
            padding: const EdgeInsets.all(24),
            child: Column(
              children: [
                const AppLogo(size: 64),
                const SizedBox(height: 14),
                Text('حسابي مقفل', style: textTheme.headlineMedium),
                const SizedBox(height: 4),
                Text('أدخل الرمز لفتح التطبيق', style: textTheme.bodySmall),
                const SizedBox(height: 22),
                PinPad(
                  message: _message,
                  onCompleted: _check,
                  onBiometric: (s?.canUseBiometric ?? false)
                      ? _biometric
                      : null,
                ),
                const SizedBox(height: 8),
                TextButton(
                  onPressed: () => setState(() => _showHelp = !_showHelp),
                  style: TextButton.styleFrom(
                    minimumSize: const Size(kMinTapSize, kMinTapSize),
                    foregroundColor: AppColors.textSecondary,
                  ),
                  child: const Text('نسيت الرمز؟'),
                ),
                if (_showHelp)
                  Text(
                    'من إعدادات الجوال: التطبيقات » حسابي » التخزين » '
                    'مسح البيانات، ثم افتح التطبيق وسجّل الدخول بإيميل '
                    'المحل وكلمة السر. حسابات الزبائن محفوظة على الإنترنت '
                    'ولن تضيع.',
                    textAlign: TextAlign.center,
                    style: textTheme.bodySmall?.copyWith(height: 1.6),
                  ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
