import 'dart:io';
import 'package:tflite_flutter/tflite_flutter.dart';
import 'package:image/image.dart' as img;

class MlHelper {
  static Interpreter? _interpreter;

  static Future<void> loadModel() async {
    if (_interpreter == null) {
      try {
        _interpreter = await Interpreter.fromAsset('assets/models/model_gabor_v1.tflite');
      } catch (e) {
        print('Error loading model: $e');
      }
    }
  }

  static Future<double?> prediksiDeepfake(File imageFile) async {
    if (_interpreter == null) {
      await loadModel();      
    }

    try {
      // baca gambar
      final bytesGambar = img.decodeImage(imageFile.readAsBytesSync());
      if (bytesGambar == null) {
        print('Error decoding image');
        return null;
      }

      // resize gambar ke 224x224
      final resizedGambar = img.copyResize(bytesGambar, width: 224, height: 224);

      // menyiapkan wadah tensor
      var input = List.generate(1, (i) => 
        List.generate(224, (j) => 
          List.generate(224, (k) => 
            List.filled(3, 0.0)
          )
        )
      );

      for (int y=0; y<224; y++) {
        for (int x=0; x<224; x++) {
          final pixel = resizedGambar.getPixel(x, y);
          input[0][y][x][0] = (pixel.r / 127.5) - 1; // Normalisasi ke range [-1, 1]
          input[0][y][x][1] = (pixel.g / 127.5) - 1;
          input[0][y][x][2] = (pixel.b / 127.5) - 1;
        }
      }

      var output = List.generate(1, (i) => List.filled(1, 0.0));

      _interpreter!.run(input, output);

      return output[0][0];
    } catch (e) {
      print('Error prediksi: $e');
      return null;
    }
  }
}