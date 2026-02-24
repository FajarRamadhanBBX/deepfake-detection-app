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

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: const Center(
        child: Text('Area UI Deteksi (Compact 5, 6, 9) akan diletakkan di sini'),
      ),
      bottomNavigationBar: BottomNavigationBar(
        currentIndex: _currentIndex,
        onTap: (index) {
          setState(() {
            _currentIndex = index;
          });
        },
        items: const [
          BottomNavigationBarItem(
            icon: Icon(Icons.search),
            label: 'Deteksi',
          ),
          BottomNavigationBarItem(
            icon: Icon(Icons.directions_walk),
            label: 'Panduan',
          ),
        ],
      ),
    );
  }
}