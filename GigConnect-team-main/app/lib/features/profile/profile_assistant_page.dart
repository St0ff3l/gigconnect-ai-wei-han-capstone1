import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:go_router/go_router.dart';

import '../../api/generated/gig_connect_api.dart';
import '../../core/profile/profile_repository.dart';
import '../../core/router/routes.dart';
import '../../core/theme/app_theme.dart';
import '../../core/theme/tokens.g.dart';
import '../../core/widgets/gc_button.dart';
import '../../core/widgets/gc_chip.dart';
import '../../core/widgets/gc_error_card.dart';
import '../../core/widgets/gc_icon_button.dart';
import '../../core/widgets/gc_info_card.dart';
import '../../core/widgets/gc_text_field.dart';
import 'profile_assistant_cubit.dart';

/// The AI profile chat (FR-06; leader decisions D7 to D9, 16 Nov 2026). Not in the Figma
/// file; built from the brand.
class ProfileAssistantPage extends StatelessWidget {
  const ProfileAssistantPage({super.key});

  static const greeting =
      'Hi! I can help you write your profile. What do you study, and what kind of work have you done or would like to do?';

  @override
  Widget build(BuildContext context) {
    return BlocProvider(
      create: (context) =>
          ProfileAssistantCubit(context.read<ProfileRepository>()),
      child: const _Chat(),
    );
  }
}

class _Chat extends StatefulWidget {
  const _Chat();

  @override
  State<_Chat> createState() => _ChatState();
}

class _ChatState extends State<_Chat> {
  final _input = TextEditingController();
  final _scroll = ScrollController();

  @override
  void dispose() {
    _input.dispose();
    _scroll.dispose();
    super.dispose();
  }

  void _close() => context.canPop() ? context.pop() : context.go(Routes.me);

  Future<void> _send() async {
    final text = _input.text;
    _input.clear();
    await context.read<ProfileAssistantCubit>().send(text);
  }

  Future<void> _use() async {
    final saved = await context.read<ProfileAssistantCubit>().useProposal();
    if (saved && mounted) _close();
  }

