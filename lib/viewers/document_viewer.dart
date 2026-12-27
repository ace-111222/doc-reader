import 'package:flutter/material.dart';
import 'package:office_viewer/office_viewer.dart';

import '../models/document_model.dart';
import '../services/export_service.dart';
import '../services/storage_service.dart';
import 'pdf_viewer.dart';

void bukaDokumen(BuildContext context, DocItem item) {
  final tersimpan = Store.i.catat(item);
  tersimpan.opened = DateTime.now();
  Store.i.save();
  Navigator.push(
    context,
    MaterialPageRoute(
      builder: (_) => item.ext == 'pdf' ? PdfViewerPage(item: item) : DocumentViewer(item: item),
    ),
  );
}

class DocumentViewer extends StatefulWidget {
  const DocumentViewer({super.key, required this.item, this.warna});
  final DocItem item;
  final Color? warna;

  @override
  State<DocumentViewer> createState() => _DocumentViewerState();
}

class _DocumentViewerState extends State<DocumentViewer> {
  final controller = OfficeDocumentController();

  @override
  void initState() {
    super.initState();
    controller.load(DocumentSource.file(widget.item.path));
  }

  @override
  void dispose() {
    controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        backgroundColor: widget.warna ?? widget.item.color,
        foregroundColor: Colors.white,
        title: Text(widget.item.name, style: const TextStyle(fontSize: 16)),
        actions: [
          IconButton(
            icon: const Icon(Icons.share),
            onPressed: () => bagikan(widget.item.path),
          ),
        ],
      ),
      body: OfficeDocumentView(controller: controller),
    );
  }
}
