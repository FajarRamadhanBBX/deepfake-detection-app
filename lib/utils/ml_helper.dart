import 'dart:io'; // For timing calculations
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

      // 1. Baca gambar
      var bytesGambar = img.decodeImage(imageFile.readAsBytesSync());
      if (bytesGambar == null) {
        print('Error decoding image');
        return null;
      }

      // 2. PERBAIKAN EXIF: Pastikan gambar tegak (tidak miring 90 derajat)
      bytesGambar = img.bakeOrientation(bytesGambar);

      // 3. PERBAIKAN RESIZE: Gunakan Bilinear agar pinggiran tidak bergerigi
      final resizedGambar = img.copyResize(
        bytesGambar, 
        width: 224, 
        height: 224,
        interpolation: img.Interpolation.linear // <-- Kunci penting!
      );

      // Menyiapkan wadah tensor
      var input = List.generate(1, (i) => 
        List.generate(224, (j) => 
          List.generate(224, (k) => 
            List.filled(3, 0.0)
          )
        )
      );

      for (int y = 0; y < 224; y++) {
        for (int x = 0; x < 224; x++) {
          final pixel = resizedGambar.getPixel(x, y);
          input[0][y][x][0] = (pixel.r / 127.5) - 1.0; 
          input[0][y][x][1] = (pixel.g / 127.5) - 1.0;
          input[0][y][x][2] = (pixel.b / 127.5) - 1.0;
        }
      }

      var output = List.generate(1, (i) => List.filled(1, 0.0));

      _interpreter!.run(input, output);

      if (hitungWaktu) stopwatch.stop();

      return PredictionResult(
        confidence: output[0][0],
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