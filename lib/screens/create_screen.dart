import 'package:flutter/material.dart';

import '../services/export_service.dart';
import '../services/file_service.dart';
import '../viewers/document_viewer.dart';

class CreateScreen extends StatefulWidget {
  const CreateScreen({super.key, required this.tipe});
  final String tipe; // docx, xlsx, pptx, pdf

  @override
  State<CreateScreen> createState() => _CreateScreenState();
}

class _CreateScreenState extends State<CreateScreen> {
  final nama = TextEditingController();
  final isi = TextEditingController();
  bool sibuk = false;

  static const petunjuk = {
    'docx': 'Satu baris = satu paragraf',
    'pdf': 'Satu baris = satu paragraf (huruf Latin)',
    'xlsx': 'Kolom dipisah titik koma:\nBarang;Harga\nPensil;2000\nTotal;=SUM(B2:B2)',
    'pptx': 'Baris pertama = judul.\nBaris kosong = slide baru.',
  };

  @override
  void dispose() {
    nama.dispose();
    isi.dispose();
    super.dispose();
  }

  Future<void> simpan() async {
    setState(() => sibuk = true);
    try {
      var judul = nama.text.trim().replaceAll(RegExp(r'[\\/:*?"<>|]'), '_');
      if (judul.isEmpty) judul = 'Dokumen';
      final List<int> data;
      switch (widget.tipe) {
        case 'xlsx':
          data = buatXlsx(isi.text);
        case 'pptx':
          data = buatPptx(isi.text);
        case 'pdf':
          data = await buatPdf(isi.text);
        default:
          data = buatDocx(isi.text);
      }
      final file = FileService.fileBaru('$judul.${widget.tipe}');
      await file.writeAsBytes(data, flush: true);
      final item = await FileService.daftarkan(file);
      if (!mounted) return;
      Navigator.pop(context);
      bukaDokumen(context, item);
    } catch (e) {
      if (!mounted) return;
      setState(() => sibuk = false);
      ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text('Gagal menyimpan: $e')));
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: Text('Buat ${widget.tipe.toUpperCase()}'),
        actions: [
          IconButton(icon: const Icon(Icons.check), onPressed: sibuk ? null : simpan),
        ],
      ),
      body: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          children: [
            TextField(
              controller: nama,
              decoration: const InputDecoration(labelText: 'Nama file', border: OutlineInputBorder()),
            ),
            const SizedBox(height: 12),
            Expanded(
              child: TextField(
                controller: isi,
                maxLines: null,
                expands: true,
                textAlignVertical: TextAlignVertical.top,
                decoration: InputDecoration(
                  border: const OutlineInputBorder(),
                  hintText: petunjuk[widget.tipe],
                  hintMaxLines: 6,
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
