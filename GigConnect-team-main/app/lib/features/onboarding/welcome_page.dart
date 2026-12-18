import 'package:flutter/material.dart';
import 'package:flutter_svg/flutter_svg.dart';
import 'package:go_router/go_router.dart';

import '../../core/router/routes.dart';
import '../../core/theme/app_theme.dart';
import '../../core/theme/tokens.g.dart';
import '../../core/widgets/gc_button.dart';

/// Design screen 01 (design/exports/student/01-welcome.png).
///
/// The reversed lockup for ink backgrounds is not in branding/logo yet
/// (guidelines §2), so this screen shows the app-icon mark only.
class WelcomePage extends StatelessWidget {
  const WelcomePage({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: GcColors.surfaceInverse,
      body: SafeArea(
        child: Padding(
          padding: const EdgeInsets.all(GcLayout.pageInset),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              // The icon file is a full-bleed square, as the stores need it; the app rounds it.
              ClipRRect(
                borderRadius: BorderRadius.circular(GcRadius.r12),
                child: SvgPicture.asset(
                  'assets/brand/gigconnect-app-icon.svg',
                  width: 44,
                  semanticsLabel: 'GigConnect',
                ),
              ),
              const Spacer(),
              // The Figma headline is 38/44 bold, which is the `balance` token.
              Text(
                'Gigs that fit your week.',
                style: context.text.balance.copyWith(
                  color: GcColors.textOnInverse,
                ),
              ),
              const SizedBox(height: GcSpace.s16),
              Text(
                'Short-term and semester jobs, verified and paid in the app.',
                style: context.text.body.copyWith(
                  color: GcColors.textOnInverse,
                ),
              ),
              const SizedBox(height: GcSpace.s32),
              GcButton(
                label: 'Get started',
                onPressed: () => context.push(Routes.accountType),
              ),
              const SizedBox(height: GcSpace.s16),
              Center(
                child: TextButton(
                  onPressed: () => context.push(Routes.logIn),
                  child: Text(
                    'I have an account',
                    style: context.text.button.copyWith(
                      color: GcColors.textOnInverse,
                    ),
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
