import 'package:flutter/material.dart';
import 'dart:io';

class BorderGambar extends StatelessWidget {
  final File? gambar;
  final String? pathGambar;

  final double lebar;
  final double tinggi;

  const BorderGambar({
    super.key,
    this.gambar,
    this.pathGambar,
    this.lebar = 200,
    this.tinggi = 200,
  });

  @override
  Widget build(BuildContext context) {
    late ImageProvider providerGambar;

    if (gambar != null) {
      providerGambar = FileImage(gambar!);
    } else if (pathGambar != null) {
      providerGambar = AssetImage(pathGambar!);
    } else {
      throw Exception('Gambar tidak ditemukan');
    }

    return Container (
      width: lebar,
      height: tinggi,
      decoration: BoxDecoration(
        color: Colors.grey[300],
        border: Border.all(
          color: const Color(0xFF312E81),
          width: 2,
        ),
        borderRadius: BorderRadius.circular(12),
        image: DecorationImage(
          image: providerGambar,
          fit: BoxFit.cover,
        )
      ),
    );
  }
}