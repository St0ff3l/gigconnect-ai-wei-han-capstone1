import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_svg/flutter_svg.dart';
import 'package:go_router/go_router.dart';

import '../../../core/router/routes.dart';
import '../../../core/theme/app_theme.dart';
import '../../../core/theme/tokens.g.dart';
import '../../../core/widgets/gc_button.dart';
import '../../../core/widgets/gc_icon_button.dart';
import 'account_type_cubit.dart';

/// Design screens 02 and 02a (account type and its help sheet).
class AccountTypePage extends StatelessWidget {
  const AccountTypePage({super.key});

  @override
  Widget build(BuildContext context) {
    return BlocProvider(
      create: (_) => AccountTypeCubit(),
      child: const _AccountTypeView(),
    );
  }
}

class _AccountTypeView extends StatelessWidget {
  const _AccountTypeView();

  @override
  Widget build(BuildContext context) {
    final selected = context.watch<AccountTypeCubit>().state;
    return Scaffold(
      body: SafeArea(
        child: Padding(
          padding: const EdgeInsets.all(GcLayout.pageInset),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  GcIconButton(
                    icon: Icons.arrow_back,
                    semanticLabel: 'Back',
                    background: GcColors.surface,
                    onPressed: () => context.canPop()
                        ? context.pop()
                        : context.go(Routes.welcome),
                  ),
                  SvgPicture.asset(
                    'assets/brand/gigconnect-lockup-color.svg',
                    height: GcSpace.s24,
                    semanticsLabel: 'GigConnect',
                  ),
                ],
              ),
              const SizedBox(height: GcSpace.s24),
              Text('How will you use GigConnect?', style: context.text.h1),
              const SizedBox(height: GcSpace.s24),
              _OptionCard(
                type: AccountType.student,
                selected: selected == AccountType.student,
                title: 'University student',
                description: 'Local or international. Find short-term and semester gigs.',
                icon: Icons.school_outlined,
                tileColour: GcColors.link,
                iconColour: GcColors.surface,
              ),
              const SizedBox(height: GcSpace.s12),
              _OptionCard(
                type: AccountType.poster,
                selected: selected == AccountType.poster,
                title: 'Job poster',
                description:
                    'Hire students for your café, shop, event or home.',
                icon: Icons.storefront_outlined,
                tileColour: GcColors.action,
                iconColour: GcColors.textOnInverse,
              ),
              const Spacer(),
              GcButton(
                label: 'Continue',
                onPressed: () => context.push(
                  selected == AccountType.student
                      ? Routes.signUpStudent
                      : Routes.signUpPoster,
                ),
              ),
              const SizedBox(height: GcSpace.s8),
              Center(
                child: TextButton(
                  onPressed: () => _showHelp(context),
                  child: Text(
                    'Need help?',
                    style: context.text.button.copyWith(color: GcColors.link),
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  void _showHelp(BuildContext context) {
    showModalBottomSheet<void>(
      context: context,
      // Size to the content and scroll on short screens or large font scales.
      isScrollControlled: true,
      backgroundColor: GcColors.surface,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(
          top: Radius.circular(GcLayout.sheetTopRadius),
        ),
      ),
      builder: (sheetContext) => SingleChildScrollView(
        child: SafeArea(
          child: Padding(
            padding: const EdgeInsets.all(GcLayout.pageInset),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    Text('Need help?', style: context.text.h2),
                    GcIconButton(
                      icon: Icons.close,
                      semanticLabel: 'Close',
                      onPressed: () => Navigator.of(sheetContext).pop(),
                    ),
                  ],
                ),
                const SizedBox(height: GcSpace.s16),
                Text(
                  'Choose university student to find gigs, whether you study locally or are an '
                  'international student. Choose job poster to hire students for a café, shop, '
                  'event, home or business.',
                  style: context.text.body,
                ),
                const SizedBox(height: GcSpace.s16),
                Text(
                  'You can go back and change your choice before continuing.',
                  style: context.text.bodySm.copyWith(
                    color: GcColors.textMuted,
                  ),
                ),
                const SizedBox(height: GcSpace.s24),
                GcButton(
                  label: 'Got it',
                  onPressed: () => Navigator.of(sheetContext).pop(),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}

class _OptionCard extends StatelessWidget {
  const _OptionCard({
    required this.type,
    required this.selected,
    required this.title,
    required this.description,
    required this.icon,
    required this.tileColour,
    required this.iconColour,
  });

  final AccountType type;
  final bool selected;
  final String title;
  final String description;
  final IconData icon;
  final Color tileColour;
  final Color iconColour;

  @override
  Widget build(BuildContext context) {
    return Semantics(
      selected: selected,
      inMutuallyExclusiveGroup: true,
      button: true,
      child: Material(
        color: GcColors.surface,
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(GcRadius.r20),
          side: BorderSide(
            color: selected ? GcColors.link : Colors.transparent,
            width: 2,
          ),
        ),
        child: InkWell(
          borderRadius: BorderRadius.circular(GcRadius.r20),
          onTap: () => context.read<AccountTypeCubit>().select(type),
          child: Padding(
            padding: const EdgeInsets.all(GcSpace.s16),
            child: Row(
              children: [
                Container(
                  width: 52,
                  height: 52,
                  decoration: BoxDecoration(
                    color: tileColour,
                    borderRadius: BorderRadius.circular(GcRadius.r20),
                  ),
                  child: Icon(icon, color: iconColour),
                ),
                const SizedBox(width: GcSpace.s16),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(title, style: context.text.title),
                      const SizedBox(height: GcSpace.s4),
                      Text(
                        description,
                        style: context.text.bodySm.copyWith(
                          color: GcColors.textMuted,
                        ),
                      ),
                    ],
                  ),
                ),
                const SizedBox(width: GcSpace.s12),
                Icon(
                  selected
                      ? Icons.radio_button_checked
                      : Icons.radio_button_unchecked,
                  color: selected ? GcColors.link : GcColors.placeholder,
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
