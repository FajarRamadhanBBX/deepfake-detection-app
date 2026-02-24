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
    const Center(child: Text('Halaman Deteksi')),
    const Center(child: Text('Halaman Panduan'))
  ];

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: _halaman[_currentIndex], // Menampilkan halaman sesuai dengan indeks yang dipilih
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