import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:go_router/go_router.dart';

import '../../api/generated/gig_connect_api.dart';
import '../../core/auth/session_cubit.dart';
import '../../core/profile/profile_repository.dart';
import '../../core/router/routes.dart';
import '../../core/theme/app_theme.dart';
import '../../core/theme/tokens.g.dart';
import '../../core/verification/verification_repository.dart';
import '../../core/widgets/gc_avatar.dart';
import '../../core/widgets/gc_bottom_nav.dart';
import '../../core/widgets/gc_button.dart';
import '../../core/widgets/gc_chip.dart';
import '../../core/widgets/gc_error_card.dart';
import '../../core/widgets/gc_list_row.dart';
import '../../core/widgets/gc_status_chip.dart';
import 'profile_cubit.dart';

/// Design screens 17 (student) and 29 (poster): the "Me" tab (FR-06).
class MePage extends StatelessWidget {
  const MePage({super.key});

  @override
  Widget build(BuildContext context) {
    final session = context.watch<SessionCubit>().state;
    final student = session is SignedIn && session.isStudent;
    return BlocProvider(
      create: (context) => ProfileCubit(
        context.read<ProfileRepository>(),
        context.read<VerificationRepository>(),
      )..load(),
      child: GcNavScaffold(
        tab: GcTab.me,
        home: student ? Routes.studentHome : Routes.posterHome,
        // Posters keep the centre plus of screen 29 on this tab too.
        onPost: student ? null : () => context.push(Routes.postJob),
        body: BlocBuilder<ProfileCubit, ProfileState>(
          builder: (context, state) {
            final profile = state.profile;
            if (profile == null) {
              return _Loading(
                failure: state.failure?.message,
                onRetry: context.read<ProfileCubit>().load,
              );
            }
            return _Profile(state: state, profile: profile, student: student);
          },
        ),
      ),
    );
  }
}

class _Profile extends StatelessWidget {
  const _Profile({
    required this.state,
    required this.profile,
    required this.student,
  });

  final ProfileState state;
  final ProfileDto profile;
  final bool student;

