import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import '../../../api/generated/gig_connect_api.dart';
import '../../../core/auth/auth_failure.dart';
import '../../../core/auth/auth_repository.dart';
import '../../../core/auth/session_cubit.dart';
import '../../../core/theme/app_theme.dart';
import '../../../core/theme/tokens.g.dart';
import '../../../core/widgets/gc_button.dart';
import '../../../core/widgets/gc_checkbox.dart';
import '../../../core/widgets/gc_error_card.dart';
import '../../../core/widgets/gc_header_scaffold.dart';
import '../../../core/widgets/gc_text_field.dart';
import '../auth_form_cubit.dart';
import '../validators.dart';

/// Design screen 03 (FR-01). The email must belong to the chosen university.
class StudentSignUpPage extends StatefulWidget {
  const StudentSignUpPage({super.key});

  @override
  State<StudentSignUpPage> createState() => _StudentSignUpPageState();
}

class _StudentSignUpPageState extends State<StudentSignUpPage> {
  final _form = GlobalKey<FormState>();
  final _name = TextEditingController();
  final _email = TextEditingController();
  final _phone = TextEditingController();
  final _password = TextEditingController();
  late final Future<List<UniversityDto>> _universities = context
      .read<AuthRepository>()
      .universities();
  String? _universityId;
  bool _international = false;
  bool _terms = false;
  bool _showTermsError = false;

  @override
  void dispose() {
    for (final c in [_name, _email, _phone, _password]) {
      c.dispose();
    }
    super.dispose();
  }

  Future<void> _submit(AuthFormCubit cubit) async {
    setState(() => _showTermsError = !_terms);
    if (!_form.currentState!.validate() || !_terms) return;
    final repository = context.read<AuthRepository>();
    final session = context.read<SessionCubit>();
    final user = await cubit.run(
      () => repository.signUpStudent(
        StudentSignUpDto(
          fullName: _name.text.trim(),
          email: _email.text.trim(),
          phone: _phone.text,
          password: _password.text,
          acceptedTerms: true,
          universityId: _universityId!,
          isInternational: _international,
        ),
      ),
    );
    if (user != null) session.signedIn(user);
  }

  @override
  Widget build(BuildContext context) {
    return BlocProvider(
      create: (_) => AuthFormCubit(),
      child: BlocBuilder<AuthFormCubit, AuthFormState>(
        builder: (context, state) {
          final failure = state.failure;
          final emailError = switch (failure?.code) {
            'EMAIL_NOT_UNIVERSITY' || 'EMAIL_TAKEN' => failure!.message,
            _ => null,
          };
          return GcHeaderScaffold(
            title: 'Create your account',
            progress: 1,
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
                    _UniversityField(
                      universities: _universities,
                      value: _universityId,
                      onChanged: (id) => setState(() => _universityId = id),
                    ),
                    const SizedBox(height: GcSpace.s16),
                    GcTextField(
                      label: 'University email',
                      controller: _email,
                      validator: Validators.email,
                      errorText: emailError,
                      keyboardType: TextInputType.emailAddress,
                      textInputAction: TextInputAction.next,
                      autofillHints: const [AutofillHints.email],
                      onChanged: (_) {
                        if (emailError != null) {
                          context.read<AuthFormCubit>().clearFailure();
                        }
                      },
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
                      label: 'Password',
                      controller: _password,
                      helper: 'At least 8 characters',
                      validator: Validators.password,
                      obscure: true,
                      autofillHints: const [AutofillHints.newPassword],
                    ),
                    const SizedBox(height: GcSpace.s8),
                    GcCheckbox(
                      value: _international,
                      onChanged: (v) => setState(() => _international = v),
                      label: const Text("I'm an international student."),
                    ),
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

class _UniversityField extends StatelessWidget {
  const _UniversityField({
    required this.universities,
    required this.value,
    required this.onChanged,
  });

  final Future<List<UniversityDto>> universities;
  final String? value;
  final ValueChanged<String?> onChanged;

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          'University',
          style: context.text.label.copyWith(color: GcColors.textMuted),
        ),
        const SizedBox(height: GcSpace.s8),
        FutureBuilder<List<UniversityDto>>(
          future: universities,
          builder: (context, snapshot) {
            if (snapshot.hasError) {
              return GcErrorCard(
                message: AuthFailure.from(snapshot.error!).message,
              );
            }
            final items = snapshot.data ?? const <UniversityDto>[];
            return DropdownButtonFormField<String>(
              initialValue: value,
              isExpanded: true,
              hint: Text(
                snapshot.hasData ? 'Choose your university' : 'Loading…',
                style: context.text.body.copyWith(color: GcColors.placeholder),
              ),
              style: context.text.body,
              borderRadius: BorderRadius.circular(GcRadius.r12),
              decoration: gcInputDecoration(context),
              validator: (v) => v == null ? 'Choose your university.' : null,
              items: [
                for (final u in items)
                  DropdownMenuItem(value: u.id, child: Text(u.name)),
              ],
              onChanged: onChanged,
            );
          },
        ),
      ],
    );
  }
}
