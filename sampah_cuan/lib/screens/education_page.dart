import 'package:flutter/material.dart';
import 'package:url_launcher/url_launcher.dart';

import '../services/constants.dart';

class EducationPage extends StatelessWidget {
  const EducationPage({super.key});

  Future<void> bukaBlogger(BuildContext context) async {
    final uri = Uri.parse(bloggerUrl);

    try {
      final berhasil = await launchUrl(
        uri,
        mode: LaunchMode.externalApplication,
      );

      if (!berhasil && context.mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(
            content: Text('Tidak dapat membuka halaman Blogger.'),
          ),
        );
      }
    } catch (e) {
      if (!context.mounted) return;

      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('Terjadi kesalahan saat membuka Blogger.'),
        ),
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    return Center(
      child: Padding(
        padding: const EdgeInsets.all(24),
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            const Icon(Icons.menu_book, size: 75, color: hijau),
            const SizedBox(height: 15),
            const Text(
              'Edukasi SampahCuan',
              style: TextStyle(fontSize: 23, fontWeight: FontWeight.bold),
            ),
            const SizedBox(height: 10),
            const Text(
              'Pelajari cara memilah sampah dan '
              'menjaga lingkungan melalui informasi '
              'di website SampahCuan.',
              textAlign: TextAlign.center,
            ),
            const SizedBox(height: 20),
            ElevatedButton.icon(
              onPressed: () => bukaBlogger(context),
              icon: const Icon(Icons.open_in_new),
              label: const Text('Buka Website Edukasi'),
              style: ElevatedButton.styleFrom(
                backgroundColor: hijau,
                foregroundColor: Colors.white,
                padding: const EdgeInsets.symmetric(
                  horizontal: 22,
                  vertical: 14,
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}