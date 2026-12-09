import 'dart:io';

import 'package:image_picker/image_picker.dart';

class CameraService {
  CameraService({ImagePicker? imagePicker})
    : _imagePicker = imagePicker ?? ImagePicker();

  final ImagePicker _imagePicker;

  Future<File?> tomarFoto() async {
    final XFile? image = await _imagePicker.pickImage(
      source: ImageSource.camera,
    );
    return image == null ? null : File(image.path);
  }
}
