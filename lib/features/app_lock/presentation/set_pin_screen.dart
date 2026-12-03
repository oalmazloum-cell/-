import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';

import '../../../core/theme/app_theme.dart';
import '../application/app_lock_controller.dart';
import 'widgets/pin_pad.dart';

/// Choose a 4-digit PIN (typed twice). Pops `true` when saved.
class SetPinScreen extends ConsumerStatefulWidget {
  const SetPinScreen({super.key});

  @override
  ConsumerState<SetPinScreen> createState() => _SetPinScreenState();
}

class _SetPinScreenState extends ConsumerState<SetPinScreen> {
  String? _first;
  String? _message;

  Future<void> _entered(String pin) async {
    if (_first == null) {
      setState(() {
        _first = pin;
        _message = null;
      });
      return;
    }
    if (pin != _first) {
      setState(() {
        _first = null;
        _message = 'الرمزان غير متطابقين، أعد المحاولة';
      });
      return;
    }
    final navigator = Navigator.of(context);
    await ref.read(appLockProvider.notifier).setPin(pin);
    navigator.pop(true);
  }

  @override
  Widget build(BuildContext context) {
    final textTheme = Theme.of(context).textTheme;
    return Scaffold(
      appBar: AppBar(title: const Text('رمز القفل')),
      body: Center(
        child: SingleChildScrollView(
          padding: const EdgeInsets.all(24),
          child: Column(
            children: [
              const Icon(
                Icons.lock_outline_rounded,
                size: 48,
                color: AppColors.green,
              ),
              const SizedBox(height: 12),
              Text(
                _first == null ? 'اختر رمزاً من 4 أرقام' : 'أعد كتابة الرمز',
                style: textTheme.titleLarge,
              ),
              const SizedBox(height: 20),
              PinPad(
                key: ValueKey(_first == null),
                message: _message,
                onCompleted: _entered,
              ),
            ],
          ),
        ),
      ),
    );
  }
}
