import 'package:flutter/material.dart';

class DocItem {
  DocItem({
    required this.path,
    required this.name,
    required this.size,
    required this.modified,
    this.opened,
    this.favorite = false,
  });

  final String path;
  final String name;
  final int size;
  final DateTime modified;
  DateTime? opened;
  bool favorite;

  String get ext => name.contains('.') ? name.split('.').last.toLowerCase() : '';

  /// DOC, XLS, PDF, PPT, atau LAIN
  String get group {
    if (ext.startsWith('doc')) return 'DOC';
    if (ext.startsWith('xls')) return 'XLS';
    if (ext.startsWith('ppt')) return 'PPT';
    if (ext == 'pdf') return 'PDF';
    return 'LAIN';
  }

  Color get color {
    switch (group) {
      case 'DOC':
        return const Color(0xFF1E6FE0);
      case 'XLS':
        return const Color(0xFF1E9E55);
      case 'PPT':
        return const Color(0xFFEF6C1A);
      case 'PDF':
        return const Color(0xFFD93025);
      default:
        return Colors.blueGrey;
    }
  }

  String get letter {
    const huruf = {'DOC': 'W', 'XLS': 'X', 'PPT': 'P', 'PDF': 'PDF'};
    return huruf[group] ?? '?';
  }

  String get info {
    const bulan = ['Jan', 'Feb', 'Mar', 'Apr', 'Mei', 'Jun', 'Jul', 'Agu', 'Sep', 'Okt', 'Nov', 'Des'];
    final ukuran = size >= 1048576
        ? '${(size / 1048576).toStringAsFixed(1)} MB'
        : '${(size / 1024).ceil()} KB';
    return '$ukuran • ${modified.day} ${bulan[modified.month - 1]} ${modified.year}';
  }

  Map<String, dynamic> toJson() => {
        'path': path,
        'name': name,
        'size': size,
        'modified': modified.toIso8601String(),
        'opened': opened?.toIso8601String(),
        'favorite': favorite,
      };

  factory DocItem.fromJson(Map<String, dynamic> j) => DocItem(
        path: j['path'] as String,
        name: j['name'] as String,
        size: j['size'] as int,
        modified: DateTime.parse(j['modified'] as String),
        opened: j['opened'] == null ? null : DateTime.parse(j['opened'] as String),
        favorite: j['favorite'] as bool? ?? false,
      );
}
