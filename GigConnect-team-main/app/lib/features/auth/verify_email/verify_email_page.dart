import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import '../../../core/auth/auth_failure.dart';
import '../../../core/auth/auth_repository.dart';
import '../../../core/auth/session_cubit.dart';
import '../../../core/theme/tokens.g.dart';
import '../../../core/widgets/gc_button.dart';
import '../../../core/widgets/gc_error_card.dart';
import '../../../core/widgets/gc_header_scaffold.dart';
import '../../../core/widgets/gc_text_field.dart';
import '../auth_form_cubit.dart';
import '../resend_code_button.dart';
import '../validators.dart';

/// FR-02: the student enters the 6-digit code sent to the university email.
/// Not in the Figma file; built from the brand (leader decision, 16 Nov 2026).
class VerifyEmailPage extends StatefulWidget {
  const VerifyEmailPage({super.key});

  @override
  State<VerifyEmailPage> createState() => _VerifyEmailPageState();
}

class _VerifyEmailPageState extends State<VerifyEmailPage> {
  final _form = GlobalKey<FormState>();
  final _code = TextEditingController();

  @override
  void dispose() {
    _code.dispose();
    super.dispose();
  }

  Future<void> _submit(AuthFormCubit cubit) async {
    if (!_form.currentState!.validate()) return;
    final repository = context.read<AuthRepository>();
    final session = context.read<SessionCubit>();
    final user = await cubit.run(
      () => repository.verifyEmail(_code.text.trim()),
    );
    if (user != null) session.signedIn(user);
  }

  Future<int> _resend(AuthFormCubit cubit) async {
    final repository = context.read<AuthRepository>();
    try {
      await repository.resendEmailCode();
      cubit.clearFailure();
      return 60;
    } on AuthFailure catch (f) {
      return f.retryAfterSeconds ?? 0;
    }
  }

  @override
  Widget build(BuildContext context) {
    final session = context.watch<SessionCubit>().state;
    final email = session is SignedIn ? session.user.email : 'your email';
    return BlocProvider(
      create: (_) => AuthFormCubit(),
      child: BlocBuilder<AuthFormCubit, AuthFormState>(
        builder: (context, state) {
          final failure = state.failure;
          final codeError = switch (failure?.code) {
            'INVALID_CODE' || 'CODE_EXPIRED' => failure!.message,
            _ => null,
          };
          return GcHeaderScaffold(
            title: 'Confirm your email',
            subtitle:
                'We sent a 6-digit code to $email. It expires in 10 minutes.',
            progress: 1,
            // Leaving this screen signs out; logging in again brings the student back here.
            onBack: () => context.read<SessionCubit>().logOut(),
            child: Form(
              key: _form,
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  if (failure != null && codeError == null) ...[
                    GcErrorCard(message: failure.message),
                    const SizedBox(height: GcSpace.s16),
                  ],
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
                    onSubmitted: (_) => _submit(context.read<AuthFormCubit>()),
                  ),
                  const SizedBox(height: GcSpace.s24),
                  GcButton(
                    label: 'Confirm',
                    busy: state.busy,
                    onPressed: () => _submit(context.read<AuthFormCubit>()),
                  ),
                  const SizedBox(height: GcSpace.s8),
                  ResendCodeButton(
                    onResend: () => _resend(context.read<AuthFormCubit>()),
                  ),
                ],
              ),
            ),
          );
        },
      ),
    );
  }
}
