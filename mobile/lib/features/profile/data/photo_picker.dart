import 'dart:typed_data';

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:image_picker/image_picker.dart';
import 'package:omeo/features/meals/data/photo_compressor.dart';

/// Origine d'une photo choisie par l'utilisateur.
enum PhotoOrigin { camera, gallery }

/// Choix d'une photo sur l'appareil (avatar, capture jointe au support).
/// Jamais simulé, même en flavor mock : seul l'envoi l'est.
abstract interface class PhotoPicker {
  /// Photo compressée en JPEG (EXIF retiré), ou `null` si l'utilisateur
  /// annule.
  Future<Uint8List?> pick(PhotoOrigin origin);
}

final class DevicePhotoPicker implements PhotoPicker {
  const DevicePhotoPicker();

  @override
  Future<Uint8List?> pick(PhotoOrigin origin) async {
    final file = await ImagePicker().pickImage(
      source: origin == PhotoOrigin.camera
          ? ImageSource.camera
          : ImageSource.gallery,
      requestFullMetadata: false,
    );
    if (file == null) return null;
    return compressPhoto(await file.readAsBytes());
  }
}

final Provider<PhotoPicker> photoPickerProvider = Provider(
  (ref) => const DevicePhotoPicker(),
);
