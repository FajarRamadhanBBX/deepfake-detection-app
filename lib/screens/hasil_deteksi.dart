import 'package:flutter/material.dart';
import 'package:flutter/rendering.dart'; // Untuk RenderRepaintBoundary
import 'dart:ui' as ui; // Untuk mengolah gambar pixel
import 'dart:io';
import 'dart:typed_data';

import 'package:share_plus/share_plus.dart';
import 'package:path_provider/path_provider.dart'; // Untuk menyimpan foto hasil screenshot

import '../widgets/tombol_custom.dart';

class HalamanHasilPrediksi extends StatefulWidget {
  final File gambarPotong;
  final double skorPrediksi;

  const HalamanHasilPrediksi({
    super.key,
    required this.gambarPotong,
    required this.skorPrediksi,
  });

  @override
  State<HalamanHasilPrediksi> createState() => _HalamanHasilPrediksiState();
}

class _HalamanHasilPrediksiState extends State<HalamanHasilPrediksi> {
  // Ini adalah "kunci" untuk menargetkan bagian layar mana yang mau di-screenshot
  final GlobalKey _kunciScreenshot = GlobalKey(); 
  bool _sedangMenyiapkanShare = false;

  // Fungsi untuk memotret Widget dan membagikannya
  Future<void> _bagikanKeSosmed() async {
    setState(() {
      _sedangMenyiapkanShare = true; // Munculkan efek loading sebentar
    });

    try {
      // 1. Ambil "kamera" dari RepaintBoundary
      RenderRepaintBoundary boundary = _kunciScreenshot.currentContext!.findRenderObject() as RenderRepaintBoundary;
      
      // 2. Jepret Widget tersebut menjadi gambar (pixelRatio 3.0 agar gambarnya HD/tidak pecah)
      ui.Image image = await boundary.toImage(pixelRatio: 3.0);
      
      // 3. Ubah gambar mentah menjadi format file PNG
      ByteData? byteData = await image.toByteData(format: ui.ImageByteFormat.png);
      Uint8List pngBytes = byteData!.buffer.asUint8List();

      // 4. Buat file sementara di memori HP untuk menyimpan PNG ini
      final direktori = await getTemporaryDirectory();
      final fileGambarShare = File('${direktori.path}/hasil_deepfake.png');
      await fileGambarShare.writeAsBytes(pngBytes);

      // 5. Bagikan file yang baru saja dibuat!
      final String label = widget.skorPrediksi > 0.5 ? "Palsu (Deepfake)" : "Asli (Real)";
      final pesan = 'Saya baru saja mendeteksi foto ini menggunakan Aplikasi Pendeteksi Deepfake! Hasilnya: $label.';
      
      await Share.shareXFiles([XFile(fileGambarShare.path)], text: pesan);

    } catch (e) {
      print("Gagal membagikan gambar: $e");
    } finally {
      setState(() {
        _sedangMenyiapkanShare = false;
      });
    }
  }

  @override
  Widget build(BuildContext context) {
    final bool isFake = widget.skorPrediksi > 0.5;
    final String teksHasil = isFake ? "(${(widget.skorPrediksi * 100).toStringAsFixed(2)}%) PALSU" : "(${(widget.skorPrediksi * 100).toStringAsFixed(2)}%) BENAR";
    print('Hasil prediksi: ${widget.skorPrediksi}');
    final Color warnaHasil = isFake ? Colors.red.shade600 : Colors.green.shade600;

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
            mainAxisAlignment: MainAxisAlignment.center,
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
              
              // ==========================================
              // AREA YANG AKAN DI-SCREENSHOT (GAMBAR + STACK)
              // ==========================================
              RepaintBoundary(
                key: _kunciScreenshot,
                child: Container(
                  // Memberi sedikit padding agar saat dibagikan, labelnya tidak terlalu mepet tepi
                  padding: const EdgeInsets.all(8.0), 
                  color: Colors.white, // Background wajib agar screenshot tidak transparan/hitam
                  child: Stack(
                    alignment: Alignment.bottomCenter, // Posisi label di bawah tengah
                    children: [
                      // 1. Gambar Wajah (Layer bawah)
                      Container(
                        width: 220,
                        height: 220,
                        decoration: BoxDecoration(
                          borderRadius: BorderRadius.circular(16),
                          border: Border.all(color: const Color(0xFF312E81), width: 3),
                          image: DecorationImage(
                            image: FileImage(widget.gambarPotong),
                            fit: BoxFit.cover,
                          ),
                        ),
                      ),
                      
                      // 2. Label REAL/FAKE (Layer atas, menimpa gambar)
                      // Positioned untuk menggeser label sedikit ke bawah menembus garis
                      Positioned(
                        bottom: -15, // Disesuaikan agar posisinya pas di desainmu
                        child: Container(
                          padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 8),
                          decoration: BoxDecoration(
                            color: warnaHasil,
                            borderRadius: BorderRadius.circular(8),
                            boxShadow: [
                              BoxShadow(
                                color: Colors.black.withOpacity(0.3),
                                blurRadius: 4,
                                offset: const Offset(0, 2),
                              )
                            ]
                          ),
                          child: Text(
                            teksHasil,
                            style: const TextStyle(
                              fontSize: 22,
                              fontWeight: FontWeight.w900,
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