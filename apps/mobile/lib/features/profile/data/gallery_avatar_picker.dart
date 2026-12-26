import 'dart:io';

import 'package:flutter/services.dart';
import 'package:image_picker/image_picker.dart';
import 'package:injectable/injectable.dart';

import '../domain/avatar_picker.dart';

@LazySingleton(as: AvatarPicker)
class GalleryAvatarPicker implements AvatarPicker {
  GalleryAvatarPicker({@ignoreParam ImagePicker? picker})
    : _picker = picker ?? ImagePicker();

  final ImagePicker _picker;

  @override
  Future<Uint8List?> pick(AvatarSource source) async {
    // Shrunk here already so a 48-megapixel photo never reaches the decoder.
    try {
      final file = await _picker.pickImage(
        source: switch (source) {
          AvatarSource.camera => ImageSource.camera,
          AvatarSource.library => ImageSource.gallery,
        },
        preferredCameraDevice: CameraDevice.front,
        maxWidth: 1024,
        maxHeight: 1024,
        // Only the pixels are needed. With the default (true) iOS asks for
        // access to the whole photo library; false keeps the system picker,
        // which needs no permission.
        requestFullMetadata: false,
      );
      if (file == null) return null;
      final bytes = await file.readAsBytes();
      await _drop(file.path);
      return bytes;
    } on PlatformException {
      // Camera refused or missing: same as backing out.
      return null;
    }
  }

  /// The picker leaves its copy of the photo in the app's temporary folder.
  Future<void> _drop(String path) async {
    try {
      await File(path).delete();
    } on FileSystemException {
      // Already gone, or the OS will empty that folder later.
    }
  }
}
