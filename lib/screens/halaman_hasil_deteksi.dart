import 'package:flutter/material.dart';
import 'package:flutter/rendering.dart'; // Untuk RenderRepaintBoundary
import 'dart:ui' as ui; // Untuk mengolah gambar pixel
import 'dart:io';
import 'dart:typed_data';

import '../services/share_service.dart';

import '../widgets/tombol_custom.dart';

class HalamanHasilPrediksi extends StatefulWidget {
  final File gambarAsli;
  final File gambarPotong;
  final String teksHasil;
  final Color warnaHasil;
  final String pesanShare;
  final int? waktuPrediksi;
  final bool tampilkanWaktu;

  const HalamanHasilPrediksi({
    super.key,
    required this.gambarAsli,
    required this.gambarPotong,
    required this.teksHasil,
    required this.warnaHasil,
    required this.pesanShare,
    this.waktuPrediksi,
    this.tampilkanWaktu = false,
  });

  @override
  State<HalamanHasilPrediksi> createState() => _HalamanHasilPrediksiState();
}

class _HalamanHasilPrediksiState extends State<HalamanHasilPrediksi> {
  // "kunci" untuk menargetkan bagian layar mana yang mau di-screenshot
  final GlobalKey _kunciScreenshot = GlobalKey(); 
  bool _sedangMenyiapkanShare = false;

  // Fungsi untuk memotret Widget dan membagikannya
  Future<void> _bagikanKeSosmed() async {
    setState(() {
      _sedangMenyiapkanShare = true; // Munculkan efek loading sebentar
    });

    await ShareService.bagikanKeSosmed(_kunciScreenshot, widget.pesanShare);

    setState(() {
      _sedangMenyiapkanShare = false;
    });
  }

  @override
  Widget build(BuildContext context) {
    final String teksHasil = widget.teksHasil;
    final Color warnaHasil = widget.warnaHasil;

    return Scaffold(
      appBar: AppBar(
        backgroundColor: Colors.transparent,
        elevation: 0,
        iconTheme: const IconThemeData(color: Color(0xFF312E81)),
      ),
      body: SafeArea(
        child: SizedBox(
          width: double.infinity,
          child: Column(
            mainAxisAlignment: MainAxisAlignment.start,
            children: [
              const Text(
                'Hasil Prediksi',
                style: TextStyle(
                  fontSize: 24,
                  fontWeight: FontWeight.bold,
                  color: Color(0xFF312E81),
                ),
              ),
              const SizedBox(height: 40),
              
              RepaintBoundary(
                key: _kunciScreenshot,
                child: Container(
                  // sedikit padding agar saat dibagikan, labelnya tidak terlalu mepet tepi
                  padding: const EdgeInsets.all(8.0), 
                  color: Colors.white, // Background agar tidak transparan/hitam
                  child: Stack(
                    alignment: Alignment.bottomCenter, // Posisi label di bawah tengah
                    children: [
                      //  Gambar Asli (Layer bawah)
                      Container(
                        constraints: BoxConstraints(
                          maxHeight: MediaQuery.of(context).size.height * 0.5, // Batasi tinggi maksimum
                        ),
                        decoration: BoxDecoration(
                          borderRadius: BorderRadius.circular(8),
                          border: Border.all(color: const Color(0xFF312E81), width: 3),
                        ),
                        child: ClipRRect(
                          borderRadius: BorderRadius.circular(5),
                          child: Image.file(
                            widget.gambarAsli,
                            fit: BoxFit.contain, // Mempertahankan ukuran & rasio asli
                          ),
                        ),
                      ),
                      
                      // Label REAL/FAKE (Layer atas, menimpa gambar)
                      // Positioned untuk menggeser label sedikit ke bawah menembus garis
                      Positioned(
                        bottom: 3, // Di dalam border bawah
                        left: 3,   // Di dalam border kiri
                        right: 3,  // Di dalam border kanan
                        child: Container(
                          padding: const EdgeInsets.symmetric(vertical: 6),
                          alignment: Alignment.center,
                          decoration: BoxDecoration(
                            color: warnaHasil,
                            borderRadius: const BorderRadius.vertical(
                              bottom: Radius.circular(5),
                            ),
                            boxShadow: [
                              BoxShadow(
                                color: Colors.black.withValues(alpha: 0.3),
                                blurRadius: 4,
                                offset: const Offset(0, 2),
                              )
                            ]
                          ),
                          child: Text(
                            teksHasil,
                            style: const TextStyle(
                              fontSize: 20,
                              fontWeight: FontWeight.w800,
                              color: Colors.white, // Teks putih agar kontras dengan merah/hijau
                              letterSpacing: 2.0,
                            ),
                          ),
                        ),
                      ),
                    ],
                  ),
                ),
              ),
              // ==========================================
              
              const SizedBox(height: 20),

              // Waktu Prediksi - Hanya tampil jika boolean true 
              if (widget.tampilkanWaktu && widget.waktuPrediksi != null)
                Text(
                  'Waktu Prediksi: ${widget.waktuPrediksi} ms',
                  style: const TextStyle(
                    fontSize: 16,
                    color: Colors.grey,
                  ),
                ),

              const SizedBox(height: 60), // Jarak yang lebih besar karena Stack menembus ke bawah
              
              // Tombol Primary: Bagikan
              _sedangMenyiapkanShare 
                ? const CircularProgressIndicator(color: Color(0xFF312E81))
                : TombolCustom(
                    teks: 'Bagikan',
                    isPrimary: true,
                    onPressed: _bagikanKeSosmed,
                  ),
                  
              const SizedBox(height: 12),
              
              // Tombol Secondary: Kembali ke Awal
              TombolCustom(
                teks: 'Deteksi Gambar Lain',
                isPrimary: false,
                onPressed: () {
                  Navigator.pop(context, true);
                },
              ),
            ],
          ),
        ),
      ),
    );
  }
}