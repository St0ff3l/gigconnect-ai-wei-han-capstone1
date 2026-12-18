import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_svg/flutter_svg.dart';

import '../../api/generated/gig_connect_api.dart';
import '../../core/api/api_failure.dart';
import '../../core/theme/app_theme.dart';
import '../../core/theme/tokens.g.dart';
import '../../core/verification/verification_repository.dart';
import '../../core/format/kl_time.dart';
import '../../core/widgets/gc_avatar.dart';
import '../../core/widgets/gc_button.dart';
import '../../core/widgets/gc_error_card.dart';
import '../../core/widgets/gc_status_chip.dart';
import 'status_rows.dart';

/// The page behind the University International Office's one-time link (FR-05), in the
/// layout of design/ui-reference s23. No login: the token in the link is the key (leader
/// decision D5, 16 Nov 2026).
class ComplianceConfirmPage extends StatefulWidget {
  const ComplianceConfirmPage({super.key, required this.token});
  final String token;

  @override
  State<ComplianceConfirmPage> createState() => _ComplianceConfirmPageState();
}

class _ComplianceConfirmPageState extends State<ComplianceConfirmPage> {
  ComplianceRequestDto? _request;
  ApiFailure? _failure;
  ComplianceDecision? _sending;
  ComplianceDecision? _answer;

  @override
  void initState() {
    super.initState();
    _load();
  }

  Future<void> _load() async {
    final repository = context.read<VerificationRepository>();
    try {
      final request = await repository.lookUpCompliance(widget.token);
      if (mounted) setState(() => _request = request);
    } on ApiFailure catch (failure) {
      if (mounted) setState(() => _failure = failure);
    }
  }

  Future<void> _decide(ComplianceDecision decision) async {
    if (_sending != null) return;
    final repository = context.read<VerificationRepository>();
    setState(() {
      _sending = decision;
      _failure = null;
    });
    try {
      await repository.decideCompliance(widget.token, decision);
      if (mounted) setState(() => _answer = decision);
    } on ApiFailure catch (failure) {
      if (mounted) setState(() => _failure = failure);
    } finally {
      if (mounted) setState(() => _sending = null);
    }
  }

