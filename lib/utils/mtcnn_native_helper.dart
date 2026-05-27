import 'package:flutter/services.dart';

class MtcnnNativeHelper {
  static const MethodChannel _channel = MethodChannel('com.example.deepfake_detection_app/mtcnn');

  /// Meminta native Android untuk mendeteksi wajah dari gambar.
  /// Mengembalikan daftar koordinat wajah dalam bentuk List of Maps.
  static Future<List<Map<String, int>>> detectFaces(String imagePath) async {
    try {
      final List<dynamic> result = await _channel.invokeMethod('detectFaces', {
        'imagePath': imagePath,
      });
      
      return result.map((e) => Map<String, int>.from(e)).toList();
    } on PlatformException catch (e) {
      print("Error MTCNN Native: '${e.message}'.");
      return [];
    }
  }
}