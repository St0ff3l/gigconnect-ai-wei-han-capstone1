import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:go_router/go_router.dart';

import '../../../core/auth/auth_failure.dart';
import '../../../core/auth/auth_repository.dart';
import '../../../core/auth/session_cubit.dart';
import '../../../core/router/routes.dart';
import '../../../core/theme/app_theme.dart';
import '../../../core/theme/tokens.g.dart';
import '../../../core/widgets/gc_button.dart';
import '../../../core/widgets/gc_error_card.dart';
import '../../../core/widgets/gc_header_scaffold.dart';
import '../../../core/widgets/gc_text_field.dart';
import '../auth_form_cubit.dart';
import '../validators.dart';

/// Design screens 30 and 30b (FR-02). "Email" rather than "University email",
/// because posters log in here too (leader decision, 16 Nov 2026).
class LogInPage extends StatefulWidget {
  const LogInPage({super.key, this.passwordChanged = false});

  /// Shows a confirmation after a password reset.
  final bool passwordChanged;

  @override
  State<LogInPage> createState() => _LogInPageState();
}

class _LogInPageState extends State<LogInPage> {
  final _form = GlobalKey<FormState>();
  final _email = TextEditingController();
  final _password = TextEditingController();

  @override
  void dispose() {
    _email.dispose();
    _password.dispose();
    super.dispose();
  }

  Future<void> _submit(AuthFormCubit cubit) async {
    if (!_form.currentState!.validate()) return;
    final repository = context.read<AuthRepository>();
    final session = context.read<SessionCubit>();
    final user = await cubit.run(
      () =>
          repository.logIn(email: _email.text.trim(), password: _password.text),
    );
    if (user != null) session.signedIn(user);
  }

  /// Screen 30b's message, with the attempts left before the 15-minute lock.
  static String _message(AuthFailure failure) {
    final left = failure.attemptsLeft;
    if (failure.code != 'INVALID_CREDENTIALS' || left == null) {
      return failure.message;
    }
    final attempts = left == 1 ? '1 attempt' : '$left attempts';
    return 'Email or password is incorrect. You have $attempts left before a 15-minute lock.';
  }

  @override
  Widget build(BuildContext context) {
    return BlocProvider(
      create: (_) => AuthFormCubit(),
      child: BlocBuilder<AuthFormCubit, AuthFormState>(
        builder: (context, state) {
          final failure = state.failure;
          return GcHeaderScaffold(
            title: 'Log in',
            subtitle: 'Log in to continue.',
            child: Form(
              key: _form,
              child: AutofillGroup(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: [
                    if (widget.passwordChanged && failure == null) ...[
                      const _SuccessCard(
                        message:
                            'Password changed. Log in with your new password.',
                      ),
                      const SizedBox(height: GcSpace.s16),
                    ],
                    if (failure != null) ...[
                      GcErrorCard(message: _message(failure)),
                      const SizedBox(height: GcSpace.s16),
                    ],
                    GcTextField(
                      label: 'Email',
                      controller: _email,
                      validator: Validators.email,
                      keyboardType: TextInputType.emailAddress,
                      textInputAction: TextInputAction.next,
                      autofillHints: const [
                        AutofillHints.email,
                        AutofillHints.username,
                      ],
                    ),
                    const SizedBox(height: GcSpace.s16),
                    GcTextField(
                      label: 'Password',
                      controller: _password,
                      validator: (v) =>
                          (v ?? '').isEmpty ? 'Enter your password.' : null,
                      obscure: true,
                      autofillHints: const [AutofillHints.password],
                      onSubmitted: (_) =>
                          _submit(context.read<AuthFormCubit>()),
                    ),
                    Align(
                      alignment: Alignment.centerRight,
                      child: TextButton(
                        onPressed: () => context.push(Routes.forgotPassword),
                        child: Text(
                          'Forgot password?',
                          style: context.text.button.copyWith(
                            color: GcColors.link,
                          ),
                        ),
                      ),
                    ),
                    const SizedBox(height: GcSpace.s24),
                    GcButton(
                      label: 'Log in',
                      busy: state.busy,
                      onPressed: () => _submit(context.read<AuthFormCubit>()),
                    ),
                    const SizedBox(height: GcSpace.s12),
                    GcButton(
                      label: 'New here? Create an account',
                      variant: GcButtonVariant.tertiary,
                      onPressed: () => context.go(Routes.accountType),
                    ),
                  ],
                ),
              ),
            ),
          );
        },
      ),
    );
  }
}

class _SuccessCard extends StatelessWidget {
  const _SuccessCard({required this.message});
  final String message;

  @override
  Widget build(BuildContext context) {
    return Semantics(
      liveRegion: true,
      child: Container(
        padding: const EdgeInsets.all(GcSpace.s16),
        decoration: BoxDecoration(
          color: GcColors.successSoft,
          borderRadius: BorderRadius.circular(GcRadius.r20),
        ),
        child: Row(
          children: [
            const Icon(Icons.check_circle_outline, color: GcColors.successText),
            const SizedBox(width: GcSpace.s12),
            Expanded(
              child: Text(
                message,
                style: context.text.bodySm.copyWith(
                  color: GcColors.successText,
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
