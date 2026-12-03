import 'package:material_ui/material_ui.dart';

import '../../../../core/theme/app_theme.dart';
import '../../domain/pin_hash.dart';

/// Four dots and a number pad. Calls [onCompleted] when 4 digits are in.
class PinPad extends StatefulWidget {
  const PinPad({
    super.key,
    required this.onCompleted,
    this.message,
    this.messageColor = AppColors.red,
    this.enabled = true,
    this.onBiometric,
  });

  final Future<void> Function(String pin) onCompleted;
  final String? message;
  final Color messageColor;
  final bool enabled;

  /// Shows a fingerprint key when not null.
  final VoidCallback? onBiometric;

  @override
  State<PinPad> createState() => _PinPadState();
}

class _PinPadState extends State<PinPad> {
  String _pin = '';

  Future<void> _press(String digit) async {
    if (!widget.enabled || _pin.length >= pinLength) return;
    setState(() => _pin += digit);
    if (_pin.length == pinLength) {
      final pin = _pin;
      await widget.onCompleted(pin);
      if (mounted) setState(() => _pin = '');
    }
  }

  void _delete() {
    if (_pin.isNotEmpty) {
      setState(() => _pin = _pin.substring(0, _pin.length - 1));
    }
  }

  @override
  Widget build(BuildContext context) {
    return Column(
      mainAxisSize: MainAxisSize.min,
      children: [
        Directionality(
          textDirection: TextDirection.ltr,
          child: Row(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              for (var i = 0; i < pinLength; i++)
                Container(
                  key: ValueKey('pin-dot-$i'),
                  margin: const EdgeInsets.symmetric(horizontal: 10),
                  width: 18,
                  height: 18,
                  decoration: BoxDecoration(
                    shape: BoxShape.circle,
                    color: i < _pin.length ? AppColors.green : null,
                    border: Border.all(
                      color: i < _pin.length
                          ? AppColors.green
                          : AppColors.textSecondary,
                      width: 2,
                    ),
                  ),
                ),
            ],
          ),
        ),
        SizedBox(
          height: 44,
          child: Center(
            child: Text(
              widget.message ?? '',
              textAlign: TextAlign.center,
              style: TextStyle(
                color: widget.messageColor,
                fontWeight: FontWeight.w700,
              ),
            ),
          ),
        ),
        Directionality(
          textDirection: TextDirection.ltr,
          child: Column(
            children: [
              for (final row in const [
                ['1', '2', '3'],
                ['4', '5', '6'],
                ['7', '8', '9'],
              ])
                Row(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [for (final d in row) _key(d)],
                ),
              Row(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  _iconKey(
                    widget.onBiometric == null ? null : Icons.fingerprint,
                    'البصمة',
                    widget.onBiometric,
                  ),
                  _key('0'),
                  _iconKey(Icons.backspace_outlined, 'حذف', _delete),
                ],
              ),
            ],
          ),
        ),
      ],
    );
  }

  Widget _key(String digit) => Padding(
    padding: const EdgeInsets.all(8),
    child: SizedBox(
      width: 76,
      height: 76,
      child: OutlinedButton(
        onPressed: widget.enabled ? () => _press(digit) : null,
        style: OutlinedButton.styleFrom(
          shape: const CircleBorder(),
          backgroundColor: AppColors.card,
          foregroundColor: AppColors.textPrimary,
          side: const BorderSide(color: AppColors.border),
          textStyle: const TextStyle(
            fontFamily: AppTheme.fontFamily,
            fontSize: 28,
            fontWeight: FontWeight.w800,
          ),
        ),
        child: Text(digit),
      ),
    ),
  );

  Widget _iconKey(IconData? icon, String label, VoidCallback? onPressed) =>
      Padding(
        padding: const EdgeInsets.all(8),
        child: SizedBox(
          width: 76,
          height: 76,
          child: icon == null
              ? null
              : Semantics(
                  button: true,
                  label: label,
                  child: IconButton(
                    onPressed: onPressed,
                    iconSize: 30,
                    color: AppColors.textSecondary,
                    icon: Icon(icon),
                  ),
                ),
        ),
      );
}
