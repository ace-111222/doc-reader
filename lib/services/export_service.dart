// Membuat DOCX, XLSX, PPTX, PDF dan membagikan file.
import 'dart:convert';

import 'package:archive/archive.dart';
import 'package:pdf/widgets.dart' as pw;
import 'package:share_plus/share_plus.dart';

Future<void> bagikan(String path) async {
  await SharePlus.instance.share(ShareParams(files: [XFile(path)]));
}

Future<List<int>> buatPdf(String teks) async {
  final dokumen = pw.Document();
  dokumen.addPage(pw.MultiPage(
    build: (context) => [
      for (final baris in teks.split('\n')) pw.Paragraph(text: baris),
    ],
  ));
  return dokumen.save();
}

const _kepala = '<?xml version="1.0" encoding="UTF-8" standalone="yes"?>';
const _rel = 'http://schemas.openxmlformats.org/officeDocument/2006/relationships';
const _pkgRel = 'http://schemas.openxmlformats.org/package/2006/relationships';
const _ct = 'application/vnd.openxmlformats-officedocument';
const _nsP = 'xmlns:a="http://schemas.openxmlformats.org/drawingml/2006/main" '
    'xmlns:r="http://schemas.openxmlformats.org/officeDocument/2006/relationships" '
    'xmlns:p="http://schemas.openxmlformats.org/presentationml/2006/main"';

String _aman(String s) => s
    .replaceAll(RegExp(r'[\x00-\x08\x0B\x0C\x0E-\x1F]'), '')
    .replaceAll('&', '&amp;')
    .replaceAll('<', '&lt;')
    .replaceAll('>', '&gt;');

List<int> _zip(Map<String, String> isi) {
  final arsip = Archive();
  isi.forEach((nama, xml) {
    final data = utf8.encode(_kepala + xml);
    arsip.addFile(ArchiveFile(nama, data.length, data));
  });
  return ZipEncoder().encode(arsip)!;
}

String _rels(List<List<String>> daftar) {
  final b = StringBuffer('<Relationships xmlns="$_pkgRel">');
  for (var i = 0; i < daftar.length; i++) {
    b.write('<Relationship Id="rId${i + 1}" Type="$_rel/${daftar[i][0]}" '
        'Target="${daftar[i][1]}"/>');
  }
  b.write('</Relationships>');
  return b.toString();
}

String _tipe(Map<String, String> bagian) {
  final b = StringBuffer(
      '<Types xmlns="http://schemas.openxmlformats.org/package/2006/content-types">'
      '<Default Extension="rels" ContentType="application/vnd.openxmlformats-package.relationships+xml"/>'
      '<Default Extension="xml" ContentType="application/xml"/>');
  bagian.forEach((nama, jenis) {
    b.write('<Override PartName="/$nama" ContentType="$_ct.$jenis+xml"/>');
  });
  b.write('</Types>');
  return b.toString();
}

// ---------- WORD (.docx): satu baris = satu paragraf ----------
List<int> buatDocx(String teks) {
  final isi = teks
      .split('\n')
      .map((s) => '<w:p><w:r><w:t xml:space="preserve">${_aman(s)}</w:t></w:r></w:p>')
      .join();
  return _zip({
    '[Content_Types].xml':
        _tipe({'word/document.xml': 'wordprocessingml.document.main'}),
    '_rels/.rels': _rels([
      ['officeDocument', 'word/document.xml']
    ]),
    'word/document.xml':
        '<w:document xmlns:w="http://schemas.openxmlformats.org/wordprocessingml/2006/main">'
            '<w:body>$isi</w:body></w:document>',
  });
}

