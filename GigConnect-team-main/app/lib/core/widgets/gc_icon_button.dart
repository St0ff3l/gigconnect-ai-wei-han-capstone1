import 'package:flutter/material.dart';

import '../theme/tokens.g.dart';

/// IconButton from branding/guidelines.md §7: 44 × 44 circle. Icon-only, so it needs a label.
class GcIconButton extends StatelessWidget {
  const GcIconButton({
    super.key,
    required this.icon,
    required this.semanticLabel,
    required this.onPressed,
    this.background = GcColors.background,
    this.foreground = GcColors.text,
  });

  final IconData icon;
  final String semanticLabel;
  final VoidCallback onPressed;
  final Color background;
  final Color foreground;

  @override
  Widget build(BuildContext context) {
    return Semantics(
      button: true,
      label: semanticLabel,
      child: Material(
        color: background,
        shape: const CircleBorder(),
        child: InkWell(
          customBorder: const CircleBorder(),
          onTap: onPressed,
          child: SizedBox.square(
            dimension: 44,
            child: Icon(icon, color: foreground, size: GcSpace.s24),
          ),
        ),
      ),
    );
  }
}
