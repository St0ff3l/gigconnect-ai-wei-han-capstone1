import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';

import '../router/routes.dart';
import '../theme/app_theme.dart';
import '../theme/tokens.g.dart';

enum GcTab { home, me }

/// A signed-in screen with the floating nav of branding/guidelines.md §6: an ink pill,
/// the active item a mint pill with its icon and label. It shows only the destinations
/// that are built; the others (gigs, scan, wallet, applicants, post) join as they arrive.
class GcNavScaffold extends StatelessWidget {
  const GcNavScaffold({
    super.key,
    required this.tab,
    required this.home,
    required this.body,
    this.backgroundColor,
    this.onPost,
  });

  final GcTab tab;

  /// The home route of this account type.
  final String home;
  final Widget body;
  final Color? backgroundColor;

  /// Posters: the centre plus of screen 20, "Post a job". Null hides it.
  final VoidCallback? onPost;

  /// Bottom padding that lets the last item of a scrolling screen clear the nav (§6).
  static const contentBottomPadding = 100.0;

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: backgroundColor,
      body: Stack(
        children: [
          Positioned.fill(child: body),
          Positioned(
            left: GcLayout.navInset,
            right: GcLayout.navInset,
            bottom: 0,
            child: SafeArea(
              minimum: const EdgeInsets.only(bottom: GcSpace.s24),
              child: Container(
                height: GcLayout.navHeight,
                padding: const EdgeInsets.symmetric(horizontal: GcSpace.s12),
                decoration: BoxDecoration(
                  color: GcColors.surfaceInverse,
                  borderRadius: BorderRadius.circular(GcRadius.full),
                  boxShadow: const [
                    BoxShadow(
                      color: Color(0x470E1116),
                      offset: Offset(0, 8),
                      blurRadius: 24,
                    ),
                  ],
                ),
                child: Row(
                  mainAxisAlignment: MainAxisAlignment.spaceAround,
                  children: [
                    _NavItem(
                      icon: Icons.home_outlined,
                      label: 'Home',
                      active: tab == GcTab.home,
                      onTap: () => context.go(home),
                    ),
                    if (onPost != null)
                      Semantics(
                        button: true,
                        label: 'Post a job',
                        child: Material(
                          color: GcColors.background,
                          shape: const CircleBorder(),
                          child: InkWell(
                            customBorder: const CircleBorder(),
                            onTap: onPost,
                            child: const SizedBox.square(
                              dimension: 52,
                              child: Icon(Icons.add, color: GcColors.text),
                            ),
                          ),
                        ),
                      ),
                    _NavItem(
                      icon: Icons.person_outline,
                      label: 'Me',
                      active: tab == GcTab.me,
                      onTap: () => context.go(Routes.me),
                    ),
                  ],
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }
}

class _NavItem extends StatelessWidget {
  const _NavItem({
    required this.icon,
    required this.label,
    required this.active,
    required this.onTap,
  });

  final IconData icon;
  final String label;
  final bool active;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return Semantics(
      button: true,
      selected: active,
      label: label,
      excludeSemantics: true,
      child: InkWell(
        onTap: active ? null : onTap,
        customBorder: const StadiumBorder(),
        child: AnimatedContainer(
          duration: const Duration(milliseconds: 200),
          height: 44,
          constraints: const BoxConstraints(minWidth: 44),
          padding: EdgeInsets.symmetric(
            horizontal: active ? GcSpace.s16 : GcSpace.s8,
          ),
          decoration: BoxDecoration(
            color: active ? GcColors.action : Colors.transparent,
            borderRadius: BorderRadius.circular(GcRadius.full),
          ),
          child: Row(
            mainAxisSize: MainAxisSize.min,
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              Icon(icon, color: GcColors.textOnInverse),
              if (active) ...[
                const SizedBox(width: GcSpace.s8),
                Text(
                  label,
                  style: context.text.caption.copyWith(
                    color: GcColors.textOnInverse,
                  ),
                ),
              ],
            ],
          ),
        ),
      ),
    );
  }
}