  @override
  Widget build(BuildContext context) {
    final request = _request;
    final asking = _answer == null && request != null;
    return Scaffold(
      backgroundColor: GcColors.background,
      body: SafeArea(
        child: Align(
          alignment: Alignment.topCenter,
          // A readable column on the office's desktop browser.
          child: ConstrainedBox(
            constraints: const BoxConstraints(maxWidth: 520),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                Padding(
                  padding: const EdgeInsets.fromLTRB(
                    GcLayout.pageInset,
                    GcSpace.s24,
                    GcLayout.pageInset,
                    GcSpace.s8,
                  ),
                  child: Row(
                    children: [
                      ClipRRect(
                        borderRadius: BorderRadius.circular(GcRadius.r8),
                        child: SvgPicture.asset(
                          'assets/brand/gigconnect-app-icon.svg',
                          width: GcSpace.s24,
                          excludeFromSemantics: true,
                        ),
                      ),
                      const SizedBox(width: GcSpace.s8),
                      Expanded(
                        child: Text('GigConnect', style: context.text.title),
                      ),
                      const GcStatusChip(
                        label: 'One-time link',
                        tone: GcStatusTone.quiet,
                        icon: Icons.lock_outline,
                      ),
                    ],
                  ),
                ),
                Expanded(
                  child: SingleChildScrollView(
                    padding: const EdgeInsets.all(GcLayout.pageInset),
                    child: _answer != null
                        ? _Done(
                            confirmed: _answer == ComplianceDecision.confirm,
                          )
                        : request == null
                        ? _failure == null
                              ? const Center(
                                  child: CircularProgressIndicator(
                                    color: GcColors.action,
                                  ),
                                )
                              : GcErrorCard(message: _failure!.message)
                        : _question(context, request),
                  ),
                ),
                if (asking)
                  Padding(
                    padding: const EdgeInsets.fromLTRB(
                      GcLayout.pageInset,
                      GcSpace.s12,
                      GcLayout.pageInset,
                      GcSpace.s24,
                    ),
                    child: Column(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        GcButton(
                          label: 'Yes, confirm',
                          icon: Icons.check,
                          busy: _sending == ComplianceDecision.confirm,
                          onPressed: () => _decide(ComplianceDecision.confirm),
                        ),
                        const SizedBox(height: GcSpace.s8),
                        GcButton(
                          label: 'No, cannot confirm',
                          icon: Icons.close,
                          variant: GcButtonVariant.tertiary,
                          busy: _sending == ComplianceDecision.cannotConfirm,
                          onPressed: () =>
                              _decide(ComplianceDecision.cannotConfirm),
                        ),
                        const SizedBox(height: GcSpace.s12),
                        // The link works once, for 14 days from the email (D5).
                        VerificationNote(
                          'You can answer once. The link stops working on ${KlTime.date(request.expiresAt)}.',
                        ),
                      ],
                    ),
                  ),
              ],
            ),
          ),
        ),
      ),
    );
  }

  Widget _question(BuildContext context, ComplianceRequestDto request) {
    Widget fact(IconData icon, String text) => Row(
      children: [
        Icon(icon, size: GcSpace.s24, color: GcColors.textMuted),
        const SizedBox(width: GcSpace.s12),
        Expanded(child: Text(text, style: context.text.bodySm)),
      ],
    );
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Text(
          'For the international office, ${request.universityName}',
          style: context.text.label.copyWith(color: GcColors.textMuted),
        ),
        const SizedBox(height: GcSpace.s8),
        Text('Can this student take part-time work?', style: context.text.h1),
        const SizedBox(height: GcSpace.s16),
        Container(
          padding: const EdgeInsets.all(GcSpace.s16),
          decoration: BoxDecoration(
            color: GcColors.surface,
            borderRadius: BorderRadius.circular(GcRadius.r20),
          ),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Row(
                children: [
                  ExcludeSemantics(
                    child: GcAvatar(name: request.studentName, size: 52),
                  ),
                  const SizedBox(width: GcSpace.s16),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(request.studentName, style: context.text.title),
                        Text(
                          'International student',
                          style: context.text.bodySm.copyWith(
                            color: GcColors.textMuted,
                          ),
                        ),
                      ],
                    ),
                  ),
                ],
              ),
              const Divider(height: GcSpace.s32, color: GcColors.successSoft),
              fact(Icons.school_outlined, request.universityName),
              const SizedBox(height: GcSpace.s12),
              fact(Icons.mail_outline, request.studentEmail),
            ],
          ),
        ),
        const SizedBox(height: GcSpace.s16),
        Text(
          'GigConnect is a platform where university students in Malaysia find part-time jobs. This student cannot apply for jobs until your office confirms.',
          style: context.text.bodySm.copyWith(color: GcColors.textMuted),
        ),
        if (_failure != null) ...[
          const SizedBox(height: GcSpace.s16),
          GcErrorCard(message: _failure!.message),
        ],
      ],
    );
  }
}

class _Done extends StatelessWidget {
  const _Done({required this.confirmed});
  final bool confirmed;

  @override
  Widget build(BuildContext context) => Column(
    crossAxisAlignment: CrossAxisAlignment.start,
    children: [
      const ResultTile(icon: Icons.check, tone: GcStatusTone.good),
      const SizedBox(height: GcSpace.s16),
      Text('Thank you', style: context.text.h1),
      const SizedBox(height: GcSpace.s8),
      Text(
        confirmed
            ? 'Your answer is recorded: confirmed. The student can now apply for jobs. You can close this page.'
            : 'Your answer is recorded: cannot confirm. The student cannot apply for jobs. You can close this page.',
        style: context.text.body.copyWith(color: GcColors.textMuted),
      ),
    ],
  );
}
