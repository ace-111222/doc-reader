import 'package:flutter/material.dart';

import '../services/storage_service.dart';
import 'files_screen.dart';

class RecentScreen extends StatelessWidget {
  const RecentScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return FilesScreen(
      judul: 'Terbaru',
      sumber: () => Store.i.items.where((e) => e.opened != null).toList()
        ..sort((a, b) => b.opened!.compareTo(a.opened!)),
    );
  }
}
