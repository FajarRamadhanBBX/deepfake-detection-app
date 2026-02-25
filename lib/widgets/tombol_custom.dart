import 'package:flutter/material.dart';

class TombolCustom extends StatelessWidget {
  final String teks;
  final VoidCallback onPressed;
  final bool isPrimary;

  const TombolCustom({
    super.key,
    required this.teks,
    required this.onPressed,
    this.isPrimary = true,
  });

  @override
  Widget build(BuildContext context) {
    return SizedBox(
      width: 200, // Lebar seragam sesuai desainmu
      child: ElevatedButton(
        style: ElevatedButton.styleFrom(
          padding: const EdgeInsets.symmetric(vertical: 12),
          // Logika pewarnaan: Jika isPrimary true (ungu gelap), jika false (ungu terang)
          backgroundColor: isPrimary ? const Color(0xFF312E81) : const Color(0xFFD0D4F5),
          foregroundColor: isPrimary ? Colors.white : const Color(0xFF312E81),
          elevation: isPrimary ? 2 : 0, // Tombol manual (sekunder) dibuat tanpa bayangan
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(4),
          ),
        ),
        onPressed: onPressed,
        child: Text(
          teks,
          style: const TextStyle(fontWeight: FontWeight.bold),
        ),
      ),
    );
  }
}