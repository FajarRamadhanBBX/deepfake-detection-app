import 'package:flutter/material.dart';
import 'package:image_picker/image_picker.dart';
import 'dart:io';

import '../widgets/fase_unggah.dart';
import '../widgets/fase_potong.dart';
import '../widgets/fase_hasil_potong.dart';
import '../utils/image_cropper_helper.dart';

class DeteksiKonten extends StatefulWidget {
  const DeteksiKonten({super.key});

  @override
  State<DeteksiKonten> createState() => _DeteksiKontenState();
}

class _DeteksiKontenState extends State<DeteksiKonten> {
  File? _gambar; // gambar awal/asli
  File? _gambarPotong;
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

  Future<void> _potongGambarManual() async {
    final File? hasilPotong = await ImageCropperHelper.potongManual(_gambar!.path);
    if (hasilPotong != null) {
      setState(() {
        _gambarPotong = hasilPotong;
        });
      }
    }
  
  void _mulaiPrediksi() {
    print('prediksi'); // Logika untuk memulai prediksi akan ditambahkan di sini
  }

  @override
  Widget build(BuildContext context) {
    return SafeArea(
      child: Center(
        child: _gambar == null 
        ? FaseUnggah(onTabUnggah: _pilihGambar) 
        : _gambarPotong == null
          ? FasePotong(gambar: _gambar!, onTabManual: _potongGambarManual)
          : FaseHasilPotong(
              gambarPotong: _gambarPotong!,
              onPotongUlang: _potongGambarManual,
              onMulaiPrediksi: _mulaiPrediksi,
          )
      ),
    );
  }
}