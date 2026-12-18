import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:go_router/go_router.dart';

import '../../api/generated/gig_connect_api.dart';
import '../../core/media/choose_photo.dart';
import '../../core/media/photo_picker.dart';
import '../../core/router/routes.dart';
import '../../core/theme/app_theme.dart';
import '../../core/theme/tokens.g.dart';
import '../../core/verification/verification_repository.dart';
import '../../core/widgets/gc_button.dart';
import '../../core/widgets/gc_error_card.dart';
import '../../core/widgets/gc_status_chip.dart';
import '../../core/widgets/gc_task_scaffold.dart';
import '../../core/widgets/gc_text_field.dart';
import 'status_rows.dart';
import 'upload_row.dart';
import 'verification_cubit.dart';

/// The optional SSM number and certificate of a business poster (FR-04; leader
/// decisions D3 of 16 Nov 2026 and D9 of 18 Nov 2026). It only adds the "SSM verified"
/// badge. Not in the reference: built from design/ui-rules.md.
class SsmPage extends StatelessWidget {
  const SsmPage({super.key});

  @override
  Widget build(BuildContext context) {
    return BlocProvider(
      create: (context) => VerificationCubit(
        context.read<VerificationRepository>(),
        context.read<PhotoPicker>(),
      )..load(),
      child: const _SsmView(),
    );
  }
}

class _SsmView extends StatefulWidget {
  const _SsmView();

  @override
  State<_SsmView> createState() => _SsmViewState();
}

class _SsmViewState extends State<_SsmView> {
  final _number = TextEditingController();
  String? _numberError;

  @override
  void initState() {
    super.initState();
    // The button follows the field (UI-02), and an error goes when the field changes.
    _number.addListener(() => setState(() => _numberError = null));
  }

  @override
  void dispose() {
    _number.dispose();
    super.dispose();
  }

  void _leave() =>
      context.canPop() ? context.pop() : context.go(Routes.verification);

  Future<void> _pick() async {
    final cubit = context.read<VerificationCubit>();
    final source = await choosePhotoSource(context);
    if (source != null) {
      await cubit.pick(DocumentKindValue.ssmCertificate, source);
    }
  }

  Future<void> _submit() async {
    final number = _number.text.trim();
    if (!RegExp(r'^\d{12}$').hasMatch(number)) {
      setState(() => _numberError = 'Enter the 12-digit SSM number.');
      return;
    }
    final cubit = context.read<VerificationCubit>();
    await cubit.submitSsm(number);
    if (!mounted || cubit.state.failure != null) return;
    // A rejected number stays here, where the reason is shown.
    if (cubit.state.item(VerificationType.ssm)?.isRejected ?? false) {
      _number.clear();
    } else {
      _leave();
    }
  }

  @override
  Widget build(BuildContext context) {
    return BlocBuilder<VerificationCubit, VerificationState>(
      builder: (context, state) {
        final cubit = context.read<VerificationCubit>();
        final ssm = state.item(VerificationType.ssm);
        if (state.summary == null) {
          return GcTaskScaffold(
            onBack: _leave,
            child: VerificationLoading(
              failure: state.failure?.message,
              onRetry: cubit.load,
            ),
          );
        }
        final canSubmit = ssm?.canSubmit ?? false;
        final slot = state.uploads[DocumentKindValue.ssmCertificate];
        final certificate = slot?.documentId != null;

        return GcTaskScaffold(
          onBack: _leave,
          headline: 'SSM verified badge',
          bottom: canSubmit
              ? GcButton(
                  label: 'Submit SSM details',
                  busy: state.busy,
                  onPressed: _number.text.trim().isNotEmpty && certificate
                      ? _submit
                      : null,
                )
              : (ssm?.canRequestHumanReview ?? false)
              ? GcButton(
                  label: 'Ask for a human review',
                  busy: state.busy,
                  onPressed: () =>
                      cubit.requestHumanReview(VerificationType.ssm),
                )
              : null,
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              Text(
                ssm == null ? 'The SSM badge is for business accounts.' : 'Show students you are a registered business. This is optional.',
                style: context.text.body.copyWith(color: GcColors.textMuted),
              ),
              const SizedBox(height: GcSpace.s24),
              if (state.failure != null) ...[
                GcErrorCard(message: state.failure!.message),
                const SizedBox(height: GcSpace.s16),
              ],
              if (ssm != null && ssm.isRejected) ...[
                GcErrorCard(
                  message:
                      ssm.reason ??
                      'We could not verify your SSM registration.',
                ),
                const SizedBox(height: GcSpace.s16),
              ],
              if (canSubmit) ...[
                GcTextField(
                  label: 'SSM number',
                  controller: _number,
                  hint: 'e.g. 202301012345',
                  helper: '12 digits',
                  errorText: _numberError,
                  keyboardType: TextInputType.number,
                  inputFormatters: [
                    FilteringTextInputFormatter.digitsOnly,
                    LengthLimitingTextInputFormatter(12),
                  ],
                ),
                const SizedBox(height: GcSpace.s16),
                UploadRow(
                  icon: Icons.description_outlined,
                  title: 'SSM certificate',
                  hint: 'A photo of your certificate',
                  state: slot == null
                      ? UploadRowState.empty
                      : slot.uploading
                      ? UploadRowState.uploading
                      : UploadRowState.uploaded,
                  onTap: state.busy ? null : _pick,
                ),
              ] else if (ssm != null && !ssm.isRejected)
                Align(
                  alignment: Alignment.centerLeft,
                  child: ssm.isApproved
                      ? const GcStatusChip(
                          label: 'SSM verified',
                          tone: GcStatusTone.good,
                        )
                      : const GcStatusChip(label: 'In review'),
                ),
            ],
          ),
        );
      },
    );
  }
}
