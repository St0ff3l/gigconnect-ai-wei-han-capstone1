import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';

import '../router/routes.dart';
import '../theme/app_theme.dart';
import '../theme/tokens.g.dart';
import 'gc_icon_button.dart';

/// Screen anatomy from branding/guidelines.md §6: an indigo header band with a back
/// button and the title, over the paper sheet with rounded top corners.
class GcHeaderScaffold extends StatelessWidget {
  const GcHeaderScaffold({
    super.key,
    required this.title,
    required this.child,
    this.subtitle,
    this.progress,
    this.onBack,
  });

  final String title;
  final String? subtitle;

  /// Filled segments out of three (the sign-up steps on screens 03–05), or null.
  final int? progress;

  /// Defaults to going back, or to Welcome when there is nothing to go back to.
  final VoidCallback? onBack;
  final Widget child;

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
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Row(
                    children: [
                      GcIconButton(
                        icon: Icons.arrow_back,
                        semanticLabel: 'Back',
                        onPressed:
                            onBack ??
                            () => context.canPop()
                                ? context.pop()
                                : context.go(Routes.welcome),
                      ),
                      const SizedBox(width: GcSpace.s12),
                      Expanded(
                        child: Text(
                          title,
                          style: context.text.h1.copyWith(
                            color: GcColors.textOnInverse,
                          ),
                          semanticsLabel: title,
                        ),
                      ),
                    ],
                  ),
                  if (subtitle != null) ...[
                    const SizedBox(height: GcSpace.s12),
                    Text(
                      subtitle!,
                      style: context.text.bodySm.copyWith(
                        color: GcColors.textOnInverse,
                      ),
                    ),
                  ],
                ],
              ),
            ),
            Expanded(
              child: DecoratedBox(
                decoration: const BoxDecoration(
                  color: GcColors.background,
                  borderRadius: BorderRadius.vertical(
                    top: Radius.circular(GcLayout.sheetTopRadius),
                  ),
                ),
                child: SafeArea(
                  top: false,
                  child: SingleChildScrollView(
                    padding: const EdgeInsets.all(GcLayout.pageInset),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.stretch,
                      children: [
                        if (progress != null) ...[
                          _Progress(filled: progress!),
                          const SizedBox(height: GcSpace.s24),
                        ],
                        child,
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
}

class _Progress extends StatelessWidget {
  const _Progress({required this.filled});
  final int filled;

  @override
  Widget build(BuildContext context) {
    return Semantics(
      label: 'Step $filled of 3',
      child: Row(
        children: [
          for (var i = 0; i < 3; i++) ...[
            if (i > 0) const SizedBox(width: GcSpace.s8),
            Expanded(
              child: Container(
                height: 6,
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
