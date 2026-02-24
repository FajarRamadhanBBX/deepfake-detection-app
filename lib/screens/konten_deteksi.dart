import 'package:flutter/material.dart';
import 'package:image_picker/image_picker.dart';
import 'dart:io';

class KontenDeteksi extends StatefulWidget {
  const KontenDeteksi({super.key});

  @override
  State<KontenDeteksi> createState() => _KontenDeteksiState();
}

class _KontenDeteksiState extends State<KontenDeteksi> {
  File? _gambar;
  final ImagePicker _picker = ImagePicker();

  Future<void> _pilihGambar() async {
    final XFile? gambarTerpilih = await _picker.pickImage(source: ImageSource.gallery);

    if (gambarTerpilih != null) {
      setState(() {
        _gambar = File(gambarTerpilih.path);
      });
    }
  }

  @override
  Widget build(BuildContext context) {
    return SafeArea(
      child: Center(
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            const Text(
              "Pilih gambar untuk deteksi deepfake",
              textAlign: TextAlign.center,
              style: TextStyle(    
                fontSize: 24,
                fontWeight: FontWeight.w500
              ),
            ),
            const SizedBox(height: 30),

            Card(
              elevation: 2,
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(12),
                side: BorderSide(
                  color: Theme.of(context).colorScheme.primary,
                  width: 2
                )
              ),
              clipBehavior: Clip.antiAlias,
              child: InkWell(
                onTap: _pilihGambar,
                child: SizedBox(
                  width: 200,
                  height: 200,
                  child: _gambar != null
                      ? Image.file(_gambar!, fit: BoxFit.cover)
                      : const Column(
                          mainAxisAlignment: MainAxisAlignment.center,
                          children: [
                            Icon(
                              Icons.add_photo_alternate_outlined,
                              size: 60,
                              color: Colors.grey,
                            ),
                            const SizedBox(height: 12),
                            const Text(
                              'Pilih dari Galeri',
                              style: TextStyle(color: Colors.grey, fontSize: 14),
                            )
                          ],
                      )
                ),
              ),
            )
          ],
        ),
      ),
    );
  }
}