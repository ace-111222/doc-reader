import 'package:flutter/material.dart';

import '../services/file_service.dart';
import '../theme/app_theme.dart';
import '../viewers/document_viewer.dart';
import 'create_screen.dart';
import 'files_screen.dart';

class HomeScreen extends StatelessWidget {
  const HomeScreen({super.key});

  Future<void> buka(BuildContext context, List<String> tipe) async {
    final item = await FileService.pilih(tipe: tipe);
    if (item != null && context.mounted) bukaDokumen(context, item);
  }

  void ke(BuildContext context, Widget halaman) {
    Navigator.push(context, MaterialPageRoute(builder: (_) => halaman));
  }

  @override
  Widget build(BuildContext context) {
    final menu = <(String, IconData, Color, VoidCallback)>[
      ('Buka File', Icons.folder, AppTheme.biru, () => buka(context, FileService.ekstensi)),
      ('Buat DOC', Icons.description, const Color(0xFF1E6FE0), () => ke(context, const CreateScreen(tipe: 'docx'))),
      ('Buat Excel', Icons.table_chart, const Color(0xFF1E9E55), () => ke(context, const CreateScreen(tipe: 'xlsx'))),
      ('Buat PPT', Icons.slideshow, const Color(0xFFEF6C1A), () => ke(context, const CreateScreen(tipe: 'pptx'))),
      ('Buka PDF', Icons.picture_as_pdf, const Color(0xFFD93025), () => buka(context, ['pdf'])),
      ('Buat PDF', Icons.note_add, const Color(0xFFD93025), () => ke(context, const CreateScreen(tipe: 'pdf'))),
      ('File Saya', Icons.folder_copy, const Color(0xFF7B52E0), () => ke(context, const FilesScreen())),
    ];
    return Scaffold(
      body: SafeArea(
        child: ListView(
          padding: const EdgeInsets.all(20),
          children: [
            const Text('Halo, Pengguna! 👋', style: TextStyle(fontSize: 22, fontWeight: FontWeight.bold)),
            const Text('Kelola dokumen Anda dengan mudah'),
            const SizedBox(height: 16),
            Container(
              padding: const EdgeInsets.all(20),
              decoration: BoxDecoration(
                gradient: const LinearGradient(colors: [AppTheme.biru, Color(0xFF4F9BFF)]),
                borderRadius: BorderRadius.circular(20),
              ),
              child: const Row(
                children: [
                  Expanded(
                    child: Text(
                      'Produktivitas\nlebih maksimal!',
                      style: TextStyle(color: Colors.white, fontSize: 20, fontWeight: FontWeight.bold),
                    ),
                  ),
                  Icon(Icons.edit_document, color: Colors.white, size: 64),
                ],
              ),
            ),
            const SizedBox(height: 24),
            const Text('Menu Utama', style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold)),
            const SizedBox(height: 12),
            GridView.count(
              crossAxisCount: 2,
              childAspectRatio: 1.45,
              mainAxisSpacing: 12,
              crossAxisSpacing: 12,
              shrinkWrap: true,
              physics: const NeverScrollableScrollPhysics(),
              children: [
                for (final (judul, ikon, warna, aksi) in menu)
                  Card(
                    child: InkWell(
                      borderRadius: BorderRadius.circular(12),
                      onTap: aksi,
                      child: Column(
                        mainAxisAlignment: MainAxisAlignment.center,
                        children: [
                          Icon(ikon, color: warna, size: 36),
                          const SizedBox(height: 8),
                          Text(judul, style: const TextStyle(fontWeight: FontWeight.w600)),
                        ],
                      ),
                    ),
                  ),
              ],
            ),
          ],
        ),
      ),
    );
  }
}
