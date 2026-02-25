import 'package:flutter/material.dart';
import 'dart:io';
import 'tombol_custom.dart';
import 'border_gambar.dart';

class FaseHasilPotong extends StatelessWidget {
  final File gambarPotong;
  final VoidCallback onPotongUlang;
  final VoidCallback onMulaiPrediksi;

  const FaseHasilPotong({
    super.key,
    required this.gambarPotong,
    required this.onPotongUlang,
    required this.onMulaiPrediksi,
  });

  @override
  Widget build(BuildContext context) {
    return Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
            const Text(
                'Hasil\npotong gambar',
                textAlign: TextAlign.center,
                style: TextStyle(
                    fontSize: 24,
                    fontWeight: FontWeight.bold,
                ),
            ),
            const SizedBox(height: 20),
            BorderGambar(gambar: gambarPotong),
            const SizedBox(height: 40),
            TombolCustom(
                teks: 'Potong ulang',
                isPrimary: false,
                onPressed: () {
                    onPotongUlang();
                }
            ),
            const SizedBox(height: 16),
            TombolCustom(
                teks: 'Mulai Prediksi',
                onPressed: () {
                    onMulaiPrediksi();
                },
            )
        ],
    );
  }
}