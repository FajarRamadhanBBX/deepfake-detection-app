import 'dart:convert';
import 'dart:io';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:path_provider/path_provider.dart';
import 'package:excel/excel.dart';

// Import helper yang sudah kita buat sebelumnya
import 'package:deepfake_detection_app/utils/auto_crop_helper.dart'; 
import 'package:deepfake_detection_app/utils/ml_helper.dart'; 

class HalamanUjiOtomatis extends StatefulWidget {
  const HalamanUjiOtomatis({Key? key}) : super(key: key);

  @override
  State<HalamanUjiOtomatis> createState() => _HalamanUjiOtomatisState();
}

class _HalamanUjiOtomatisState extends State<HalamanUjiOtomatis> {
  bool _sedangMenguji = false;
  String _statusTeks = "Siap melakukan pengujian massal (30 Gambar).";
  int _totalGambar = 0;
  int _gambarDiproses = 0;
  String _pathHasilExcel = "";

  // Fungsi pembantu untuk menyalin file dari Asset ke File fisik sementara (Temporary)
  Future<File> _konversiAssetKeFile(String assetPath) async {
    final byteData = await rootBundle.load(assetPath);
    final tempDir = await getTemporaryDirectory();
    final namaFile = assetPath.split('/').last;
    final file = File('${tempDir.path}/$namaFile');
    await file.writeAsBytes(byteData.buffer.asUint8List(
        byteData.offsetInBytes, byteData.lengthInBytes));
    return file;
  }

