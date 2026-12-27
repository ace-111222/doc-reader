import 'package:flutter/material.dart';

import '../models/document_model.dart';
import 'document_viewer.dart';

class PdfViewerPage extends StatelessWidget {
  const PdfViewerPage({super.key, required this.item});
  final DocItem item;

  @override
  Widget build(BuildContext context) {
    return DocumentViewer(item: item, warna: const Color(0xFFD93025));
  }
}
