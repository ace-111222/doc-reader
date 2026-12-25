import 'package:file_picker/file_picker.dart';
import 'package:flutter/material.dart';
import 'package:office_viewer/office_viewer.dart';

void main() {
  runApp(const MaterialApp(title: 'Pembaca Office', home: Beranda()));
}

class Beranda extends StatelessWidget {
  const Beranda({super.key});

  Future<void> bukaFile(BuildContext context) async {
    final file = await FilePicker.pickFile(
      type: FileType.custom,
      allowedExtensions: ['doc', 'docx', 'xls', 'xlsx', 'ppt', 'pptx', 'pdf'],
    );
    final path = file?.path;
    if (path == null || !context.mounted) return;

    Navigator.push(
      context,
      MaterialPageRoute(
        builder: (_) => Lihat(path: path, nama: file!.name),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('Pembaca Office')),
      body: Center(
        child: FilledButton.icon(
          onPressed: () => bukaFile(context),
          icon: const Icon(Icons.folder_open),
          label: const Text('Buka file'),
        ),
      ),
    );
  }
}

class Lihat extends StatefulWidget {
  const Lihat({super.key, required this.path, required this.nama});
  final String path;
  final String nama;

  @override
  State<Lihat> createState() => _LihatState();
}

class _LihatState extends State<Lihat> {
  final controller = OfficeDocumentController();

  @override
  void initState() {
    super.initState();
    controller.load(DocumentSource.file(widget.path));
  }

  @override
  void dispose() {
    controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: Text(widget.nama)),
      body: OfficeDocumentView(controller: controller),
    );
  }
}
