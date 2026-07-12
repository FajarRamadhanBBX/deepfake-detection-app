import 'dart:io';
import 'dart:typed_data';
import 'dart:ui' as ui;
import 'package:flutter/material.dart';
import 'package:flutter/rendering.dart';
import 'package:path_provider/path_provider.dart';
import 'package:share_plus/share_plus.dart';

class ShareService {
  static Future<void> bagikanKeSosmed(GlobalKey kunciScreenshot, String pesanShare) async {
    try {
      // Ambil "kamera" dari RepaintBoundary
      RenderRepaintBoundary boundary = kunciScreenshot.currentContext!.findRenderObject() as RenderRepaintBoundary;
      
      // Jepret Widget menjadi gambar (pixelRatio 3.0 agar gambarnya HD/tidak pecah)
      ui.Image image = await boundary.toImage(pixelRatio: 3.0);
      
      // Ubah gambar mentah menjadi format file PNG
      ByteData? byteData = await image.toByteData(format: ui.ImageByteFormat.png);
      Uint8List pngBytes = byteData!.buffer.asUint8List();

      // Buat file sementara di memori HP untuk menyimpan PNG ini
      final direktori = await getTemporaryDirectory();
      final fileGambarShare = File('${direktori.path}/hasil_deepfake.png');
      await fileGambarShare.writeAsBytes(pngBytes);

      // Bagikan file yang baru saja dibuat
      await SharePlus.instance.share(
        ShareParams(
          files: [
            XFile(fileGambarShare.path)
          ],
          text: pesanShare
        )
      );
    } catch (e) {
      print("Gagal membagikan gambar: $e");
    }
  }
}
