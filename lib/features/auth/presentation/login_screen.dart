import 'package:flutter/material.dart';
import 'package:flutter_gen/gen_l10n/app_localizations.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../../common/utils/formatters.dart';
import '../application/auth_controller.dart';

class LoginScreen extends ConsumerStatefulWidget {
  const LoginScreen({super.key});
  @override
  ConsumerState<LoginScreen> createState() => _LoginScreenState();
}

class _LoginScreenState extends ConsumerState<LoginScreen> {
  final _phoneCtrl = TextEditingController();
  final _codeCtrl  = TextEditingController();

  @override
  Widget build(BuildContext context) {
    final t = AppLocalizations.of(context)!;
    final state = ref.watch(authControllerProvider);

    return Scaffold(
      appBar: AppBar(title: Text(t.login_title)),
      body: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          children: [
            TextField(
              controller: _phoneCtrl,
              keyboardType: TextInputType.phone,
              decoration: InputDecoration(labelText: t.login_phoneLabel),
            ),
            if (state is AuthCodeSent) ...[
              const SizedBox(height: 12),
              TextField(
                controller: _codeCtrl,
                keyboardType: TextInputType.number,
                decoration: const InputDecoration(labelText: 'OTP'),
              ),
            ],
            const SizedBox(height: 16),
            FilledButton(
              onPressed: () {
                final phone = normalizeArabicDigits(_phoneCtrl.text);
                if (state is AuthCodeSent) {
                  ref.read(authControllerProvider.notifier)
                     .verifyOtp(phone, normalizeArabicDigits(_codeCtrl.text));
                } else {
                  ref.read(authControllerProvider.notifier).requestOtp(phone);
                }
              },
              child: Text(state is AuthCodeSent ? 'Verify' : t.login_sendCode),
            )
          ],
        ),
      ),
    );
  }
}
