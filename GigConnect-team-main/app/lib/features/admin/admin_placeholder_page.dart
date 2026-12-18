import 'package:flutter/material.dart';

import '../../core/theme/app_theme.dart';
import '../../core/theme/tokens.g.dart';

/// A page of the agreed admin scope that is not built yet: its title and nothing else. It
/// keeps the sidebar item working until the page's own piece of work arrives.
class AdminPlaceholderPage extends StatelessWidget {
  const AdminPlaceholderPage({super.key, required this.title});

  final String title;

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.all(GcSpace.s32),
      child: Align(
        alignment: Alignment.topLeft,
        child: Text(title, style: context.text.h1),
      ),
    );
  }
}
