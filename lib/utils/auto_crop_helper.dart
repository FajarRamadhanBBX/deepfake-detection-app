import 'dart:io';
import 'dart:math';
import 'dart:typed_data'; // <--- Tambahan untuk menangani tipe data byte (Uint8List)
import 'package:flutter/foundation.dart';
import 'package:image/image.dart' as img;
import 'package:path_provider/path_provider.dart';
import 'mtcnn_native_helper.dart'; // Menghubungkan ke Native Android

class AutoCropHelper {
  
  static Future<File?> potongWajahOtomatis(File gambarAsli) async {
    // 1. Deteksi koordinat wajah menggunakan MTCNN
    List<Map<String, int>> faces = await MtcnnNativeHelper.detectFaces(gambarAsli.path);

    if (faces.isEmpty) {
      print("Wajah tidak terdeteksi oleh MTCNN!");
      return null;
    }

    // Ambil wajah paling dominan (wajah pertama)
    var face = faces.first;
    int x = face['left']!;
    int y = face['top']!;
    int w = face['width']!;
    int h = face['height']!;

    // 2. Baca file menjadi Uint8List, lalu kirim ke Isolate (Thread terpisah)
    final Uint8List bytes = await gambarAsli.readAsBytes(); // Memastikan tipe datanya Uint8List
    
    final cropData = {
      'bytes': bytes,
      'x': x,
      'y': y,
      'w': w,
      'h': h,
    };

    // Menerima kembalian berupa Uint8List dari Isolate
    final Uint8List? croppedBytes = await compute(_prosesCropDiIsolate, cropData);

    if (croppedBytes == null) return null;

    // 3. Simpan hasil potongan ke file sementara
    final tempDir = await getTemporaryDirectory();
    final tempFile = File('${tempDir.path}/auto_crop_${DateTime.now().millisecondsSinceEpoch}.jpg');
    await tempFile.writeAsBytes(croppedBytes);

    return tempFile;
  }

  // ==============================================================
  // FUNGSI ISOLATE: Berjalan di background agar tidak memberatkan UI
  // Pastikan parameter yang diterima dan dikembalikan adalah Uint8List
  // ==============================================================
  static Uint8List? _prosesCropDiIsolate(Map<String, dynamic> data) {
    // Casting eksplisit ke Uint8List
    final Uint8List bytes = data['bytes'] as Uint8List;
    final int x = data['x'];
    final int y = data['y'];
    final int w = data['w'];
    final int h = data['h'];

    img.Image? decodedImage = img.decodeImage(bytes);
    if (decodedImage == null) return null;
    
    // Kembalikan orientasi gambar jika metadata kamera memutarnya
    decodedImage = img.bakeOrientation(decodedImage);

    // Menerapkan margin 0.15 secara asimetris
    int marginX = (w * 0.15).round();
    int marginY = (h * 0.15).round();

    // Kalkulasi batas baru dengan pengamanan Out of Bounds
    int finalX = max(0, x - marginX);
    int finalY = max(0, y - marginY);
    int finalW = min(decodedImage.width - finalX, w + (2 * marginX));
    int finalH = min(decodedImage.height - finalY, h + (2 * marginY));

    // Eksekusi potong piksel
    final croppedImage = img.copyCrop(
      decodedImage,
      x: finalX,
      y: finalY,
      width: finalW,
      height: finalH,
    );

    // encodeJpg mengembalikan Uint8List, langsung kita lempar balik ke Thread Utama
    return img.encodeJpg(croppedImage, quality: 90);
  }
}