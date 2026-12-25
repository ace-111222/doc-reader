import 'dart:io';

import 'package:file_picker/file_picker.dart';

import '../models/document_model.dart';
import 'storage_service.dart';

class FileService {
  static const ekstensi = ['doc', 'docx', 'xls', 'xlsx', 'ppt', 'pptx', 'pdf', 'csv', 'txt'];

  /// Pilih file dari HP lalu salin ke dalam aplikasi.
  static Future<DocItem?> pilih({List<String> tipe = ekstensi}) async {
    final file = await FilePicker.pickFile(
      type: FileType.custom,
      allowedExtensions: tipe,
    );
    final path = file?.path;
    if (path == null) return null;
    return impor(path, file!.name);
  }

  /// Nama yang belum dipakai di folder aplikasi.
  static File fileBaru(String nama) {
    final titik = nama.lastIndexOf('.');
    final depan = titik > 0 ? nama.substring(0, titik) : nama;
    final belakang = titik > 0 ? nama.substring(titik) : '';
    var file = File('${Store.i.folder.path}/$nama');
    for (var n = 2; file.existsSync(); n++) {
      file = File('${Store.i.folder.path}/${depan}_$n$belakang');
    }
    return file;
  }

  static Future<DocItem> impor(String asal, String nama) async {
    final ukuran = await File(asal).length();
    // File yang sama tidak disalin dua kali.
    for (final item in Store.i.items) {
      if (item.name == nama && item.size == ukuran) return item;
    }
    final tujuan = await File(asal).copy(fileBaru(nama).path);
    return daftarkan(tujuan);
  }

  static Future<DocItem> daftarkan(File file) async {
    final item = DocItem(
      path: file.path,
      name: file.path.split('/').last,
      size: await file.length(),
      modified: DateTime.now(),
    );
    Store.i.items.add(item);
    await Store.i.save();
    return item;
  }

  /// Hanya menghapus salinan di dalam aplikasi.
  static Future<void> hapus(DocItem item) async {
    final file = File(item.path);
    if (file.existsSync()) await file.delete();
    Store.i.items.remove(item);
    await Store.i.save();
  }
}
