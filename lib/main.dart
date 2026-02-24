import 'package:flutter/material.dart';
import 'screens/halaman_utama.dart';

void main() {
  runApp(const MyApp());
}

class MyApp extends StatelessWidget {
  const MyApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'Deteksi Deepfake',
      debugShowCheckedModeBanner: false,
      theme: ThemeData(
        colorScheme: ColorScheme.fromSeed(seedColor: const Color(0xFF312E81)),
        useMaterial3: true,
      ),
      home: const HalamanUtama(), // rute pertama ke halaman utama
    );
  }
}