  @override
  Widget build(BuildContext context) {
    final cubit = context.read<ProfileCubit>();
    // Screens return here after a change, so reload when they close.
    Future<void> open(String route) async {
      await context.push(route);
      await cubit.load();
    }

    // The indigo band belongs to the header only, so a short profile does not show indigo
    // below the sheet.
    final top = MediaQuery.paddingOf(context).top;
    return SingleChildScrollView(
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
                children: [
                  Align(
                    alignment: Alignment.centerLeft,
                    child: Text(
                      'Profile',
                      style: context.text.h2.copyWith(
                        color: GcColors.textOnInverse,
                      ),
                    ),
                  ),
                  const SizedBox(height: GcSpace.s8),
                  GcAvatar(
                    name: profile.businessName ?? profile.fullName,
                    photoUrl: profile.photoUrl,
                    verified: state.verified,
                  ),
                  const SizedBox(height: GcSpace.s12),
                  Text(
                    profile.businessName ?? profile.fullName,
                    textAlign: TextAlign.center,
                    style: context.text.h2.copyWith(
                      color: GcColors.textOnInverse,
                    ),
                  ),
                  const SizedBox(height: GcSpace.s4),
                  if (state.ssmVerified)
                    const GcStatusChip(
                      label: 'SSM verified',
                      tone: GcStatusTone.good,
                    )
                  else
                    Text(
                      student
                          ? profile.universityName ?? ''
                          : profile.businessName != null
                          ? profile.fullName
                          : 'Individual poster',
                      textAlign: TextAlign.center,
                      style: context.text.bodySm.copyWith(
                        color: GcColors.textOnInverse,
                      ),
                    ),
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
                children: [
                  if (state.failure != null) ...[
                    GcErrorCard(message: state.failure!.message),
                    const SizedBox(height: GcSpace.s16),
                  ],
                  // No reviews or completed gigs exist yet, so the tiles show a dash
                  // (BR-12: the score appears after 3 completed bookings).
                  Row(
                    children: [
                      const _StatTile(
                        icon: Icons.star_outline,
                        label: 'Rating',
                      ),
                      const SizedBox(width: GcSpace.s12),
                      _StatTile(
                        icon: Icons.work_outline,
                        label: student ? 'Gigs' : 'Jobs posted',
                      ),
                      const SizedBox(width: GcSpace.s12),
                      _StatTile(
                        icon: Icons.schedule,
                        label: student ? 'On time' : 'Paid on time',
                      ),
                    ],
                  ),
                  if (student) ...[
                    const SizedBox(height: GcSpace.s16),
                    Text('Skills', style: context.text.title),
                    const SizedBox(height: GcSpace.s12),
                    if (profile.skills.isEmpty)
                      Text(
                        'No skills yet. Add some so posters can see what you can do.',
                        style: context.text.bodySm.copyWith(
                          color: GcColors.textMuted,
                        ),
                      )
                    else
                      Wrap(
                        spacing: GcSpace.s8,
                        runSpacing: GcSpace.s8,
                        children: [
                          for (final skill in profile.skills)
                            GcChip(label: skill.name),
                        ],
                      ),
                  ],
                  if (profile.about != null) ...[
                    const SizedBox(height: GcSpace.s16),
                    Text(
                      student ? 'About me' : 'About',
                      style: context.text.title,
                    ),
                    const SizedBox(height: GcSpace.s8),
                    Text(profile.about!, style: context.text.bodySm),
                  ],
                  const SizedBox(height: GcSpace.s16),
                  GcListRow(
                    icon: Icons.verified_user_outlined,
                    title: 'Verification',
                    subtitle: state.verificationLabel,
                    onTap: () => open(Routes.verification),
                  ),
                  const SizedBox(height: GcSpace.s12),
                  GcListRow(
                    icon: Icons.edit_outlined,
                    title: 'Edit profile',
                    subtitle: student
                        ? 'Photo, skills and about me'
                        : 'Photo and business details',
                    onTap: () => open(Routes.editProfile),
                  ),
                  if (profile.assistantAvailable) ...[
                    const SizedBox(height: GcSpace.s12),
                    GcListRow(
                      icon: Icons.auto_awesome_outlined,
                      title: 'Build my profile with AI',
                      subtitle: 'Answer a few questions and get a draft',
                      onTap: () => open(Routes.profileAssistant),
                    ),
                  ],
                  const SizedBox(height: GcSpace.s12),
                  GcListRow(
                    icon: Icons.logout,
                    title: 'Log out',
                    subtitle: 'Sign out of GigConnect',
                    danger: true,
                    onTap: () => context.read<SessionCubit>().logOut(),
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _StatTile extends StatelessWidget {
  const _StatTile({required this.icon, required this.label});
  final IconData icon;
  final String label;

  @override
  Widget build(BuildContext context) {
    return Expanded(
      child: Semantics(
        label: '$label: none yet',
        excludeSemantics: true,
        child: Container(
          padding: const EdgeInsets.all(GcSpace.s16),
          decoration: BoxDecoration(
            color: GcColors.surface,
            borderRadius: BorderRadius.circular(GcRadius.r20),
          ),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Icon(icon, color: GcColors.link, size: GcSpace.s24),
              const SizedBox(height: GcSpace.s8),
              Text(label, style: context.text.label),
              Text('–', style: context.text.h2),
            ],
          ),
        ),
      ),
    );
  }
}

class _Loading extends StatelessWidget {
  const _Loading({required this.failure, required this.onRetry});
  final String? failure;
  final VoidCallback onRetry;

  @override
  Widget build(BuildContext context) {
    return ColoredBox(
      color: GcColors.background,
      child: SafeArea(
        child: Padding(
          padding: const EdgeInsets.all(GcLayout.pageInset),
          child: failure == null
              ? const Center(
                  child: CircularProgressIndicator(color: GcColors.action),
                )
              : Column(
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: [
                    GcErrorCard(message: failure!),
                    const SizedBox(height: GcSpace.s16),
                    GcButton(label: 'Try again', onPressed: onRetry),
                  ],
                ),
        ),
      ),
    );
  }
}
