import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';

import '../router/routes.dart';
import '../theme/app_theme.dart';
import '../theme/tokens.g.dart';
import 'gc_icon_button.dart';

/// A task screen (design/ui-rules.md, UI-01): any screen opened from a tab. A plain bar
/// with back or close, a small title or the step count, and room for one action; the
/// headline in the page; and the main button fixed to the bottom edge (UI-02).
class GcTaskScaffold extends StatelessWidget {
  const GcTaskScaffold({
    super.key,
    required this.child,
    this.title,
    this.caption,
    this.headline,
    this.progress,
    this.close = false,
    this.onBack,
    this.action,
    this.bottom,
  });

  /// The small title in the bar: a flow's name ("Post a job") or a tool's name.
  final String? title;

  /// Under the title, e.g. "Step 1 of 3".
  final String? caption;

  /// The headline at the top of the page, in h1. It may wrap.
  final String? headline;

  /// Filled segments and how many there are, for a flow with steps (UI-04).
  final ({int filled, int total})? progress;

  /// True shows a close icon: the first step of a flow, and edit forms.
  final bool close;

  /// Defaults to going back, or to Welcome when there is nothing to go back to.
  final VoidCallback? onBack;

  /// At most one action, on the right of the bar.
  final Widget? action;
  final Widget child;

  /// Fixed to the bottom edge: the main button, and what belongs right above it.
  final Widget? bottom;

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: GcColors.background,
      body: SafeArea(
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Padding(
              padding: const EdgeInsets.fromLTRB(
                GcLayout.pageInset,
                GcSpace.s12,
                GcLayout.pageInset,
                GcSpace.s12,
              ),
              child: Row(
                children: [
                  GcIconButton(
                    icon: close ? Icons.close : Icons.arrow_back,
                    semanticLabel: close ? 'Close' : 'Back',
                    background: GcColors.surface,
                    onPressed:
                        onBack ??
                        () => context.canPop()
                            ? context.pop()
                            : context.go(Routes.welcome),
                  ),
                  Expanded(
                    child: Column(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        if (title != null)
                          Text(
                            title!,
                            style: context.text.title,
                            textAlign: TextAlign.center,
                            maxLines: 1,
                            overflow: TextOverflow.ellipsis,
                          ),
                        if (caption != null)
                          Text(
                            caption!,
                            style: context.text.caption.copyWith(
                              color: GcColors.textMuted,
                            ),
                          ),
                      ],
                    ),
                  ),
                  // Keeps the title centred when there is no action.
                  action ?? const SizedBox(width: 44),
                ],
              ),
            ),
            if (progress != null)
              Padding(
                padding: const EdgeInsets.symmetric(
                  horizontal: GcLayout.pageInset,
                ),
                child: _Progress(
                  filled: progress!.filled,
                  total: progress!.total,
                ),
              ),
            Expanded(
              child: SingleChildScrollView(
                padding: const EdgeInsets.fromLTRB(
                  GcLayout.pageInset,
                  GcSpace.s16,
                  GcLayout.pageInset,
                  GcSpace.s24,
                ),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: [
                    if (headline != null) ...[
                      Text(headline!, style: context.text.h1),
                      const SizedBox(height: GcSpace.s16),
                    ],
                    child,
                  ],
                ),
              ),
            ),
            if (bottom != null)
              DecoratedBox(
                decoration: const BoxDecoration(
                  color: GcColors.background,
                  border: Border(top: BorderSide(color: GcColors.successSoft)),
                ),
                child: Padding(
                  padding: const EdgeInsets.fromLTRB(
                    GcLayout.pageInset,
                    GcSpace.s12,
                    GcLayout.pageInset,
                    GcSpace.s24,
                  ),
                  child: bottom,
                ),
              ),
          ],
        ),
      ),
    );
  }
}

class _Progress extends StatelessWidget {
  const _Progress({required this.filled, required this.total});
  final int filled;
  final int total;

  @override
  Widget build(BuildContext context) {
    return Semantics(
      label: 'Step $filled of $total',
      child: Row(
        children: [
          for (var i = 0; i < total; i++) ...[
            if (i > 0) const SizedBox(width: GcSpace.s8),
            Expanded(
              child: Container(
                height: GcSpace.s4,
                decoration: BoxDecoration(
                  color: i < filled ? GcColors.action : GcColors.actionDisabled,
                  borderRadius: BorderRadius.circular(GcRadius.full),
                ),
              ),
            ),
          ],
        ],
      ),
    );
  }
}
