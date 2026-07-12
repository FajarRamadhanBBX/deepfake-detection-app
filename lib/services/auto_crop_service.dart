import 'dart:io';
import 'dart:ui';
import 'dart:math';
import 'package:google_mlkit_face_detection/google_mlkit_face_detection.dart';
import 'package:image/image.dart' as img;
import 'package:path_provider/path_provider.dart';

class AutoCropService {
  static Future<File?> potongWajahOtomatis(File gambarAsli) async {
    final inputImage = InputImage.fromFile(gambarAsli);
    
    // Inisialisasi Pendeteksi Wajah
    final faceDetector = FaceDetector(
      options: FaceDetectorOptions(
        enableContours: false,
        enableLandmarks: false,
        performanceMode: FaceDetectorMode.fast,
      ),
    );

    try {
      // Cari wajah di dalam gambar
      final List<Face> faces = await faceDetector.processImage(inputImage);
      
      if (faces.isEmpty) {
        print("Wajah tidak terdeteksi!");
        faceDetector.close();
        return null;
      }

      // Ambil wajah pertama yang terdeteksi
      final Face face = faces.first;
      final Rect boundingBox = face.boundingBox;

      // Baca gambar asli menggunakan package 'image' untuk memotong pikselnya
      final bytes = await gambarAsli.readAsBytes();
      final decodedImage = img.decodeImage(bytes);
      if (decodedImage == null) {
        faceDetector.close();
        return null;
      }
      
      final originalImage = img.bakeOrientation(decodedImage);

      // ==========================================
      // MARGIN
      // ==========================================
      double width = boundingBox.width;
      double height = boundingBox.height;

      // Margin 11%
      double margin = 0.11;
      double newLeft = boundingBox.left - (width * margin);
      double newTop = boundingBox.top - (height * margin);
      double newRight = boundingBox.right + (width * margin);
      double newBottom = boundingBox.bottom + (height * margin);

      // Paksa Menjadi Persegi (Square)
      double newWidth = newRight - newLeft;
      double newHeight = newBottom - newTop;
      double size = max(newWidth, newHeight); // Ambil sisi terpanjang
      
      // Cari titik tengah kotak
      double centerX = newLeft + (newWidth / 2);
      double centerY = newTop + (newHeight / 2);
      
      // Koordinat kotak persegi sempurna
      int x1_sq = (centerX - size / 2).toInt();
      int y1_sq = (centerY - size / 2).toInt();
      int x2_sq = (centerX + size / 2).toInt();
      int y2_sq = (centerY + size / 2).toInt();

      // Batasi Koordinat ke Tepi Layar
      x1_sq = max(0, x1_sq);
      y1_sq = max(0, y1_sq);
      x2_sq = min(originalImage.width, x2_sq);
      y2_sq = min(originalImage.height, y2_sq);

      // Eksekusi Pemotongan
      int finalCropWidth = x2_sq - x1_sq;
      int finalCropHeight = y2_sq - y1_sq;

      // Pengecekan 
      if (finalCropWidth > 0 && finalCropHeight > 0) {
        final croppedImage = img.copyCrop(
          originalImage,
          x: x1_sq,
          y: y1_sq,
          width: finalCropWidth,
          height: finalCropHeight,
        );

        // Simpan hasil potongan ke file sementara
        final tempDir = await getTemporaryDirectory();
        final tempFile = File('${tempDir.path}/auto_crop_${DateTime.now().millisecondsSinceEpoch}.jpg');
        await tempFile.writeAsBytes(img.encodeJpg(croppedImage, quality: 90));

        faceDetector.close();
        return tempFile;
      } else {
        print("Koordinat potong tidak valid (di luar batas).");
        faceDetector.close();
        return null;
      }

    } catch (e) {
      print("Gagal potong otomatis: $e");
      faceDetector.close();
      return null;
    }
  }
}
