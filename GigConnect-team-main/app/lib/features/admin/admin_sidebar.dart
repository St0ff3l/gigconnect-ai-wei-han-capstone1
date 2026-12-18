import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:go_router/go_router.dart';

import '../../core/auth/session_cubit.dart';
import '../../core/router/routes.dart';
import '../../core/theme/app_theme.dart';
import '../../core/theme/tokens.g.dart';
import 'admin_access.dart';
import 'admin_layout_sizes.dart';
import 'queue/review_queue_cubit.dart';

/// The left sidebar of the admin screens (Figma A04, AdminSidebar). It lists only the
/// agreed scope: Queue, Users, Jobs, Reports and Audit log. Payments, Data requests, Master
/// data and "My account" belong to the proposed extension and are not here.
class AdminSidebar extends StatelessWidget {
  const AdminSidebar({super.key, required this.location});

  /// The route being shown; the item that owns it is marked.
  final String location;

  static const _items = [
    _Item('Queue', Icons.inventory_2_outlined, Routes.adminQueue),
    _Item('Users', Icons.people_outline, Routes.adminUsers),
    _Item('Jobs', Icons.work_outline, Routes.adminJobs),
    _Item('Reports', Icons.warning_amber_rounded, Routes.adminReports),
    _Item('Audit log', Icons.schedule, Routes.adminAuditLog),
  ];

  @override
  Widget build(BuildContext context) {
    final session = context.watch<SessionCubit>().state;
    final name = session is SignedIn ? session.user.fullName : '';
    final role = session is SignedIn ? session.roleLabel : '';
    return Container(
      width: AdminLayoutSizes.sidebarWidth,
      color: GcColors.surfaceInverse,
      padding: const EdgeInsets.all(GcSpace.s24),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Flexible(
                child: Text(
                  'GigConnect',
                  style: context.text.title.copyWith(
                    color: GcColors.textOnInverse,
                    fontSize: AdminLayoutSizes.sidebarLogoWord,
                  ),
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                ),
              ),
            ],
          ),
          const SizedBox(height: AdminLayoutSizes.sidebarLogoGap),
          for (final item in _items)
            Padding(
              padding: const EdgeInsets.only(bottom: GcSpace.s8),
              child: _SidebarItem(
                label: item.label,
                icon: item.icon,
                selected: location.startsWith(item.route),
                badge: item.route == Routes.adminQueue
                    ? context.select<ReviewQueueCubit, int?>(
                        (cubit) => cubit.state.waitingCount,
                      )
                    : null,
                onTap: () => context.go(item.route),
              ),
            ),
          const Spacer(),
          const Divider(height: 1, color: GcColors.textMuted),
          const SizedBox(height: GcSpace.s16),
          Padding(
            padding: const EdgeInsets.symmetric(horizontal: GcSpace.s16),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  name,
                  style: context.text.button.copyWith(
                    color: GcColors.textOnInverse,
                  ),
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                ),
                Text(
                  role,
                  style: context.text.caption.copyWith(
                    color: GcColors.placeholder,
                  ),
                ),
              ],
            ),
          ),
          const SizedBox(height: GcSpace.s16),
          _SidebarItem(
            label: 'Sign out',
            icon: Icons.logout,
            selected: false,
            onTap: () => context.read<SessionCubit>().logOut(),
          ),
        ],
      ),
    );
  }
}

class _Item {
  const _Item(this.label, this.icon, this.route);
  final String label;
  final IconData icon;
  final String route;
}

class _SidebarItem extends StatelessWidget {
  const _SidebarItem({
    required this.label,
    required this.icon,
    required this.selected,
    required this.onTap,
    this.badge,
  });

  final String label;
  final IconData icon;
  final bool selected;
  final VoidCallback onTap;

  /// A count shown at the right, or nothing when null or zero.
  final int? badge;

  @override
  Widget build(BuildContext context) {
    final colour = GcColors.textOnInverse;
    final count = badge;
    return Semantics(
      selected: selected,
      child: Material(
        color: selected ? GcColors.action : Colors.transparent,
        shape: const StadiumBorder(),
        child: InkWell(
          customBorder: const StadiumBorder(),
          onTap: onTap,
          child: Container(
            height: AdminLayoutSizes.sidebarItemHeight,
            padding: const EdgeInsets.symmetric(horizontal: GcSpace.s16),
            child: Row(
              children: [
                Icon(icon, size: GcSpace.s24, color: colour),
                const SizedBox(width: GcSpace.s12),
                Expanded(
                  child: Text(
                    label,
                    style: context.text.button.copyWith(color: colour),
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                  ),
                ),
                if (count != null && count > 0)
                  Container(
                    width: AdminLayoutSizes.sidebarBadge,
                    height: AdminLayoutSizes.sidebarBadge,
                    alignment: Alignment.center,
                    decoration: const BoxDecoration(
                      color: GcColors.surfaceInverse,
                      shape: BoxShape.circle,
                    ),
                    child: Text(
                      '$count',
                      style: context.text.caption.copyWith(
                        color: GcColors.textOnInverse,
                      ),
                    ),
                  ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
