import 'dart:convert';
import 'dart:io';

import 'package:flutter/material.dart';
import 'package:path_provider/path_provider.dart';

import '../models/document_model.dart';

/// Daftar dokumen dan pengaturan, disimpan sebagai satu file JSON.
class Store extends ChangeNotifier {
  Store._();
  static final Store i = Store._();

  final List<DocItem> items = [];
  ThemeMode mode = ThemeMode.system;
  late Directory folder;
  late File _data;

  Future<void> load() async {
    final dasar = await getApplicationDocumentsDirectory();
    folder = await Directory('${dasar.path}/dokumen').create(recursive: true);
    _data = File('${dasar.path}/index.json');
    if (!_data.existsSync()) return;
    try {
      final j = jsonDecode(await _data.readAsString()) as Map<String, dynamic>;
      mode = ThemeMode.values[j['mode'] as int? ?? 0];
      for (final e in j['items'] as List) {
        final item = DocItem.fromJson(e as Map<String, dynamic>);
        if (File(item.path).existsSync()) items.add(item);
      }
    } catch (_) {
      // Data rusak: mulai dengan daftar kosong.
    }
  }

  Future<void> save() async {
    notifyListeners();
    await _data.writeAsString(jsonEncode({
      'mode': mode.index,
      'items': items.map((e) => e.toJson()).toList(),
    }));
  }

  /// Data tersimpan (favorit, riwayat) untuk file ini, bila ada.
  DocItem cari(DocItem item) {
    for (final e in items) {
      if (e.path == item.path) return e;
    }
    return item;
  }

  DocItem catat(DocItem item) {
    final ada = cari(item);
    if (!items.contains(ada)) items.add(ada);
    return ada;
  }

  List<DocItem> get terurut =>
      [...items]..sort((a, b) => b.modified.compareTo(a.modified));
}
