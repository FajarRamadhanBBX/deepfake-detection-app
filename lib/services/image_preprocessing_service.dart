import 'dart:io';
import 'dart:typed_data';
import 'package:image/image.dart' as img;

class ImagePreprocessingService {
  static List<dynamic>? preprocess(File imageFile) {
    try {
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
      // Karena kita butuh method reshape() di Float32List, kita bisa pakai property list dari tflite_flutter
      // Tapi karena ini murni Dart, reshape() itu extension dari tflite_flutter.
      // Jika kita tidak import tflite_flutter di sini, kita tidak punya reshape().
      // Solusinya adalah membiarkan array tetap 1D dan biarkan caller yang melakukan reshape
      // Atau kita return List<List<List<List<double>>>> manual.
      // Cara terbaik: return inputBuffer saja, dan helper model yang melakukan reshape,
      // ATAU import tflite_flutter di sini untuk menggunakan extension reshape.
      // Mari kita lakukan hal yang sama seperti sebelumnya (import tflite_flutter atau biarkan model helper yang reshape)
      // Sebaiknya service ini independen, return Float32List saja.
      return [inputBuffer]; // Return in a list to indicate success, but reshape will be done in model helper
    } catch (e) {
      print('Error preprocessing image: $e');
      return null;
    }
  }

  static Float32List? preprocessToFloat32List(File imageFile) {
    try {
      var bytesGambar = img.decodeImage(imageFile.readAsBytesSync());
      if (bytesGambar == null) {
        print('Error decoding image');
        return null;
      }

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
          inputBuffer[pixelIndex++] = (pixel.r / 127.5) - 1.0; 
          inputBuffer[pixelIndex++] = (pixel.g / 127.5) - 1.0;
          inputBuffer[pixelIndex++] = (pixel.b / 127.5) - 1.0;
        }
      }

      return inputBuffer;
    } catch (e) {
      print('Error preprocessing image: $e');
      return null;
    }
  }
}
