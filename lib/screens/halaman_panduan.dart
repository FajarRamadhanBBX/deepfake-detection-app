import 'package:flutter/material.dart';

class HalamanPanduan extends StatelessWidget {
  const HalamanPanduan({super.key});

  @override
  Widget build(BuildContext context) {
    return SafeArea(
      child: SingleChildScrollView(
        padding: const EdgeInsets.all(24.0),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.center,
          children: [
            Text(
              'Panduan Penggunaan',
              style: TextStyle(
                fontSize: 24,
                fontWeight: FontWeight.bold,
                color: Theme.of(context).colorScheme.primary,
              )
            ),
            const SizedBox(height: 24),
            _langkah(
              context,
              angka: '1',
              penjelasan: 'Pilih halaman deteksi, unggah foto yang ingin diperiksa.'
            ),
            _langkah(
              context,
              angka: '2',
              penjelasan: 'Potong gambar hingga tersisa bagian wajah. Pastikan tidak ada bagian wajah yang terpotong. Contoh:',
              paddingBawah: 8
            ),
            Image.asset('assets/images/Panduan_memotong.webp', height: 240),
            const SizedBox(height: 24),
            _langkah(
              context,
              angka: '3',
              penjelasan: 'Jika sudah benar, klik tombol "Deteksi" untuk memulai proses deteksi. Namun, jika belum, ulangi dengan klik potong manual.'
            ),
            _langkah(
              context,
              angka: '4',
              penjelasan: 'Bagikan hasil deteksi, atau kembali ke halaman utama.'
            ),
          ],
        ),
      ),
    );
  }

  Widget _langkah(BuildContext context, {required String angka, required String penjelasan, double paddingBawah = 24.0}) {
    return Padding(
      padding: EdgeInsets.only(bottom: paddingBawah.toDouble()),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Container(
            width: 32,
            height: 32,
            decoration: BoxDecoration(
              color: Color(0xFF312E81),
              shape: BoxShape.circle,
            ),
            child: Center(
              child: Text(
                angka,
                style: const TextStyle(
                  color: Colors.white,
                  fontWeight: FontWeight.bold,
                ),
              )),
            ),
          const SizedBox(width: 8),
          Expanded(
            child: Text(
              penjelasan,
              style: const TextStyle(fontSize: 16),
            ),
          ),
        ],
      ),
    );
  }
}