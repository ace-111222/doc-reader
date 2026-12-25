import 'package:flutter/material.dart';

import '../models/document_model.dart';
import '../services/export_service.dart';
import '../services/file_service.dart';
import '../services/storage_service.dart';
import '../viewers/document_viewer.dart';

class FilesScreen extends StatefulWidget {
  const FilesScreen({super.key, this.judul = 'File Saya', this.sumber});
  final String judul;
  final List<DocItem> Function()? sumber;

  @override
  State<FilesScreen> createState() => _FilesScreenState();
}

class _FilesScreenState extends State<FilesScreen> {
  String filter = 'Semua';
  String cari = '';

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: Text(widget.judul)),
      floatingActionButton: FloatingActionButton(
        heroTag: widget.judul,
        onPressed: () async {
          final item = await FileService.pilih();
          if (item != null && context.mounted) bukaDokumen(context, item);
        },
        child: const Icon(Icons.add),
      ),
      body: Column(
        children: [
          Padding(
            padding: const EdgeInsets.symmetric(horizontal: 16),
            child: TextField(
              onChanged: (v) => setState(() => cari = v.toLowerCase()),
              decoration: const InputDecoration(prefixIcon: Icon(Icons.search), hintText: 'Cari file'),
            ),
          ),
          SingleChildScrollView(
            scrollDirection: Axis.horizontal,
            padding: const EdgeInsets.all(12),
            child: Row(
              children: [
                for (final f in ['Semua', 'DOC', 'XLS', 'PDF', 'PPT'])
                  Padding(
                    padding: const EdgeInsets.only(right: 8),
                    child: ChoiceChip(
                      label: Text(f),
                      selected: filter == f,
                      onSelected: (_) => setState(() => filter = f),
                    ),
                  ),
              ],
            ),
          ),
          Expanded(
            child: ListenableBuilder(
              listenable: Store.i,
              builder: (context, _) {
                final daftar = (widget.sumber?.call() ?? Store.i.terurut)
                    .where((e) => filter == 'Semua' || e.group == filter)
                    .where((e) => e.name.toLowerCase().contains(cari))
                    .toList();
                if (daftar.isEmpty) return const Center(child: Text('Belum ada file'));
                return ListView.separated(
                  padding: const EdgeInsets.only(bottom: 88),
                  itemCount: daftar.length,
                  separatorBuilder: (_, __) => const Divider(height: 1),
                  itemBuilder: (context, i) => DocTile(item: daftar[i]),
                );
              },
            ),
          ),
        ],
      ),
    );
  }
}

class DocTile extends StatelessWidget {
  const DocTile({super.key, required this.item});
  final DocItem item;

  @override
  Widget build(BuildContext context) {
    return ListTile(
      leading: Container(
        width: 40,
        height: 46,
        alignment: Alignment.center,
        decoration: BoxDecoration(color: item.color, borderRadius: BorderRadius.circular(8)),
        child: Text(
          item.letter,
          style: TextStyle(
            color: Colors.white,
            fontWeight: FontWeight.bold,
            fontSize: item.letter.length > 1 ? 11 : 20,
          ),
        ),
      ),
      title: Text(item.name, maxLines: 1, overflow: TextOverflow.ellipsis),
      subtitle: Text(item.info),
      onTap: () => bukaDokumen(context, item),
      trailing: PopupMenuButton<String>(
        onSelected: (aksi) async {
          if (aksi == 'fav') {
            item.favorite = !item.favorite;
            await Store.i.save();
          } else if (aksi == 'bagi') {
            await bagikan(item.path);
          } else {
            await FileService.hapus(item);
          }
        },
        itemBuilder: (_) => [
          PopupMenuItem(value: 'fav', child: Text(item.favorite ? 'Hapus dari favorit' : 'Favorit')),
          const PopupMenuItem(value: 'bagi', child: Text('Bagikan')),
          const PopupMenuItem(value: 'hapus', child: Text('Hapus dari aplikasi')),
        ],
      ),
    );
  }
}
