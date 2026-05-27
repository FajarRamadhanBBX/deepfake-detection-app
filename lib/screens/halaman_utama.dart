import 'package:deepfake_detection_app/screens/deteksi_konten.dart';
// import 'package:deepfake_detection_app/screens/halaman_panduan.dart';
import 'package:deepfake_detection_app/screens/halaman_uji_otomatis.dart';
import 'package:flutter/material.dart';

// statefull wajib memiliki kelas State untuk mengelola perubahan data dan UI
class HalamanUtama extends StatefulWidget {
  const HalamanUtama({super.key});

  @override
  State<HalamanUtama> createState() => _HalamanUtamaState(); // createState() merupakan fungsi bawaan (abstract method)
  // State<HalamanUtama> merupakan tipe data pengembalian dari metode createState
}

class _HalamanUtamaState extends State<HalamanUtama> { //State<HalamanUtama> = kelas hanya boleh dipasangkan dengan widget HalamanUtama (istilahnya Generics)
  int _currentIndex = 0; // Untuk melacak tab yang aktif

  final List<Widget> _halaman = [
    const DeteksiKonten(),
    const HalamanUjiOtomatis()
  ];

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: IndexedStack(
        index: _currentIndex,
        children: _halaman,
      ), // Menampilkan halaman sesuai dengan indeks yang dipilih
      bottomNavigationBar: BottomNavigationBar(
        currentIndex: _currentIndex,
        onTap: (index) {
          setState(() {
            _currentIndex = index;
          });
        },
        items: [
          BottomNavigationBarItem(
            icon: Icon(Icons.search),
            label: 'Deteksi',
            activeIcon: Container(
              padding: const EdgeInsets.all(8),
              decoration: BoxDecoration(
                color: Theme.of(context).colorScheme.primary,
                shape: BoxShape.circle,
                ),
              child: const Icon(Icons.search, color: Colors.white)
            ),
          ),
          BottomNavigationBarItem(
            icon: Icon(Icons.directions_walk),
            label: 'Panduan',
            activeIcon: Container(
              padding: const EdgeInsets.all(8),
              decoration: BoxDecoration(
                color: Theme.of(context).colorScheme.primary,
                shape: BoxShape.circle,
                ),
              child: const Icon(Icons.directions_walk, color: Colors.white)
            ),
          ),
        ],
      ),
    );
  }
}