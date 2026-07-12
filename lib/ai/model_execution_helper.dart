import 'dart:typed_data';
import 'package:tflite_flutter/tflite_flutter.dart';

class ModelExecutionHelper {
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

  static Future<PredictionResult?> prediksiDeepfake(Float32List inputBuffer, {bool hitungWaktu = false}) async {
    if (_interpreter == null) {
      await loadModel();
    }

    try {
      final stopwatch = Stopwatch();
      if (hitungWaktu) stopwatch.start();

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
