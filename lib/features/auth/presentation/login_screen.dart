import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';

import '../../../core/theme/app_theme.dart';
import '../../../core/widgets/app_logo.dart';
import '../../../core/widgets/labeled_field.dart';
import '../application/auth_providers.dart';
import '../data/auth_repository.dart';

/// Owner sign-in. First time, the owner creates the account here.
class LoginScreen extends ConsumerStatefulWidget {
  const LoginScreen({super.key});

  @override
  ConsumerState<LoginScreen> createState() => _LoginScreenState();
}

class _LoginScreenState extends ConsumerState<LoginScreen> {
  final _formKey = GlobalKey<FormState>();
  final _email = TextEditingController();
  final _password = TextEditingController();
  final _confirm = TextEditingController();
  bool _signUp = false;
  bool _busy = false;
  bool _hidden = true;
  String? _error;

  @override
  void dispose() {
    _email.dispose();
    _password.dispose();
    _confirm.dispose();
    super.dispose();
  }

  Future<void> _submit() async {
    if (!_formKey.currentState!.validate()) return;
    setState(() {
      _busy = true;
      _error = null;
    });
    final auth = ref.read(authRepositoryProvider);
    try {
      if (_signUp) {
        await auth.signUp(email: _email.text, password: _password.text);
      } else {
        await auth.signIn(email: _email.text, password: _password.text);
      }
    } on AuthFailure catch (e) {
      if (mounted) setState(() => _error = e.message);
    } finally {
      if (mounted) setState(() => _busy = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    final textTheme = Theme.of(context).textTheme;
    return Scaffold(
      body: SafeArea(
        child: Form(
          key: _formKey,
          child: ListView(
            padding: const EdgeInsets.fromLTRB(22, 48, 22, 24),
            children: [
              const Center(child: AppLogo(size: 84)),
              const SizedBox(height: 16),
              Text(
                'حسابي',
                textAlign: TextAlign.center,
                style: textTheme.headlineMedium,
              ),
              Text(
                'محلات السلام',
                textAlign: TextAlign.center,
                style: textTheme.bodySmall,
              ),
              const SizedBox(height: 32),
              Text(
                _signUp ? 'إنشاء حساب صاحب المحل' : 'تسجيل الدخول',
                style: textTheme.titleLarge,
              ),
              const SizedBox(height: 16),
              LabeledField(
                label: 'البريد الإلكتروني',
                child: TextFormField(
                  controller: _email,
                  keyboardType: TextInputType.emailAddress,
                  textDirection: TextDirection.ltr,
                  autofillHints: const [AutofillHints.email],
                  validator: (v) => (v == null || !v.contains('@'))
                      ? 'اكتب بريداً صحيحاً'
                      : null,
                ),
              ),
              LabeledField(
                label: 'كلمة السر',
                child: TextFormField(
                  controller: _password,
                  obscureText: _hidden,
                  textDirection: TextDirection.ltr,
                  decoration: InputDecoration(
                    suffixIcon: IconButton(
                      tooltip: _hidden ? 'إظهار' : 'إخفاء',
                      onPressed: () => setState(() => _hidden = !_hidden),
                      icon: Icon(
                        _hidden
                            ? Icons.visibility_outlined
                            : Icons.visibility_off_outlined,
                      ),
                    ),
                  ),
                  validator: (v) => (v == null || v.length < 6)
                      ? 'كلمة السر 6 أحرف على الأقل'
                      : null,
                ),
              ),
              if (_signUp)
                LabeledField(
                  label: 'تأكيد كلمة السر',
                  child: TextFormField(
                    controller: _confirm,
                    obscureText: _hidden,
                    textDirection: TextDirection.ltr,
                    validator: (v) =>
                        v != _password.text ? 'كلمتا السر غير متطابقتين' : null,
                  ),
                ),
              if (_error != null)
                Padding(
                  padding: const EdgeInsets.only(bottom: 16),
                  child: Text(
                    _error!,
                    style: const TextStyle(
                      color: AppColors.red,
                      fontWeight: FontWeight.w700,
                    ),
                  ),
                ),
              FilledButton(
                onPressed: _busy ? null : _submit,
                child: _busy
                    ? const SizedBox(
                        width: 22,
                        height: 22,
                        child: CircularProgressIndicator(strokeWidth: 2.5),
                      )
                    : Text(_signUp ? 'إنشاء الحساب' : 'دخول'),
              ),
              const SizedBox(height: 12),
              TextButton(
                onPressed: _busy
                    ? null
                    : () => setState(() {
                        _signUp = !_signUp;
                        _error = null;
                      }),
                style: TextButton.styleFrom(
                  foregroundColor: AppColors.green,
                  minimumSize: const Size(kMinTapSize, kMinTapSize),
                ),
                child: Text(
                  _signUp
                      ? 'عندي حساب، أريد الدخول'
                      : 'أول مرة؟ أنشئ حساب صاحب المحل',
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