  void _scrollToEnd() {
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (!_scroll.hasClients) return;
      _scroll.animateTo(
        _scroll.position.maxScrollExtent,
        duration: const Duration(milliseconds: 200),
        curve: Curves.easeOut,
      );
    });
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: GcColors.header,
      body: SafeArea(
        bottom: false,
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Padding(
              padding: const EdgeInsets.fromLTRB(
                GcLayout.pageInset,
                GcSpace.s12,
                GcLayout.pageInset,
                GcSpace.s24,
              ),
              child: Row(
                children: [
                  GcIconButton(
                    icon: Icons.arrow_back,
                    semanticLabel: 'Back',
                    onPressed: _close,
                  ),
                  const SizedBox(width: GcSpace.s12),
                  Expanded(
                    child: Text(
                      'Profile helper',
                      style: context.text.h1.copyWith(
                        color: GcColors.textOnInverse,
                      ),
                    ),
                  ),
                ],
              ),
            ),
            Expanded(
              child: Container(
                // Messages scroll under the rounded corners, so clip them.
                clipBehavior: Clip.antiAlias,
                decoration: const BoxDecoration(
                  color: GcColors.background,
                  borderRadius: BorderRadius.vertical(
                    top: Radius.circular(GcLayout.sheetTopRadius),
                  ),
                ),
                child:
                    BlocConsumer<ProfileAssistantCubit, ProfileAssistantState>(
                      listener: (_, _) => _scrollToEnd(),
                      builder: (context, state) => SafeArea(
                        top: false,
                        child: Column(
                          children: [
                            Expanded(child: _messages(context, state)),
                            _composer(context, state),
                          ],
                        ),
                      ),
                    ),
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _messages(BuildContext context, ProfileAssistantState state) {
    final cubit = context.read<ProfileAssistantCubit>();
    final proposal = state.proposal;
    return ListView(
      controller: _scroll,
      padding: const EdgeInsets.fromLTRB(
        GcLayout.pageInset,
        GcLayout.pageInset,
        GcLayout.pageInset,
        GcSpace.s12,
      ),
      children: [
        const GcInfoCard(
          message: 'Your messages go to an AI service (Claude, by Anthropic) that writes the suggestions. Leave out private details such as IC or phone numbers. Nothing is saved until you choose "Use this profile".',
        ),
        const SizedBox(height: GcSpace.s12),
        const _Bubble(
          line: ChatLine(
            fromStudent: false,
            text: ProfileAssistantPage.greeting,
          ),
        ),
        for (final line in state.lines) _Bubble(line: line),
        if (state.busy && state.awaitingReply)
          const _Bubble(line: ChatLine(fromStudent: false, text: 'Writing…')),
        if (proposal != null) ...[
          const SizedBox(height: GcSpace.s8),
          _Proposal(proposal: proposal, busy: state.busy, onUse: _use),
        ],
        if (state.failure != null) ...[
          const SizedBox(height: GcSpace.s12),
          GcErrorCard(message: state.failure!.message),
          if (state.awaitingReply) ...[
            const SizedBox(height: GcSpace.s8),
            GcButton(
              label: 'Try again',
              variant: GcButtonVariant.tertiary,
              onPressed: cubit.retry,
            ),
          ],
        ],
        if (state.isFull) ...[
          const SizedBox(height: GcSpace.s12),
          Text(
            'This chat is full. Use the suggestion, or start again.',
            textAlign: TextAlign.center,
            style: context.text.bodySm.copyWith(color: GcColors.textMuted),
          ),
          const SizedBox(height: GcSpace.s8),
          GcButton(
            label: 'Start again',
            variant: GcButtonVariant.tertiary,
            onPressed: cubit.startAgain,
          ),
        ],
      ],
    );
  }

  Widget _composer(BuildContext context, ProfileAssistantState state) {
    final blocked = state.busy || state.isFull || state.awaitingReply;
    return Padding(
      padding: const EdgeInsets.fromLTRB(
        GcLayout.pageInset,
        GcSpace.s8,
        GcLayout.pageInset,
        GcSpace.s16,
      ),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.end,
        children: [
          Expanded(
            child: TextField(
              controller: _input,
              enabled: !state.isFull,
              minLines: 1,
              maxLines: 4,
              maxLength: 1000,
              textInputAction: TextInputAction.send,
              onSubmitted: blocked ? null : (_) => _send(),
              style: context.text.body,
              decoration: gcInputDecoration(
                context,
                hint: 'Type your answer',
              ).copyWith(counterText: ''),
            ),
          ),
          const SizedBox(width: GcSpace.s8),
          Padding(
            padding: const EdgeInsets.only(bottom: 6),
            child: GcIconButton(
              icon: Icons.arrow_upward,
              semanticLabel: 'Send',
              background: blocked ? GcColors.actionDisabled : GcColors.action,
              onPressed: blocked ? () {} : _send,
            ),
          ),
        ],
      ),
    );
  }
}

class _Bubble extends StatelessWidget {
  const _Bubble({required this.line});
  final ChatLine line;

  @override
  Widget build(BuildContext context) {
    final mine = line.fromStudent;
    return Align(
      alignment: mine ? Alignment.centerRight : Alignment.centerLeft,
      child: Semantics(
        label: mine ? 'You said' : 'Profile helper said',
        child: Container(
          margin: const EdgeInsets.only(bottom: GcSpace.s8),
          constraints: BoxConstraints(
            maxWidth: MediaQuery.sizeOf(context).width * 0.75,
          ),
          padding: const EdgeInsets.symmetric(
            horizontal: GcSpace.s16,
            vertical: GcSpace.s12,
          ),
          decoration: BoxDecoration(
            color: mine ? GcColors.surfaceInverse : GcColors.surface,
            borderRadius: BorderRadius.circular(GcRadius.r20),
          ),
          child: Text(
            line.text,
            style: context.text.bodySm.copyWith(
              color: mine ? GcColors.textOnInverse : GcColors.text,
            ),
          ),
        ),
      ),
    );
  }
}

class _Proposal extends StatelessWidget {
  const _Proposal({
    required this.proposal,
    required this.busy,
    required this.onUse,
  });

  final ProfileProposalDto proposal;
  final bool busy;
  final VoidCallback onUse;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(GcSpace.s16),
      decoration: BoxDecoration(
        color: GcColors.successSoft,
        borderRadius: BorderRadius.circular(GcRadius.r20),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Text('Suggested profile', style: context.text.title),
          const SizedBox(height: GcSpace.s12),
          Text('Skills', style: context.text.label),
          const SizedBox(height: GcSpace.s8),
          if (proposal.skills.isEmpty)
            Text(
              'None from our list yet. Tell me more about what you can do.',
              style: context.text.bodySm,
            )
          else
            Wrap(
              spacing: GcSpace.s8,
              runSpacing: GcSpace.s8,
              children: [
                for (final skill in proposal.skills) GcChip(label: skill.name),
              ],
            ),
          const SizedBox(height: GcSpace.s12),
          Text('About me', style: context.text.label),
          const SizedBox(height: GcSpace.s4),
          Text(proposal.about, style: context.text.bodySm),
          const SizedBox(height: GcSpace.s16),
          GcButton(label: 'Use this profile', busy: busy, onPressed: onUse),
          const SizedBox(height: GcSpace.s8),
          Text(
            'This replaces your current skills and About me. You can ask for changes instead.',
            textAlign: TextAlign.center,
            style: context.text.label.copyWith(color: GcColors.textMuted),
          ),
        ],
      ),
    );
  }
}
