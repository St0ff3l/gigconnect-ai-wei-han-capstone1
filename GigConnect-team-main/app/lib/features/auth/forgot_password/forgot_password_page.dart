import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:go_router/go_router.dart';

import '../../../core/auth/auth_failure.dart';
import '../../../core/auth/auth_repository.dart';
import '../../../core/router/routes.dart';
import '../../../core/theme/tokens.g.dart';
import '../../../core/widgets/gc_button.dart';
import '../../../core/widgets/gc_error_card.dart';
import '../../../core/widgets/gc_header_scaffold.dart';
import '../../../core/widgets/gc_text_field.dart';
import '../auth_form_cubit.dart';
import '../resend_code_button.dart';
import '../validators.dart';

/// Forgot password: email → 6-digit code + new password. Not in the Figma file;
/// built from the brand (leader decision, 16 Nov 2026).
class ForgotPasswordPage extends StatefulWidget {
  const ForgotPasswordPage({super.key});

  @override
  State<ForgotPasswordPage> createState() => _ForgotPasswordPageState();
}

class _ForgotPasswordPageState extends State<ForgotPasswordPage> {
  final _emailForm = GlobalKey<FormState>();
  final _resetForm = GlobalKey<FormState>();
  final _email = TextEditingController();
  final _code = TextEditingController();
  final _password = TextEditingController();
  bool _codeSent = false;

  @override
  void dispose() {
    for (final c in [_email, _code, _password]) {
      c.dispose();
    }
    super.dispose();
  }

  Future<void> _sendCode(AuthFormCubit cubit) async {
    if (!_emailForm.currentState!.validate()) return;
    final repository = context.read<AuthRepository>();
    final sent = await cubit.run(() async {
      await repository.forgotPassword(_email.text.trim());
      return true;
    });
    if (sent == true) setState(() => _codeSent = true);
  }

  Future<void> _reset(AuthFormCubit cubit) async {
    if (!_resetForm.currentState!.validate()) return;
    final repository = context.read<AuthRepository>();
    final done = await cubit.run(() async {
      await repository.resetPassword(
        email: _email.text.trim(),
        code: _code.text.trim(),
        newPassword: _password.text,
      );
      return true;
    });
    if (done == true && mounted) context.go('${Routes.logIn}?reset=1');
  }

  @override
  Widget build(BuildContext context) {
    return BlocProvider(
      create: (_) => AuthFormCubit(),
      child: BlocBuilder<AuthFormCubit, AuthFormState>(
        builder: (context, state) {
          final cubit = context.read<AuthFormCubit>();
          final failure = state.failure;
          final codeError = switch (failure?.code) {
            'INVALID_CODE' || 'CODE_EXPIRED' => failure!.message,
            _ => null,
          };
          return GcHeaderScaffold(
            title: 'Reset your password',
            subtitle: _codeSent
                ? 'If ${_email.text.trim()} has an account, we sent it a 6-digit code. It expires in 10 minutes.'
                : "Enter your account's email and we'll send you a code.",
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                if (failure != null && codeError == null) ...[
                  GcErrorCard(message: failure.message),
                  const SizedBox(height: GcSpace.s16),
                ],
                if (!_codeSent)
                  Form(
                    key: _emailForm,
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.stretch,
                      children: [
                        GcTextField(
                          label: 'Email',
                          controller: _email,
                          validator: Validators.email,
                          keyboardType: TextInputType.emailAddress,
                          autofillHints: const [AutofillHints.email],
                          onSubmitted: (_) => _sendCode(cubit),
                        ),
                        const SizedBox(height: GcSpace.s24),
                        GcButton(
                          label: 'Send code',
                          busy: state.busy,
                          onPressed: () => _sendCode(cubit),
                        ),
                      ],
                    ),
                  )
                else
                  Form(
                    key: _resetForm,
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.stretch,
                      children: [
                        GcTextField(
                          label: 'Code',
                          controller: _code,
                          hint: '6 digits',
                          validator: Validators.code,
                          errorText: codeError,
                          keyboardType: TextInputType.number,
                          autofillHints: const [AutofillHints.oneTimeCode],
                          inputFormatters: [
                            FilteringTextInputFormatter.digitsOnly,
                            LengthLimitingTextInputFormatter(6),
                          ],
                        ),
                        const SizedBox(height: GcSpace.s16),
                        GcTextField(
                          label: 'New password',
                          controller: _password,
                          helper: 'At least 8 characters',
                          validator: Validators.password,
                          obscure: true,
                          autofillHints: const [AutofillHints.newPassword],
                        ),
                        const SizedBox(height: GcSpace.s24),
                        GcButton(
                          label: 'Reset password',
                          busy: state.busy,
                          onPressed: () => _reset(cubit),
                        ),
                        const SizedBox(height: GcSpace.s8),
                        ResendCodeButton(
                          onResend: () async {
                            try {
                              await context
                                  .read<AuthRepository>()
                                  .forgotPassword(_email.text.trim());
                            } on AuthFailure catch (f) {
                              return f.retryAfterSeconds ?? 0;
                            }
                            return 60;
                          },
                        ),
                      ],
                    ),
                  ),
              ],
            ),
          );
        },
      ),
    );
  }
}
