import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';

import '../theme/tokens.g.dart';
import 'photo_picker.dart';

/// Asks where the photo should come from. Phones offer the camera or the library; a
/// browser has only its file chooser. Null when the user closes the sheet.
Future<PhotoSource?> choosePhotoSource(BuildContext context) async {
  if (kIsWeb) return PhotoSource.library;
  return showModalBottomSheet<PhotoSource>(
    context: context,
    backgroundColor: GcColors.surface,
    builder: (context) => SafeArea(
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          ListTile(
            leading: const Icon(Icons.photo_camera_outlined),
            title: const Text('Take a photo'),
            onTap: () => Navigator.pop(context, PhotoSource.camera),
          ),
          ListTile(
            leading: const Icon(Icons.photo_library_outlined),
            title: const Text('Choose from library'),
            onTap: () => Navigator.pop(context, PhotoSource.library),
          ),
        ],
      ),
    ),
  );
}
