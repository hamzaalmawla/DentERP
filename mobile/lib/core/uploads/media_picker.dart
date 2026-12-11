import 'package:flutter/services.dart';
import 'package:image_picker/image_picker.dart';

/// Where the user takes the image from.
enum MediaSource { camera, gallery }

/// Opens the camera or the gallery and returns the path of the chosen image, or null when
/// the user cancelled. Throws [CameraPermissionDeniedException] when the camera is not
/// allowed. The file is the picker's temporary copy; the upload queue keeps its
/// own compressed copy in app storage, so nothing is written to the gallery.
abstract class MediaPicker {
  Future<String?> pick(MediaSource source);
}

/// [MediaPicker] on image_picker. The camera permission is asked by the system the first
/// time; the explanation shown when it is refused is `uploadsCameraPermissionDenied`.
class ImagePickerMediaPicker implements MediaPicker {
  ImagePickerMediaPicker([ImagePicker? picker]) : _picker = picker ?? ImagePicker();

  final ImagePicker _picker;

  @override
  Future<String?> pick(MediaSource source) async {
    try {
      final file = await _picker.pickImage(
        source: source == MediaSource.camera ? ImageSource.camera : ImageSource.gallery,
        requestFullMetadata: false,
      );
      return file?.path;
    } on PlatformException catch (e) {
      if (e.code == 'camera_access_denied') throw const CameraPermissionDeniedException();
      rethrow;
    }
  }
}

/// The user refused the camera; show `uploadsCameraPermissionDenied`.
class CameraPermissionDeniedException implements Exception {
  const CameraPermissionDeniedException();
}
