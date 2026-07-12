import 'package:flutter/material.dart';

class LabelingService {
  static bool isPalsu(double skorPrediksi) {
    return skorPrediksi >= 0.4;
  }

  static String getTeksHasil(double skorPrediksi) {
    final bool palsu = isPalsu(skorPrediksi);
    double persentase;

    if (palsu) {
      // Skor 0.4 - 1.0 dikonversi ke 50% - 100%
      persentase = 50.0 + ((skorPrediksi - 0.4) / 0.6) * 50.0;
    } else {
      // Skor 0.0 - 0.4 dikonversi ke 100% - 50% (semakin kecil skor, semakin yakin itu asli)
      persentase = 100.0 - ((skorPrediksi / 0.4) * 50.0);
    }

    persentase = persentase.clamp(50.0, 100.0);

    return palsu
        ? "(${persentase.toStringAsFixed(2)}%) DEEPFAKE"
        : "(${persentase.toStringAsFixed(2)}%) ASLI";
  }

  static Color getWarnaHasil(double skorPrediksi) {
    final bool palsu = isPalsu(skorPrediksi);
    return palsu
        ? const Color.fromARGB(215, 229, 56, 53) 
        : const Color.fromARGB(215, 67, 160, 72);
  }

  static String getPesanShare(double skorPrediksi) {
    final String label = isPalsu(skorPrediksi) ? "Deepfake" : "Asli";
    return 'Saya baru saja mendeteksi foto ini menggunakan Aplikasi Pendeteksi Deepfake! Hasilnya: $label.';
  }
}
