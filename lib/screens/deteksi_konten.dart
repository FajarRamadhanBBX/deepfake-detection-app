import 'package:flutter/material.dart';
import 'package:image_picker/image_picker.dart';
import 'dart:io';

import '../screens/hasil_deteksi.dart';
import '../widgets/fase_unggah.dart';
import '../widgets/fase_potong.dart';
import '../widgets/fase_hasil_potong.dart';
import '../utils/image_cropper_helper.dart';
import '../utils/auto_crop_helper.dart';
import '../utils/ml_helper.dart';

class DeteksiKonten extends StatefulWidget {
  const DeteksiKonten({super.key});

  @override
  State<DeteksiKonten> createState() => _DeteksiKontenState();
}

class _DeteksiKontenState extends State<DeteksiKonten> {
  File? _gambar; // gambar awal/asli
  File? _gambarPotong;
  bool _isMemproses = false;
  bool hitungWaktu = false;
  final ImagePicker _picker = ImagePicker();

  Future<void> _pilihGambar() async {
    final XFile? gambarTerpilih = await _picker.pickImage(source: ImageSource.gallery);

    if (gambarTerpilih != null) {
      setState(() {
        _gambar = File(gambarTerpilih.path);
        _gambarPotong = null; // Reset gambar potong saat memilih gambar baru
      });
    }
  }

  Future<void> _potongGambarOtomatis() async {
    if (_gambar == null) return;

    // Munculkan loading agar pengguna tahu HP sedang memproses
    setState(() {
      _isMemproses = true; 
    });

    // Eksekusi potong otomatis (Kamu bisa ubah nilai marginnya di sini jika butuh)
    final File? hasilPotong = await AutoCropHelper.potongWajahOtomatis(_gambar!);

    setState(() {
      _isMemproses = false; // Matikan loading
    });

    if (hasilPotong != null) {
      setState(() {
        _gambarPotong = hasilPotong; // Jika berhasil, tampilkan!
      });
    } else {
      // Tampilkan peringatan jika tidak ada wajah yang ditemukan
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Wajah tidak terdeteksi di gambar ini.')),
      );
    }
  }

  Future<void> _potongGambarManual() async {
    File? hasilPotongan = await ImageCropperHelper.potongManual(context, _gambar!.path);
    if (hasilPotongan != null) {
      setState(() {
        _gambarPotong = hasilPotongan;
      });
    }
  }
  
  void _mulaiPrediksi() async {
    if (_gambarPotong == null) return;

    setState(() {
      _isMemproses = true;
    });

    final PredictionResult? hasilPrediksi = await MlHelper.prediksiDeepfake(_gambarPotong!, hitungWaktu: hitungWaktu);

    if (!mounted) return;

    setState(() {
      _isMemproses = false;
    });

    if (hasilPrediksi != null) {
      // Pindah ke Halaman Hasil dan tunggu respon kembalinya
      final bool? inginReset = await Navigator.push(
        context,
        MaterialPageRoute(
          builder: (context) => HalamanHasilPrediksi(
            gambarPotong: _gambarPotong!,
            skorPrediksi: hasilPrediksi.confidence,
            waktuPrediksi: hasilPrediksi.timeElapsed,
            tampilkanWaktu: hitungWaktu,
          ),
        ),
      );

      // Jika pengguna menekan "Deteksi Gambar Lain", kita bersihkan memori gambarnya
      if (inginReset == true) {
        if (_gambar != null && _gambar!.existsSync()) {
          _gambar!.deleteSync();
        }
        if (_gambarPotong != null && _gambarPotong!.existsSync()) {
          _gambarPotong!.deleteSync();
        }
        setState(() {
          _gambar = null; // Menghapus gambar asli
          _gambarPotong = null; // Menghapus gambar potongan
        });
      }
    } else {
      // Opsional: Tampilkan error jika model gagal memproses (misal memori penuh)
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Gagal memproses gambar. Coba lagi.')),
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    return SafeArea(
      child: Center(
        child:_isMemproses 
        ? const Column(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              CircularProgressIndicator(color: Color(0xFF312E81)),
              SizedBox(height: 16),
              Text("Model sedang menganalisis wajah..."),
            ],
          )
        :_gambar == null 
        ? FaseUnggah(onTabUnggah: _pilihGambar) 
        : _gambarPotong == null
          ? FasePotong(gambar: _gambar!, onTabManual: _potongGambarManual, onTabOtomatis: _potongGambarOtomatis)
          : FaseHasilPotong(
              gambarPotong: _gambarPotong!,
              onPotongUlang: _potongGambarManual,
              onMulaiPrediksi: _mulaiPrediksi,
          )
      ),
    );
  }
}
