import 'package:flutter/material.dart';
import 'package:image_cropper/image_cropper.dart';
import 'dart:io';

class ImageCropperHelper {
  // Fungsi ini menerima path gambar asli, dan mengembalikan File gambar yang sudah dipotong (atau null jika dibatalkan)
  static Future<File?> potongManual(String sourcePath) async {
    final croppedFile = await ImageCropper().cropImage(
      sourcePath: sourcePath,
      uiSettings: [
        AndroidUiSettings(
          toolbarTitle: 'Potong Manual',
          toolbarColor: const Color(0xFF312E81),
          toolbarWidgetColor: Colors.white,
          // hideBottomControls: true,
          showCropGrid: true,
          cropGridColor: Colors.white,
          initAspectRatio: CropAspectRatioPreset.square,
          lockAspectRatio: true,
          aspectRatioPresets: [
            CropAspectRatioPreset.square,
          ],
        ),
      ],
    );

    // Jika user menekan tombol centang (selesai memotong)
    if (croppedFile != null) {
      return File(croppedFile.path);
    }
    
    // Jika user menekan tombol back/batal
    return null;
  }
}