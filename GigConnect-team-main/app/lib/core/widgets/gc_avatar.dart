import 'package:flutter/material.dart';

import '../theme/app_theme.dart';
import '../theme/tokens.g.dart';

/// The round profile picture of screens 17 and 29: the photo, or the initials in mint on
/// ink, with a blue tick when the account is verified.
class GcAvatar extends StatelessWidget {
  const GcAvatar({
    super.key,
    required this.name,
    this.photoUrl,
    this.verified = false,
    this.size = 96,
  });

  final String name;
  final String? photoUrl;
  final bool verified;
  final double size;

  static String initialsOf(String name) {
    final words = name.trim().split(RegExp(r'\s+')).where((w) => w.isNotEmpty);
    return words.take(2).map((w) => w[0].toUpperCase()).join();
  }

  @override
  Widget build(BuildContext context) {
    final initials = Center(
      child: Text(
        initialsOf(name),
        style: context.text.h1.copyWith(
          color: GcColors.action,
          fontSize: size * 0.3,
        ),
      ),
    );
    return Semantics(
      label: verified ? 'Photo of $name, verified' : 'Photo of $name',
      image: true,
      // The initials would otherwise be read out after the label.
      excludeSemantics: true,
      child: SizedBox.square(
        dimension: size,
        child: Stack(
          children: [
            ClipOval(
              child: Container(
                width: size,
                height: size,
                color: GcColors.surfaceInverse,
                child: photoUrl == null
                    ? initials
                    : Image.network(
                        photoUrl!,
                        fit: BoxFit.cover,
                        // The link is pre-signed for 5 minutes; fall back to the initials.
                        errorBuilder: (_, _, _) => initials,
                      ),
              ),
            ),
            if (verified)
              Positioned(
                right: 0,
                bottom: 0,
                child: Container(
                  width: size * 0.33,
                  height: size * 0.33,
                  decoration: BoxDecoration(
                    color: GcColors.link,
                    shape: BoxShape.circle,
                    border: Border.all(color: GcColors.surface, width: 3),
                  ),
                  child: Icon(
                    Icons.check,
                    size: size * 0.18,
                    color: GcColors.surface,
                  ),
                ),
              ),
          ],
        ),
      ),
    );
  }
}
