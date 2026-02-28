import 'package:flutter/material.dart';
import 'dart:io';
import 'tombol_custom.dart';
import 'border_gambar.dart';

class FasePotong extends StatelessWidget {
  final File gambar;
  final VoidCallback onTabManual;
  final VoidCallback onTabOtomatis;

  const FasePotong({super.key, required this.gambar, required this.onTabManual, required this.onTabOtomatis});

  @override
  Widget build(BuildContext context) {
    return SingleChildScrollView(
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          const SizedBox(height: 20),
          Text(
            'Potong pada bagian wajah\nseperti contoh',
            textAlign: TextAlign.center,
            style: TextStyle(fontSize: 20, fontWeight: FontWeight.w500),
          ),
          const SizedBox(height: 20),

          Row(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              BorderGambar(pathGambar: 'assets/images/Gambar_Awal.webp', lebar: 120, tinggi: 120),
              const Padding(
                padding: EdgeInsets.symmetric(horizontal: 16),
                child: Icon(Icons.arrow_right_alt_rounded, size: 32, color: Color(0xFF312E81)),
              ),
              BorderGambar(pathGambar: 'assets/images/Hasil_potong.webp', lebar: 120, tinggi: 120)
            ],
          ),
          const SizedBox(height: 40),
          
          const Text(
            'Gambar Kamu',
            style: TextStyle(fontSize: 16, fontWeight: FontWeight.w700),
          ),
          const SizedBox(height: 8),
          BorderGambar(gambar: gambar, lebar: 150, tinggi: 150),
          const SizedBox(height: 32),
          TombolCustom(
            teks: 'Potong Otomatis',
            onPressed: () {
              onTabOtomatis();
            },
          ),
          const SizedBox(height: 10),
          TombolCustom(
            teks: 'Potong Manual',
            isPrimary: false,
            onPressed: () {
              onTabManual();
            },
          )
        ],
      ),
    );
  }
}