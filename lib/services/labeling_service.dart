import 'package:flutter/material.dart';

class LabelingService {
  static bool isPalsu(double skorPrediksi) {
    return skorPrediksi >= 0.5;
  }

  static String getTeksHasil(double skorPrediksi) {
    final bool palsu = isPalsu(skorPrediksi);
    return palsu
        ? "(${(skorPrediksi * 100).toStringAsFixed(2)}%) PALSU"
        : "(${(100 - skorPrediksi * 100).toStringAsFixed(2)}%) ASLI";
  }

  static Color getWarnaHasil(double skorPrediksi) {
    final bool palsu = isPalsu(skorPrediksi);
    return palsu
        ? const Color.fromARGB(215, 229, 56, 53) 
        : const Color.fromARGB(215, 67, 160, 72);
  }

  static String getPesanShare(double skorPrediksi) {
    final String label = isPalsu(skorPrediksi) ? "Palsu (Deepfake)" : "Asli (Real)";
    return 'Saya baru saja mendeteksi foto ini menggunakan Aplikasi Pendeteksi Deepfake! Hasilnya: $label.';
  }
}
