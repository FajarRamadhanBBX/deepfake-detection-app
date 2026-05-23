import 'dart:io';
import 'package:flutter/material.dart';
import 'package:image_cropper/image_cropper.dart';

class ImageCropperHelper {
  // Ditambahkan BuildContext agar bisa memanggil showDialog
  static Future<File?> potongManual(BuildContext context, String sourcePath) async {
    
    // 1. Munculkan Dialog Panduan (Tahan eksekusi sebelum user klik "Saya Paham")
    bool? lanjutPotong = await _tampilkanDialogPanduan(context);
    
    // Jika user menekan tombol "Batal" atau kembali
    if (lanjutPotong == null || !lanjutPotong) return null;

    // 2. Buka Native Cropper (Terkunci Persegi 1:1)
    final croppedFile = await ImageCropper().cropImage(
      sourcePath: sourcePath,
      uiSettings: [
        AndroidUiSettings(
          toolbarTitle: 'Sesuaikan Wajah',
          toolbarColor: const Color(0xFF312E81), // Sesuaikan dengan warna temamu
          toolbarWidgetColor: Colors.white,
          initAspectRatio: CropAspectRatioPreset.square, // Paksa kotak
          lockAspectRatio: true, // Kunci agar tidak bisa diubah jadi persegi panjang
          hideBottomControls: false,
          aspectRatioPresets: [
            CropAspectRatioPreset.square, // Sembunyikan opsi rasio lain
          ],
        ),
        IOSUiSettings(
          title: 'Sesuaikan Wajah',
          aspectRatioLockEnabled: true,
          resetAspectRatioEnabled: false,
          aspectRatioPickerButtonHidden: true,
        ),
      ],
    );

    if (croppedFile != null) {
      return File(croppedFile.path);
    }
    return null;
  }

  // ==========================================
  // WIDGET INTERNAL: DIALOG PANDUAN VISUAL
  // ==========================================
  static Future<bool?> _tampilkanDialogPanduan(BuildContext context) {
    return showDialog<bool>(
      context: context,
      barrierDismissible: false, // Paksa user memilih tombol
      builder: (BuildContext context) {
        return AlertDialog(
          shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(15)),
          title: const Text(
            'Panduan Memotong',
            style: TextStyle(fontWeight: FontWeight.bold, color: Color(0xFF312E81)),
            textAlign: TextAlign.center,
          ),
          content: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              const Text(
                'Posisikan wajah tepat di tengah kotak. Sisakan ruang untuk rambut, leher, dan sedikit latar belakang seperti contoh di bawah:',
                textAlign: TextAlign.center,
                style: TextStyle(fontSize: 14),
              ),
              const SizedBox(height: 16),
              
              // Visualisasi Panduan (Gambar Contoh Riil)
              Container(
                height: 180,
                width: 180,
                decoration: BoxDecoration(
                  border: Border.all(color: Colors.green, width: 3), // Border hijau memberi kesan "Ini yang Benar"
                  borderRadius: BorderRadius.circular(12),
                  boxShadow: [
                    BoxShadow(
                      color: Colors.black.withOpacity(0.1),
                      blurRadius: 5,
                      spreadRadius: 1,
                    )
                  ]
                ),
                child: ClipRRect(
                  borderRadius: BorderRadius.circular(9), // Sesuaikan dengan radius kontainer dikurangi ketebalan border
                  child: Image.asset(
                    'assets/images/Hasil_potong.webp', // ⚠️ Ganti dengan path gambar aslimu!
                    fit: BoxFit.cover,
                  ),
                ),
              ),
            ],
          ),
          actionsAlignment: MainAxisAlignment.center,
          actions: [
            TextButton(
              onPressed: () => Navigator.of(context).pop(false),
              child: const Text('Batal', style: TextStyle(color: Colors.grey)),
            ),
            const SizedBox(width: 10),
            ElevatedButton(
              style: ElevatedButton.styleFrom(
                backgroundColor: const Color(0xFF312E81),
                shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(8)),
                elevation: 0,
              ),
              onPressed: () => Navigator.of(context).pop(true),
              child: const Text('Saya Paham', style: TextStyle(color: Colors.white)),
            ),
          ],
        );
      },
    );
  }
}