// ---------- EXCEL (.xlsx): satu baris = satu baris, kolom dipisah ";" ----------
List<int> buatXlsx(String teks) {
  final baris = StringBuffer();
  final data = teks.split('\n');
  for (var r = 0; r < data.length; r++) {
    baris.write('<row r="${r + 1}">');
    for (final sel in data[r].split(';')) {
      final nilai = sel.trim();
      // Angka berawalan 0 (nomor HP, kode) tetap disimpan sebagai teks.
      if (RegExp(r'^-?(0|[1-9]\d{0,14})(\.\d+)?$').hasMatch(nilai)) {
        baris.write('<c><v>$nilai</v></c>');
      } else if (nilai.startsWith('=') && nilai.length > 1) {
        baris.write('<c><f>${_aman(nilai.substring(1))}</f></c>');
      } else {
        baris.write('<c t="inlineStr"><is><t>${_aman(nilai)}</t></is></c>');
      }
    }
    baris.write('</row>');
  }
  const ns = 'http://schemas.openxmlformats.org/spreadsheetml/2006/main';
  return _zip({
    '[Content_Types].xml': _tipe({
      'xl/workbook.xml': 'spreadsheetml.sheet.main',
      'xl/worksheets/sheet1.xml': 'spreadsheetml.worksheet',
    }),
    '_rels/.rels': _rels([
      ['officeDocument', 'xl/workbook.xml']
    ]),
    'xl/workbook.xml': '<workbook xmlns="$ns" xmlns:r="$_rel">'
        '<sheets><sheet name="Sheet1" sheetId="1" r:id="rId1"/></sheets></workbook>',
    'xl/_rels/workbook.xml.rels': _rels([
      ['worksheet', 'worksheets/sheet1.xml']
    ]),
    'xl/worksheets/sheet1.xml':
        '<worksheet xmlns="$ns"><sheetData>$baris</sheetData></worksheet>',
  });
}

// ---------- POWERPOINT (.pptx) ----------
// Slide dipisah baris kosong. Baris pertama = judul, sisanya = isi.
List<int> buatPptx(String teks) {
  final slide = teks
      .split(RegExp(r'\n\s*\n'))
      .where((s) => s.trim().isNotEmpty)
      .toList();
  if (slide.isEmpty) slide.add(' ');

  final berkas = <String, String>{};
  final tipe = <String, String>{
    'ppt/presentation.xml': 'presentationml.presentation.main',
    'ppt/slideMasters/slideMaster1.xml': 'presentationml.slideMaster',
    'ppt/slideLayouts/slideLayout1.xml': 'presentationml.slideLayout',
    'ppt/theme/theme1.xml': 'theme',
  };
  final relPresentasi = <List<String>>[
    ['slideMaster', 'slideMasters/slideMaster1.xml']
  ];
  final daftarSlide = StringBuffer();

  for (var i = 0; i < slide.length; i++) {
    final n = i + 1;
    final baris = slide[i].trim().split('\n');
    tipe['ppt/slides/slide$n.xml'] = 'presentationml.slide';
    relPresentasi.add(['slide', 'slides/slide$n.xml']);
    daftarSlide.write('<p:sldId id="${255 + n}" r:id="rId${n + 1}"/>');
    berkas['ppt/slides/slide$n.xml'] = '<p:sld $_nsP><p:cSld><p:spTree>$_grup'
        '${_kotak(2, 457200, 1143000, [baris.first], 3600)}'
        '${_kotak(3, 1600200, 4572000, baris.skip(1).toList(), 2000)}'
        '</p:spTree></p:cSld></p:sld>';
    berkas['ppt/slides/_rels/slide$n.xml.rels'] = _rels([
      ['slideLayout', '../slideLayouts/slideLayout1.xml']
    ]);
  }

  berkas.addAll({
    '[Content_Types].xml': _tipe(tipe),
    '_rels/.rels': _rels([
      ['officeDocument', 'ppt/presentation.xml']
    ]),
    'ppt/presentation.xml': '<p:presentation $_nsP>'
        '<p:sldMasterIdLst><p:sldMasterId id="2147483648" r:id="rId1"/></p:sldMasterIdLst>'
        '<p:sldIdLst>$daftarSlide</p:sldIdLst>'
        '<p:sldSz cx="9144000" cy="6858000"/><p:notesSz cx="6858000" cy="9144000"/>'
        '</p:presentation>',
    'ppt/_rels/presentation.xml.rels': _rels(relPresentasi),
    'ppt/slideMasters/slideMaster1.xml': '<p:sldMaster $_nsP>'
        '<p:cSld><p:spTree>$_grup</p:spTree></p:cSld>'
        '<p:clrMap bg1="lt1" tx1="dk1" bg2="lt2" tx2="dk2" accent1="accent1" '
        'accent2="accent2" accent3="accent3" accent4="accent4" accent5="accent5" '
        'accent6="accent6" hlink="hlink" folHlink="folHlink"/>'
        '<p:sldLayoutIdLst><p:sldLayoutId id="2147483649" r:id="rId1"/></p:sldLayoutIdLst>'
        '</p:sldMaster>',
    'ppt/slideMasters/_rels/slideMaster1.xml.rels': _rels([
      ['slideLayout', '../slideLayouts/slideLayout1.xml'],
      ['theme', '../theme/theme1.xml'],
    ]),
    'ppt/slideLayouts/slideLayout1.xml': '<p:sldLayout $_nsP type="blank">'
        '<p:cSld><p:spTree>$_grup</p:spTree></p:cSld></p:sldLayout>',
    'ppt/slideLayouts/_rels/slideLayout1.xml.rels': _rels([
      ['slideMaster', '../slideMasters/slideMaster1.xml']
    ]),
    'ppt/theme/theme1.xml': _tema(),
  });
  return _zip(berkas);
}

