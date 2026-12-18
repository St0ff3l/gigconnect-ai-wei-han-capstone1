import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import '../../../core/theme/app_theme.dart';
import '../../../core/theme/tokens.g.dart';
import '../../../core/widgets/gc_button.dart';
import '../../../core/widgets/gc_chip.dart';
import '../../../core/widgets/gc_empty_card.dart';
import '../../../core/widgets/gc_error_card.dart';
import '../../../core/widgets/gc_status_chip.dart';
import '../../../core/widgets/gc_table_card.dart';
import '../admin_layout_sizes.dart';
import 'queue_time_labels.dart';
import 'review_queue_cubit.dart';
import 'review_queue_repository.dart';

/// The review queue: the verification cases that wait for an Admin, and the ones already
/// decided (admin scope A1). Reference: Figma A04, A04b, A04c, A04d and A05.
class ReviewQueuePage extends StatelessWidget {
  const ReviewQueuePage({super.key});

  @override
  Widget build(BuildContext context) {
    final state = context.watch<ReviewQueueCubit>().state;
    return SingleChildScrollView(
      padding: const EdgeInsets.all(GcSpace.s32),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text('Queue', style: context.text.h1),
          const SizedBox(height: GcSpace.s4),
          Text(
            _subtitle(state),
            style: context.text.bodySm.copyWith(color: GcColors.textMuted),
          ),
          const SizedBox(height: GcSpace.s24),
          Wrap(
            spacing: GcSpace.s8,
            runSpacing: GcSpace.s8,
            children: [
              for (final tab in ReviewQueueTab.values)
                GcChip(
                  label: tab.label,
                  selected: state.tab == tab,
                  showCheck: false,
                  onTap: () => context.read<ReviewQueueCubit>().select(tab),
                ),
            ],
          ),
          const SizedBox(height: GcSpace.s24),
          _body(context, state),
        ],
      ),
    );
  }

  String _subtitle(ReviewQueueState state) => switch (state) {
    ReviewQueueLoading() => 'Loading the queue.',
    ReviewQueueFailed() => 'Could not load the queue.',
    ReviewQueueEmpty() => '0 waiting. New requests appear here.',
    ReviewQueueResolved() => 'Decided cases, newest first. Read only.',
    ReviewQueueLoaded(:final cases) =>
      '${cases.length} waiting, oldest ${waitingLabel(cases.first.waiting)}. '
          'Oldest first.',
  };

  Widget _body(BuildContext context, ReviewQueueState state) => switch (state) {
    ReviewQueueLoading() => GcTableCard.skeleton(
      columns: _waitingColumns,
      trailingSpace: AdminLayoutSizes.tableTrailingSpace,
      barFactors: AdminLayoutSizes.skeletonBarFactors,
      skeletonBarHeight: AdminLayoutSizes.skeletonBarHeight,
      skeletonRows: AdminLayoutSizes.skeletonRows,
    ),
    ReviewQueueFailed() => _Failed(
      onRetry: () => context.read<ReviewQueueCubit>().retry(),
    ),
    ReviewQueueEmpty() => const GcEmptyCard(
      title: 'Nothing is waiting for review',
      message: 'New verification requests will appear here.',
      minHeight: AdminLayoutSizes.emptyCardHeight,
      iconTileSize: AdminLayoutSizes.emptyIconTile,
    ),
    ReviewQueueLoaded(:final cases) => GcTableCard(
      columns: _waitingColumns,
      trailingSpace: AdminLayoutSizes.tableTrailingSpace,
      rows: [for (final c in cases) _waitingRow(context, c)],
    ),
    ReviewQueueResolved(:final cases) =>
      cases.isEmpty
          ? const GcEmptyCard(
              title: 'No decided cases yet.',
              minHeight: AdminLayoutSizes.emptyCardHeight,
              iconTileSize: AdminLayoutSizes.emptyIconTile,
            )
          : GcTableCard(
              columns: _resolvedColumns,
              trailingSpace: AdminLayoutSizes.tableTrailingSpace,
              rows: [for (final c in cases) _resolvedRow(context, c)],
            ),
  };

  static final _waitingColumns = [
    for (final (i, label) in const [
      'Case',
      'Person',
      'Type',
      'State',
      'Waiting since',
    ].indexed)
      GcTableColumn(label, AdminLayoutSizes.queueColumnFlex[i]),
  ];

  static final _resolvedColumns = [
    for (final (i, label) in const [
      'Case',
      'Person',
      'Type',
      'Decision',
      'Decided by',
      'When',
    ].indexed)
      GcTableColumn(label, AdminLayoutSizes.resolvedColumnFlex[i]),
  ];

  List<Widget> _waitingRow(BuildContext context, ReviewCase c) => [
    _CaseCell(title: c.title, id: c.id),
    _Cell(c.person),
    _Cell(c.kind.label),
    // A case about the Admin's own account cannot be decided by them (admin scope, rule 4).
    c.involvesYou
        ? const GcStatusChip(
            label: 'Involves your account',
            tone: GcStatusTone.quiet,
            showIcon: false,
          )
        : const GcStatusChip(
            label: 'Needs review',
            tone: GcStatusTone.waiting,
            icon: Icons.schedule,
          ),
    _Cell(waitingLabel(c.waiting)),
  ];

  List<Widget> _resolvedRow(BuildContext context, ResolvedCase c) => [
    _CaseCell(title: c.title, id: c.id),
    _Cell(c.person),
    _Cell(c.kind.label),
    GcStatusChip(
      label: c.decision.label,
      tone: c.decision == ReviewDecision.approved
          ? GcStatusTone.good
          : GcStatusTone.bad,
    ),
    _Cell(c.decidedBy),
    _Cell(decidedLabel(c.decidedAt, DateTime.now())),
  ];
}

class _Cell extends StatelessWidget {
  const _Cell(this.text);
  final String text;

  @override
  Widget build(BuildContext context) => Text(text, style: context.text.bodySm);
}

class _CaseCell extends StatelessWidget {
  const _CaseCell({required this.title, required this.id});
  final String title;
  final String id;

  @override
  Widget build(BuildContext context) => Column(
    crossAxisAlignment: CrossAxisAlignment.start,
    children: [
      Text(title, style: context.text.body),
      Text(id, style: context.text.caption.copyWith(color: GcColors.textMuted)),
    ],
  );
}

class _Failed extends StatelessWidget {
  const _Failed({required this.onRetry});
  final VoidCallback onRetry;

  @override
  Widget build(BuildContext context) => Align(
    alignment: Alignment.centerLeft,
    child: Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        ConstrainedBox(
          constraints: const BoxConstraints(
            maxWidth: AdminLayoutSizes.errorCardMaxWidth,
          ),
          child: const GcErrorCard(
            message: 'Could not load the queue. Check your connection and try again.',
          ),
        ),
        const SizedBox(height: GcSpace.s24),
        SizedBox(
          width: AdminLayoutSizes.retryButtonWidth,
          child: GcButton(
            label: 'Try again',
            variant: GcButtonVariant.secondary,
            onPressed: onRetry,
          ),
        ),
      ],
    ),
  );
}
