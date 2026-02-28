import 'package:flutter/material.dart';

class FaseUnggah extends StatelessWidget {
  final VoidCallback onTabUnggah;
  const FaseUnggah({super.key, required this.onTabUnggah});

  @override
  Widget build(BuildContext context) {
    return Column(
      children: [
        const Spacer(flex: 1),
        Expanded(
          flex: 4,
          child: Column(
            children: [
              const Text(
          'Pilih gambar\nuntuk dideteksi',
          textAlign: TextAlign.center,
          style: TextStyle(    
                fontSize: 24,
                fontWeight: FontWeight.w500
              ),
        ),
        const SizedBox(height: 20),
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
                onTap: onTabUnggah,
                child: SizedBox(
                  width: 200,
                  height: 200,
                  child: Column(
                          mainAxisAlignment: MainAxisAlignment.center,
                          children: [
                            Icon(
                              Icons.add_photo_alternate_outlined,
                              size: 60,
                              color: Colors.grey,
                            ),
                            SizedBox(height: 12),
                            Text(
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
        )
      ],
    );
  }
}