import 'dart:io'; 
import 'dart:typed_data'; // Wajib ditambahkan untuk Float32List
import 'package:tflite_flutter/tflite_flutter.dart';
import 'package:image/image.dart' as img;

class MlHelper {
  static Interpreter? _interpreter;

  static Future<void> loadModel() async {
    if (_interpreter == null) {
      try {
        _interpreter = await Interpreter.fromAsset('assets/models/model_gabor.tflite');
      } catch (e) {
        print('Error loading model: $e');
      }
    }
  }

  static Future<PredictionResult?> prediksiDeepfake(File imageFile, {bool hitungWaktu = false}) async {
    if (_interpreter == null) {
      await loadModel();
    }

    try {
      final stopwatch = Stopwatch();
      if (hitungWaktu) stopwatch.start();

      // Baca gambar menjadi deretan bytes
      var bytesGambar = img.decodeImage(imageFile.readAsBytesSync());
      if (bytesGambar == null) {
        print('Error decoding image');
        return null;
      }

      // Memperbaiki ukuran gambar menggunakan Bilinear
      final resizedGambar = img.copyResize(
        bytesGambar, 
        width: 224, 
        height: 224,
        interpolation: img.Interpolation.linear 
      );

      var inputBuffer = Float32List(1 * 224 * 224 * 3);
      int pixelIndex = 0;

      for (int y = 0; y < 224; y++) {
        for (int x = 0; x < 224; x++) {
          final pixel = resizedGambar.getPixel(x, y);
          // Normalisasi warna dari [0, 255] ke [-1.0, 1.0] (RGB)
          inputBuffer[pixelIndex++] = (pixel.r / 127.5) - 1.0; 
          inputBuffer[pixelIndex++] = (pixel.g / 127.5) - 1.0;
          inputBuffer[pixelIndex++] = (pixel.b / 127.5) - 1.0;
        }
      }

      // Mengubah bentuk array 1D menjadi 4D [1, 224, 224, 3] sesuai arsitektur model
      var input = inputBuffer.reshape([1, 224, 224, 3]);

      // Menyiapkan wadah output (karena output berupa FC(1) + Sigmoid)
      var output = List.generate(1, (i) => List.filled(1, 0.0));

      // Eksekusi Prediksi
      _interpreter!.run(input, output);

      if (hitungWaktu) stopwatch.stop();

      return PredictionResult(
        confidence: output[0][0], // Nilai probabilitas (0.0 - 1.0) dari Sigmoid
        timeElapsed: hitungWaktu ? stopwatch.elapsedMilliseconds : null,
      );
    } catch (e) {
      print('Error prediksi: $e');
      return null;
    }
  }
}

class PredictionResult {
  final double confidence;
  final int? timeElapsed;

  PredictionResult({required this.confidence, this.timeElapsed});
}