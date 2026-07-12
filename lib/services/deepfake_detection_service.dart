import 'dart:io';
import 'package:flutter/material.dart';

import '../ai/model_execution_helper.dart';
import '../screens/halaman_hasil_deteksi.dart';
import 'image_preprocessing_service.dart';
import 'labeling_service.dart';

class DeepfakeDetectionService {
  static Future<void> mulaiDeteksi({
    required BuildContext context,
    required File gambarAsli,
    required File gambarPotong,
    required bool hitungWaktu,
    required Function(bool) onLoadingStatusChanged,
    required Function() onReset,
  }) async {
    // 1. Nyalakan loading
    onLoadingStatusChanged(true);

    // 2. Lakukan Pra-pemrosesan
    final inputBuffer = ImagePreprocessingService.preprocessToFloat32List(gambarPotong);
    
    if (inputBuffer == null) {
      if (context.mounted) {
        onLoadingStatusChanged(false);
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(content: Text('Gagal memproses gambar.'))
        );
      }
      return;
    }

    // 3. Eksekusi Model
    final PredictionResult? hasilPrediksi = await ModelExecutionHelper.prediksiDeepfake(inputBuffer, hitungWaktu: hitungWaktu);

    if (!context.mounted) return;
    
    // 4. Matikan loading
    onLoadingStatusChanged(false);

    if (hasilPrediksi != null) {
      // 5. Resolusi Label dan Warna
      final String teksHasil = LabelingService.getTeksHasil(hasilPrediksi.confidence);
      final Color warnaHasil = LabelingService.getWarnaHasil(hasilPrediksi.confidence);
      final String pesanShare = LabelingService.getPesanShare(hasilPrediksi.confidence);

      // 6. Pindah Halaman
      final bool? inginReset = await Navigator.push(
        context,
        MaterialPageRoute(
          builder: (context) => HalamanHasilPrediksi(
            gambarAsli: gambarAsli,
            gambarPotong: gambarPotong,
            teksHasil: teksHasil,
            warnaHasil: warnaHasil,
            pesanShare: pesanShare,
            waktuPrediksi: hasilPrediksi.timeElapsed,
            tampilkanWaktu: hitungWaktu,
          ),
        ),
      );

      // Jika pengguna menekan "Deteksi Gambar Lain", kita panggil onReset
      if (inginReset == true) {
        onReset();
      }
    } else {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Gagal memprediksi gambar. Coba lagi.'))
      );
    }
  }
}
