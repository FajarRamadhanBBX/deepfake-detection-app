import 'package:flutter/material.dart';
import 'package:image_picker/image_picker.dart';
import 'dart:io';

import '../screens/halaman_hasil_deteksi.dart';
import '../widgets/fase_unggah.dart';
import '../widgets/fase_potong.dart';
import '../widgets/fase_hasil_potong.dart';
import '../services/manual_crop_service.dart';
import '../services/auto_crop_service.dart';
import '../services/deepfake_detection_service.dart';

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

    // Eksekusi potong otomatis
    final File? hasilPotong = await AutoCropService.potongWajahOtomatis(_gambar!);

    setState(() {
      _isMemproses = false; // Matikan loading
    });

    if (hasilPotong != null) {
      setState(() {
        _gambarPotong = hasilPotong; // Jika berhasil, tampilkan hasil potongan otomatis
      });
    } else {
      // Tampilkan peringatan jika wajah tidak terdeteksi
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Wajah tidak terdeteksi di gambar ini.')),
      );
    }
  }

  Future<void> _potongGambarManual() async {
    File? hasilPotongan = await ManualCropService.potongManual(context, _gambar!.path);
    if (hasilPotongan != null) {
      setState(() {
        _gambarPotong = hasilPotongan;
      });
    }
  }
  
  void _mulaiPrediksi() async {
    if (_gambarPotong == null || _gambar == null) return;

    await DeepfakeDetectionService.mulaiDeteksi(
      context: context,
      gambarAsli: _gambar!,
      gambarPotong: _gambarPotong!,
      hitungWaktu: hitungWaktu,
      onLoadingStatusChanged: (bool isLoading) {
        if (mounted) {
          setState(() {
            _isMemproses = isLoading;
          });
        }
      },
      onReset: () {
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
      },
    );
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