  Future<void> _mulaiOtomasiPengujian() async {
    setState(() {
      _sedangMenguji = true;
      _gambarDiproses = 0;
      _pathHasilExcel = "";
      _statusTeks = "Membaca manifes gambar...";
    });

    try {
      // 1. Membaca daftar file di folder assets secara dinamis lewat AssetManifest
      final assetManifest = await AssetManifest.loadFromAssetBundle(rootBundle);
      
      // Filter hanya mengambil file yang berada di folder per_frame kita
      final daftarAssetUji = assetManifest.listAssets()
          .where((String key) => key.startsWith('assets/images/per_frame/'))
          .toList();

      if (daftarAssetUji.isEmpty) {
        setState(() {
          _sedangMenguji = false;
          _statusTeks = "Gagal: Tidak ada gambar ditemukan di folder assets/images/per_frame/";
        });
        return;
      }

      setState(() {
        _totalGambar = daftarAssetUji.length;
      });

      // 2. Inisialisasi pembuatan file Excel menggunakan package excel
      var excel = Excel.createExcel();
      Sheet sheetObject = excel['Hasil Pengujian'];
      excel.setDefaultSheet('Hasil Pengujian');

      // Buat Header Tabel sesuai perbaikan terbaru (Package excel v4+)
      sheetObject.appendRow([
        TextCellValue('Nama Foto'),
        TextCellValue('Label Asli'),
        TextCellValue('Tingkat Kepercayaan'),
        TextCellValue('Label Prediksi'),
        TextCellValue('Status'),
      ]);

      // 3. Looping Pemrosesan Gambar Massal
      for (String assetPath in daftarAssetUji) {
        // Deteksi Label Asli berdasarkan struktur sub-folder (real atau fake)
        String labelAsli = assetPath.contains('/real/') ? "Real" : "Fake";
        String namaFoto = assetPath.split('/').last;

        setState(() {
          _statusTeks = "Memproses ($labelAsli): $namaFoto";
        });

        // Langkah A: Salin asset ke File Temporary
        File fileMentah = await _konversiAssetKeFile(assetPath);

        // Langkah B: Jalankan AutoCropHelper yang sudah bermargin asimetris
        File? fileHasilCrop = await AutoCropHelper.potongWajahOtomatis(fileMentah);

        // ========================================================
        // KONDISI 1: JIKA WAJAH GAGAL DIDETEKSI OLEH ML KIT
        // ========================================================
        if (fileHasilCrop == null) {
          sheetObject.appendRow([
            TextCellValue(namaFoto),
            TextCellValue(labelAsli),
            TextCellValue('N/A'),
            TextCellValue('Gagal Deteksi Wajah'),
            TextCellValue('Berubah (Sistem Gagal)'),
          ]);
          
          if (fileMentah.existsSync()) fileMentah.deleteSync();
          setState(() => _gambarDiproses++);
          
          continue; // Lanjut ke gambar berikutnya
        }

        // ========================================================
        // KONDISI 2: JIKA WAJAH BERHASIL DIPOTONG, LAKUKAN PREDIKSI
        // ========================================================
        final hasilPrediksi = await MlHelper.prediksiDeepfake(fileHasilCrop);
        
        if (hasilPrediksi != null) {
          double confidence = hasilPrediksi.confidence;
          String labelPrediksi = confidence > 0.5 ? "Fake" : "Real";
          String statusAkhir = (labelPrediksi == labelAsli) ? "Tetap" : "Berubah";

          // Masukkan data baris ke Excel
          sheetObject.appendRow([
            TextCellValue(namaFoto),
            TextCellValue(labelAsli),
            DoubleCellValue(confidence), // Gunakan DoubleCellValue khusus untuk angka
            TextCellValue(labelPrediksi),
            TextCellValue(statusAkhir),
          ]);
        }

        // Pembersihan berkas sampah di temporary direktori agar RAM HP tidak penuh
        if (fileMentah.existsSync()) fileMentah.deleteSync();
        if (fileHasilCrop.existsSync()) fileHasilCrop.deleteSync();

        setState(() {
          _gambarDiproses++;
        });
      }

      // 4. Menyimpan Dokumen Excel ke Storage HP
      setState(() {
        _statusTeks = "Menyimpan file laporan Excel...";
      });
      
      final direktoriDokumen = await getApplicationDocumentsDirectory();
      String namaFileExcel = "Laporan_Uji_Otomatis_${DateTime.now().millisecondsSinceEpoch}.xlsx";
      String pathLengkap = "${direktoriDokumen.path}/$namaFileExcel";
      
      final bytesExcel = excel.save();
      if (bytesExcel != null) {
        File(pathLengkap)
          ..createSync(recursive: true)
          ..writeAsBytesSync(bytesExcel);
      }

      setState(() {
        _sedangMenguji = false;
        _pathHasilExcel = pathLengkap;
        _statusTeks = "✅ Pengujian Selesai! Berhasil memproses $_gambarDiproses gambar.";
      });

    } catch (e) {
      setState(() {
        _sedangMenguji = false;
        _statusTeks = "Eror saat otomasi: $e";
      });
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text("Otomasi Pengujian Model"),
        backgroundColor: const Color(0xFF312E81),
      ),
      body: Padding(
        padding: const EdgeInsets.all(20.0),
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Icon(
              Icons.analytics_outlined,
              size: 100,
              color: _sedangMenguji ? Colors.orange : const Color(0xFF312E81),
            ),
            const SizedBox(height: 30),
            Text(
              _statusTeks,
              textAlign: TextAlign.center,
              style: const TextStyle(fontSize: 15, fontWeight: FontWeight.w500),
            ),
            const SizedBox(height: 20),
            if (_sedangMenguji) ...[
              LinearProgressIndicator(
                value: _totalGambar > 0 ? _gambarDiproses / _totalGambar : 0,
                backgroundColor: Colors.grey[300],
                color: const Color(0xFF312E81),
              ),
              const SizedBox(height: 10),
              Text(
                "Progress: $_gambarDiproses dari $_totalGambar Gambar",
                textAlign: TextAlign.center,
                style: TextStyle(color: Colors.grey[600], fontSize: 13),
              ),
            ],
            if (_pathHasilExcel.isNotEmpty) ...[
              const SizedBox(height: 20),
              SelectableText(
                "Lokasi File:\n$_pathHasilExcel",
                textAlign: TextAlign.center,
                style: const TextStyle(color: Colors.green, fontSize: 12, fontWeight: FontWeight.bold),
              ),
            ],
            const SizedBox(height: 40),
            ElevatedButton.icon(
              icon: const Icon(Icons.play_arrow),
              label: const Text("MULAI PREDIKSI OTOMATIS", style: TextStyle(color: Colors.white)),
              style: ElevatedButton.styleFrom(
                backgroundColor: const Color(0xFF312E81),
                padding: const EdgeInsets.symmetric(vertical: 15),
                disabledBackgroundColor: Colors.grey,
              ),
              onPressed: _sedangMenguji ? null : _mulaiOtomasiPengujian,
            ),
          ],
        ),
      ),
    );
  }
}