const _grup = '<p:nvGrpSpPr><p:cNvPr id="1" name=""/><p:cNvGrpSpPr/><p:nvPr/></p:nvGrpSpPr>'
    '<p:grpSpPr/>';

String _kotak(int id, int y, int tinggi, List<String> baris, int ukuran) {
  final isi = (baris.isEmpty ? [''] : baris)
      .map((s) => '<a:p><a:r><a:rPr lang="id-ID" sz="$ukuran"/>'
          '<a:t>${_aman(s)}</a:t></a:r></a:p>')
      .join();
  return '<p:sp><p:nvSpPr><p:cNvPr id="$id" name="Teks $id"/><p:cNvSpPr txBox="1"/><p:nvPr/></p:nvSpPr>'
      '<p:spPr><a:xfrm><a:off x="457200" y="$y"/><a:ext cx="8229600" cy="$tinggi"/></a:xfrm>'
      '<a:prstGeom prst="rect"><a:avLst/></a:prstGeom></p:spPr>'
      '<p:txBody><a:bodyPr wrap="square"/><a:lstStyle/>$isi</p:txBody></p:sp>';
}

String _tema() {
  const warna = {
    'dk1': '000000', 'lt1': 'FFFFFF', 'dk2': '1F497D', 'lt2': 'EEECE1',
    'accent1': '4F81BD', 'accent2': 'C0504D', 'accent3': '9BBB59',
    'accent4': '8064A2', 'accent5': '4BACC6', 'accent6': 'F79646',
    'hlink': '0000FF', 'folHlink': '800080',
  };
  final skema = warna.entries
      .map((e) => '<a:${e.key}><a:srgbClr val="${e.value}"/></a:${e.key}>')
      .join();
  const huruf = '<a:latin typeface="Calibri"/><a:ea typeface=""/><a:cs typeface=""/>';
  const isian = '<a:solidFill><a:schemeClr val="phClr"/></a:solidFill>';
  return '<a:theme xmlns:a="http://schemas.openxmlformats.org/drawingml/2006/main" name="Tema">'
      '<a:themeElements><a:clrScheme name="Warna">$skema</a:clrScheme>'
      '<a:fontScheme name="Huruf"><a:majorFont>$huruf</a:majorFont>'
      '<a:minorFont>$huruf</a:minorFont></a:fontScheme>'
      '<a:fmtScheme name="Format">'
      '<a:fillStyleLst>${isian * 3}</a:fillStyleLst>'
      '<a:lnStyleLst>${'<a:ln>$isian</a:ln>' * 3}</a:lnStyleLst>'
      '<a:effectStyleLst>${'<a:effectStyle><a:effectLst/></a:effectStyle>' * 3}</a:effectStyleLst>'
      '<a:bgFillStyleLst>${isian * 3}</a:bgFillStyleLst>'
      '</a:fmtScheme></a:themeElements></a:theme>';
}
