import 'dart:typed_data';

import 'package:image_picker/image_picker.dart';

/// A photo the user chose, ready to upload.
class PickedPhoto {
  const PickedPhoto({required this.bytes, required this.name});

  final Uint8List bytes;
  final String name;

  /// Read from the first bytes, like the API does; null when it is neither JPEG nor PNG.
  String? get contentType {
    bool startsWith(List<int> signature) =>
        bytes.length >= signature.length &&
        Iterable<int>.generate(signature.length)
            .every((i) => bytes[i] == signature[i]);
    if (startsWith(const [0xFF, 0xD8, 0xFF])) return 'image/jpeg';
    if (startsWith(const [0x89, 0x50, 0x4E, 0x47])) return 'image/png';
    return null;
  }

  /// Uploads are JPEG or PNG, up to 10 MB (leader decision D6, 16 Nov 2026).
  static const maxBytes = 10 * 1024 * 1024;
  bool get isAccepted => contentType != null && bytes.length <= maxBytes;
}

enum PhotoSource { camera, library }

/// Where photos come from. Tests pass a fake.
abstract interface class PhotoPicker {
  /// Null when the user cancels.
  Future<PickedPhoto?> pick(PhotoSource source, {bool selfie = false});
}

class DevicePhotoPicker implements PhotoPicker {
  const DevicePhotoPicker();

  @override
  Future<PickedPhoto?> pick(PhotoSource source, {bool selfie = false}) async {
    final file = await ImagePicker().pickImage(
      source: source == PhotoSource.camera
          ? ImageSource.camera
          : ImageSource.gallery,
      preferredCameraDevice: selfie ? CameraDevice.front : CameraDevice.rear,
      // Keeps phone photos well under the 10 MB limit while leaving text readable.
      maxWidth: 2400,
      maxHeight: 2400,
      imageQuality: 88,
    );
    if (file == null) return null;
    return PickedPhoto(bytes: await file.readAsBytes(), name: file.name);
  }
}
