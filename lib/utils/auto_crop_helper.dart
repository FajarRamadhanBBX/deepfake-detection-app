import 'dart:io';
import 'dart:math';
import 'dart:ui';
import 'package:google_mlkit_face_detection/google_mlkit_face_detection.dart';
import 'package:image/image.dart' as img;
import 'package:path_provider/path_provider.dart';

class AutoCropHelper {
  static Future<File?> potongWajahOtomatis(File gambarAsli, {double margin = 0.1}) async {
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
        return null;
      }

      // Ambil wajah pertama yang terdeteksi
      final Face face = faces.first;
      final Rect boundingBox = face.boundingBox;

      // Baca gambar asli menggunakan package 'image' untuk memotong pikselnya
      final bytes = await gambarAsli.readAsBytes();
      final decodedImage = img.decodeImage(bytes);
      if (decodedImage == null) return null;
      
      final originalImage = img.bakeOrientation(decodedImage);

      // Matematika 
      double faceSize = max(boundingBox.width, boundingBox.height);
      
      // Terapkan perhitungan margin yang diminta
      double targetSize = faceSize * (1 + margin);

      // Cari titik tengah wajah yang presisi
      double centerX = boundingBox.left + (boundingBox.width / 2);
      double centerY = boundingBox.top + (boundingBox.height / 2);

      // 5. buat Rasio Persegi 1:1
      // Cari "jarak aman terpendek" dari titik tengah wajah ke ke-empat sisi gambar asli
      double maxAllowedHalfSize = [
        centerX,
        centerY,
        originalImage.width - centerX,
        originalImage.height - centerY
      ].reduce(min);

      double halfSize = targetSize / 2;
      
      // Jika margin yang diatur ternyata terlalu besar hingga menabrak tepi gambar,
      // pangkas setengah-ukurannya agar PAS di batas aman (tanpa merusak bentuk persegi)
      if (halfSize > maxAllowedHalfSize) {
        halfSize = maxAllowedHalfSize;
      }

      int cropX = (centerX - halfSize).toInt();
      int cropY = (centerY - halfSize).toInt();
      int cropSize = (halfSize * 2).toInt();

      // Lakukan pemotongan piksel dengan ukuran yang dijamin persegi!
      final croppedImage = img.copyCrop(
        originalImage,
        x: cropX,
        y: cropY,
        width: cropSize,
        height: cropSize,
      );

      // Simpan hasil potongan ke file sementara
      final tempDir = await getTemporaryDirectory();
      final tempFile = File('${tempDir.path}/auto_crop_${DateTime.now().millisecondsSinceEpoch}.jpg');
      await tempFile.writeAsBytes(img.encodeJpg(croppedImage, quality: 90));

      faceDetector.close(); // Tutup memori detektor
      return tempFile;

    } catch (e) {
      print("Gagal potong otomatis: $e");
      faceDetector.close();
      return null;
    }
  }
}