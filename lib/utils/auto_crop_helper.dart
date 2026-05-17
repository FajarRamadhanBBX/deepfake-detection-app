import 'dart:io';
import 'dart:ui';
import 'dart:math';
import 'package:google_mlkit_face_detection/google_mlkit_face_detection.dart';
import 'package:image/image.dart' as img;
import 'package:path_provider/path_provider.dart';

class AutoCropHelper {
  // Parameter margin dihapus karena kita menggunakan rasio absolut MTCNN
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
      // MATEMATIKA MARGIN ASIMETRIS (MENIRU MTCNN)
      // ==========================================
      double width = boundingBox.width;
      double height = boundingBox.height;

      // 1. Terapkan margin asimetris
      double marginTop = height * 0.25;    // +25% ke atas (untuk rambut & background atas)
      double marginBottom = height * 0.15; // +15% ke bawah (untuk leher & batas rahang)
      double marginSides = width * 0.18;   // +18% ke kiri dan kanan (untuk telinga)

      // 2. Dapatkan koordinat batas kotak yang sudah diperlebar
      double newLeft = boundingBox.left - marginSides;
      double newTop = boundingBox.top - marginTop;
      double newRight = boundingBox.right + marginSides;
      double newBottom = boundingBox.bottom + marginBottom;

      // 3. Tentukan ukuran untuk membentuk Persegi (1:1)
      double newWidth = newRight - newLeft;
      double newHeight = newBottom - newTop;
      // Ambil sisi terpanjang agar wajah dan margin tidak terpotong saat dipaksa persegi
      double targetCropSize = max(newWidth, newHeight);

      // 4. Cari titik tengah dari kotak asimetris yang baru
      // Ini SANGAT PENTING: Pergeseran titik tengah ini memastikan margin atas
      // tetap lebih luas daripada margin bawah di dalam kotak persegi nanti.
      double centerX = newLeft + (newWidth / 2);
      double centerY = newTop + (newHeight / 2);

      // ==========================================
      // SAFETY CHECK: MENCEGAH OUT OF BOUNDS
      // ==========================================
      // Cari "jarak aman terpendek" dari titik tengah ke ke-empat sisi gambar asli
      double maxAllowedHalfSize = [
        centerX,
        centerY,
        originalImage.width - centerX,
        originalImage.height - centerY
      ].reduce(min);

      double halfSize = targetCropSize / 2;
      
      // Jika hasil perhitungan kotak ternyata melebihi batas resolusi gambar asli,
      // pangkas ukurannya secara merata agar muat (tanpa merusak bentuk persegi 1:1)
      if (halfSize > maxAllowedHalfSize) {
        halfSize = maxAllowedHalfSize;
      }

      int cropX = (centerX - halfSize).toInt();
      int cropY = (centerY - halfSize).toInt();
      int cropSize = (halfSize * 2).toInt();

      // Pastikan nilai tidak minus karena pembulatan ekstrem
      cropX = max(0, cropX);
      cropY = max(0, cropY);

      // Lakukan pemotongan piksel dengan ukuran yang dijamin persegi (1:1)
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