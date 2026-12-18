import 'package:flutter/material.dart';

import '../theme/app_theme.dart';
import '../theme/tokens.g.dart';
import 'gc_bottom_nav.dart';

/// A main tab (design/ui-rules.md, UI-01): a screen that shows the floating nav. The indigo
/// band says who or where (a greeting or a name, one line of context, one status chip)
/// and the sheet below holds the content.
class GcTabScaffold extends StatelessWidget {
  const GcTabScaffold({
    super.key,
    required this.tab,
    required this.home,
    required this.title,
    required this.children,
    this.subtitle,
    this.status,
    this.band,
    this.onPost,
  });

  final GcTab tab;

  /// The home route of this account type.
  final String home;
  final String title;
  final String? subtitle;

  /// One status chip, at the right of the title.
  final Widget? status;

  /// More content on the band, under the title: the ink summary card.
  final Widget? band;

  /// The sheet's content.
  final List<Widget> children;

  /// Posters: the centre plus, "Post a job". Null hides it.
  final VoidCallback? onPost;

  @override
  Widget build(BuildContext context) {
    final top = MediaQuery.paddingOf(context).top;
    return GcNavScaffold(
      tab: tab,
      home: home,
      onPost: onPost,
      body: SingleChildScrollView(
        child: ColoredBox(
          color: GcColors.header,
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              Padding(
                padding: EdgeInsets.fromLTRB(
                  GcLayout.pageInset,
                  top + GcSpace.s24,
                  GcLayout.pageInset,
                  GcSpace.s24,
                ),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: [
                    Row(
                      children: [
                        Expanded(
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Text(
                                title,
                                style: context.text.h1.copyWith(
                                  color: GcColors.textOnInverse,
                                ),
                              ),
                              if (subtitle != null)
                                Text(
                                  subtitle!,
                                  style: context.text.bodySm.copyWith(
                                    color: GcColors.textOnInverse,
                                  ),
                                ),
                            ],
                          ),
                        ),
                        if (status != null) ...[
                          const SizedBox(width: GcSpace.s12),
                          status!,
                        ],
                      ],
                    ),
                    if (band != null) ...[
                      const SizedBox(height: GcSpace.s16),
                      band!,
                    ],
                  ],
                ),
              ),
              Container(
                decoration: const BoxDecoration(
                  color: GcColors.background,
                  borderRadius: BorderRadius.vertical(
                    top: Radius.circular(GcLayout.sheetTopRadius),
                  ),
                ),
                padding: const EdgeInsets.fromLTRB(
                  GcLayout.pageInset,
                  GcLayout.pageInset,
                  GcLayout.pageInset,
                  GcNavScaffold.contentBottomPadding + GcSpace.s24,
                ),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: children,
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
