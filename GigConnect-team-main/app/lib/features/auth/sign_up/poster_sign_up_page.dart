import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:go_router/go_router.dart';

import '../../../api/generated/gig_connect_api.dart';
import '../../../core/auth/auth_repository.dart';
import '../../../core/auth/session_cubit.dart';
import '../../../core/router/routes.dart';
import '../../../core/theme/tokens.g.dart';
import '../../../core/widgets/gc_button.dart';
import '../../../core/widgets/gc_checkbox.dart';
import '../../../core/widgets/gc_error_card.dart';
import '../../../core/widgets/gc_header_scaffold.dart';
import '../../../core/widgets/gc_text_field.dart';
import '../auth_form_cubit.dart';
import '../validators.dart';

/// Design screen 18 (FR-01). A business name makes the account a business poster.
class PosterSignUpPage extends StatefulWidget {
  const PosterSignUpPage({super.key});

  @override
  State<PosterSignUpPage> createState() => _PosterSignUpPageState();
}

class _PosterSignUpPageState extends State<PosterSignUpPage> {
  final _form = GlobalKey<FormState>();
  final _name = TextEditingController();
  final _email = TextEditingController();
  final _phone = TextEditingController();
  final _business = TextEditingController();
  final _password = TextEditingController();
  bool _terms = false;
  bool _showTermsError = false;

  @override
  void dispose() {
    for (final c in [_name, _email, _phone, _business, _password]) {
      c.dispose();
    }
    super.dispose();
  }

  Future<void> _submit(AuthFormCubit cubit) async {
    setState(() => _showTermsError = !_terms);
    if (!_form.currentState!.validate() || !_terms) return;
    final repository = context.read<AuthRepository>();
    final session = context.read<SessionCubit>();
    final router = GoRouter.of(context);
    final business = _business.text.trim();
    final user = await cubit.run(
      () => repository.signUpPoster(
        PosterSignUpDto(
          fullName: _name.text.trim(),
          email: _email.text.trim(),
          phone: _phone.text,
          password: _password.text,
          acceptedTerms: true,
          businessName: business.isEmpty ? null : business,
        ),
      ),
    );
    if (user == null) return;
    session.signedIn(user);
    // The next step is verification (screen 19). This screen was pushed, so the router's
    // redirect sees the screen under it and would send the new poster home.
    router.go(Routes.verification);
  }

  @override
  Widget build(BuildContext context) {
    return BlocProvider(
      create: (_) => AuthFormCubit(),
      child: BlocBuilder<AuthFormCubit, AuthFormState>(
        builder: (context, state) {
          final failure = state.failure;
          final emailError = failure?.code == 'EMAIL_TAKEN'
              ? failure!.message
              : null;
          return GcHeaderScaffold(
            title: 'Create your account',
            child: Form(
              key: _form,
              child: AutofillGroup(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: [
                    if (failure != null && emailError == null) ...[
                      GcErrorCard(message: failure.message),
                      const SizedBox(height: GcSpace.s16),
                    ],
                    GcTextField(
                      label: 'Full name',
                      controller: _name,
                      validator: Validators.fullName,
                      textInputAction: TextInputAction.next,
                      autofillHints: const [AutofillHints.name],
                    ),
                    const SizedBox(height: GcSpace.s16),
                    GcTextField(
                      label: 'Email',
                      controller: _email,
                      validator: Validators.email,
                      errorText: emailError,
                      keyboardType: TextInputType.emailAddress,
                      textInputAction: TextInputAction.next,
                      autofillHints: const [AutofillHints.email],
                    ),
                    const SizedBox(height: GcSpace.s16),
                    GcTextField(
                      label: 'Phone',
                      controller: _phone,
                      hint: '+60 12 345 6789',
                      validator: Validators.phone,
                      keyboardType: TextInputType.phone,
                      textInputAction: TextInputAction.next,
                      autofillHints: const [AutofillHints.telephoneNumber],
                    ),
                    const SizedBox(height: GcSpace.s16),
                    GcTextField(
                      label: 'Business name (optional)',
                      controller: _business,
                      textInputAction: TextInputAction.next,
                      autofillHints: const [AutofillHints.organizationName],
                    ),
                    const SizedBox(height: GcSpace.s16),
                    GcTextField(
                      label: 'Password',
                      controller: _password,
                      helper: 'At least 8 characters',
                      validator: Validators.password,
                      obscure: true,
                      autofillHints: const [AutofillHints.newPassword],
                    ),
                    const SizedBox(height: GcSpace.s8),
                    GcCheckbox(
                      value: _terms,
                      onChanged: (v) => setState(() {
                        _terms = v;
                        if (v) _showTermsError = false;
                      }),
                      label: const Text(
                        'I agree to the terms and privacy policy.',
                      ),
                      errorText: _showTermsError
                          ? 'Agree to the terms and privacy policy to continue.'
                          : null,
                    ),
                    const SizedBox(height: GcSpace.s16),
                    GcButton(
                      label: 'Create account',
                      busy: state.busy,
                      onPressed: () => _submit(context.read<AuthFormCubit>()),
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
