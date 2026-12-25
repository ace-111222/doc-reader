import 'package:flutter/material.dart';

import '../services/storage_service.dart';
import 'files_screen.dart';

class FavoritesScreen extends StatelessWidget {
  const FavoritesScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return FilesScreen(
      judul: 'Favorit',
      sumber: () => Store.i.terurut.where((e) => e.favorite).toList(),
    );
  }
}
