import 'dart:io';

import 'package:flutter/services.dart';

import '../models/document_model.dart';
import 'storage_service.dart';

/// Hanya membaca. Tidak ada kode yang mengubah atau menghapus file di HP.
class FileService {
  static const ekstensi = ['doc', 'docx', 'xls', 'xlsx', 'ppt', 'pptx', 'pdf', 'csv', 'txt'];
  static const _saluran = MethodChannel('buka_file');

  static Future<bool> punyaIzin() async =>
      await _saluran.invokeMethod<bool>('cekIzin') ?? false;

  static Future<void> mintaIzin() => _saluran.invokeMethod('mintaIzin');

  /// Cari semua dokumen di penyimpanan internal, terbaru lebih dulu.
  static Future<List<DocItem>> pindai() async {
    final hasil = <DocItem>[];
    final antre = <Directory>[Directory('/storage/emulated/0')];
    while (antre.isNotEmpty) {
      final folder = antre.removeLast();
      try {
        await for (final e in folder.list(followLinks: false)) {
          final nama = e.path.split('/').last;
          if (nama.startsWith('.')) continue;
          if (e is Directory) {
            // Dua folder ini dikunci Android.
            if (e.path.endsWith('/Android/data') || e.path.endsWith('/Android/obb')) continue;
            antre.add(e);
          } else if (e is File && ekstensi.contains(nama.split('.').last.toLowerCase())) {
            final info = await e.stat();
            hasil.add(DocItem(path: e.path, name: nama, size: info.size, modified: info.modified));
          }
        }
      } catch (_) {
        // Folder yang tidak boleh dibaca dilewati.
      }
    }
    hasil.sort((a, b) => b.modified.compareTo(a.modified));
    return hasil;
  }

  /// Untuk file kiriman dari WhatsApp atau Berkas: simpan salinan agar bisa dibuka lagi.
  static Future<DocItem> impor(String asal, String nama) async {
    final ukuran = await File(asal).length();
    for (final item in Store.i.items) {
      if (item.name == nama && item.size == ukuran) return item;
    }
    var tujuan = File('${Store.i.folder.path}/$nama');
    for (var n = 2; tujuan.existsSync(); n++) {
      tujuan = File('${Store.i.folder.path}/${n}_$nama');
    }
    await File(asal).copy(tujuan.path);
    final item = DocItem(path: tujuan.path, name: nama, size: ukuran, modified: DateTime.now());
    Store.i.items.add(item);
    await Store.i.save();
    return item;
  }
}
