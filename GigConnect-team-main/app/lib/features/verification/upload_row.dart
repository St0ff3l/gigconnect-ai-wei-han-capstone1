import 'package:flutter/material.dart';

import '../../core/theme/app_theme.dart';
import '../../core/theme/tokens.g.dart';
import '../../core/widgets/gc_button.dart';

enum UploadRowState { empty, uploading, uploaded }

/// A photo the user has to add (design/ui-reference s04, s05): an icon tile, the
/// document's name, and "Add" until a photo is there, then "Change" (UI-09).
class UploadRow extends StatelessWidget {
  const UploadRow({
    super.key,
    required this.icon,
    required this.title,
    required this.hint,
    required this.state,
    this.onTap,
  });

  final IconData icon;
  final String title;

  /// What the photo should show, while none is chosen.
  final String hint;
  final UploadRowState state;

  /// Null while a request is running.
  final VoidCallback? onTap;

  @override
  Widget build(BuildContext context) {
    final uploaded = state == UploadRowState.uploaded;
    return Container(
      padding: const EdgeInsets.all(GcSpace.s16),
      decoration: BoxDecoration(
        color: GcColors.surface,
        borderRadius: BorderRadius.circular(GcRadius.r20),
      ),
      child: Row(
        children: [
          Container(
            width: 52,
            height: 52,
            decoration: BoxDecoration(
              color: uploaded ? GcColors.successSoft : GcColors.infoSoft,
              borderRadius: BorderRadius.circular(GcRadius.r20),
            ),
            child: state == UploadRowState.uploading
                ? const Padding(
                    padding: EdgeInsets.all(GcSpace.s16),
                    child: CircularProgressIndicator(
                      strokeWidth: 2,
                      color: GcColors.link,
                    ),
                  )
                : Icon(
                    uploaded ? Icons.check_circle : icon,
                    color: uploaded ? GcColors.successText : GcColors.link,
                  ),
          ),
          const SizedBox(width: GcSpace.s16),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(title, style: context.text.title),
                Text(
                  switch (state) {
                    UploadRowState.empty => hint,
                    UploadRowState.uploading => 'Uploading…',
                    UploadRowState.uploaded => 'Uploaded',
                  },
                  style: context.text.bodySm.copyWith(
                    color: GcColors.textMuted,
                  ),
                ),
              ],
            ),
          ),
          const SizedBox(width: GcSpace.s8),
          // The label alone would be the same on every row.
          if (state == UploadRowState.empty)
            Semantics(
              label: 'Add $title',
              button: true,
              excludeSemantics: true,
              onTap: onTap,
              child: GcSmallButton(
                label: 'Add',
                icon: Icons.photo_camera_outlined,
                onPressed: onTap,
              ),
            )
          else if (uploaded)
            Semantics(
              label: 'Change $title',
              button: true,
              excludeSemantics: true,
              onTap: onTap,
              child: TextButton(
                onPressed: onTap,
                style: TextButton.styleFrom(
                  foregroundColor: GcColors.link,
                  textStyle: context.text.label,
                  minimumSize: const Size(44, 44),
                ),
                child: const Text('Change'),
              ),
            ),
        ],
      ),
    );
  }
}
