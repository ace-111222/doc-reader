import 'package:flutter/material.dart';

import '../models/document_model.dart';
import '../services/file_service.dart';
import '../services/storage_service.dart';
import '../theme/app_theme.dart';
import 'files_screen.dart';

class HomeScreen extends StatefulWidget {
  const HomeScreen({super.key});

  @override
  State<HomeScreen> createState() => _HomeScreenState();
}

class _HomeScreenState extends State<HomeScreen> with WidgetsBindingObserver {
  static const kategori = [
    ('Semua', 'Semua', Icons.folder_copy, AppTheme.biru),
    ('DOC', 'Word', Icons.description, Color(0xFF1E6FE0)),
    ('XLS', 'Excel', Icons.table_chart, Color(0xFF1E9E55)),
    ('PPT', 'Slide', Icons.slideshow, Color(0xFFEF6C1A)),
    ('PDF', 'PDF', Icons.picture_as_pdf, Color(0xFFD93025)),
  ];

  final kotakCari = TextEditingController();
  List<DocItem> semua = [];
  String filter = 'Semua';
  bool izin = false;
  bool memuat = true;
  bool sedangPindai = false;

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addObserver(this);
    muat();
  }

  @override
  void dispose() {
    WidgetsBinding.instance.removeObserver(this);
    kotakCari.dispose();
    super.dispose();
  }

  // Pindai ulang saat kembali ke aplikasi, misalnya setelah memberi izin.
  @override
  void didChangeAppLifecycleState(AppLifecycleState state) {
    if (state == AppLifecycleState.resumed) muat();
  }

  Future<void> muat() async {
    if (sedangPindai) return;
    sedangPindai = true;
    try {
      final boleh = await FileService.punyaIzin();
      final daftar = boleh ? await FileService.pindai() : <DocItem>[];
      if (!mounted) return;
      setState(() {
        izin = boleh;
        semua = daftar;
        memuat = false;
      });
    } finally {
      sedangPindai = false;
    }
  }

  @override
  Widget build(BuildContext context) {
    final kata = kotakCari.text.trim().toLowerCase();
    final tampil = semua
        .where((e) => filter == 'Semua' || e.group == filter)
        .where((e) => e.name.toLowerCase().contains(kata))
        .toList();

    return Scaffold(
      body: RefreshIndicator(
        onRefresh: muat,
        child: ListenableBuilder(
          listenable: Store.i,
          builder: (context, _) => CustomScrollView(
            physics: const AlwaysScrollableScrollPhysics(),
            slivers: [
              SliverToBoxAdapter(child: kepala()),
              SliverToBoxAdapter(child: barisKategori()),
              if (memuat)
                const SliverFillRemaining(
                  hasScrollBody: false,
                  child: Center(child: CircularProgressIndicator()),
                )
              else if (!izin)
                SliverFillRemaining(hasScrollBody: false, child: mintaIzin())
              else if (tampil.isEmpty)
                const SliverFillRemaining(
                  hasScrollBody: false,
                  child: Center(child: Text('Tidak ada file yang cocok')),
                )
              else
                SliverPadding(
                  padding: const EdgeInsets.fromLTRB(12, 0, 12, 16),
                  sliver: SliverList.builder(
                    itemCount: tampil.length,
                    itemBuilder: (context, i) {
                      final item = Store.i.cari(tampil[i]);
                      return Card(
                        margin: const EdgeInsets.only(bottom: 8),
                        child: DocTile(key: ValueKey(item.path), item: item),
                      );
                    },
                  ),
                ),
            ],
          ),
        ),
      ),
    );
  }

  Widget kepala() {
    return Container(
      padding: EdgeInsets.fromLTRB(20, MediaQuery.paddingOf(context).top + 16, 20, 20),
      decoration: const BoxDecoration(
        gradient: LinearGradient(
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
          colors: [Color(0xFF3AA0FF), AppTheme.biru, Color(0xFF3B1FB8)],
        ),
        borderRadius: BorderRadius.vertical(bottom: Radius.circular(32)),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              const Expanded(
                child: Text('Doc Reader',
                    style: TextStyle(color: Colors.white, fontSize: 26, fontWeight: FontWeight.bold)),
              ),
              IconButton(
                onPressed: muat,
                icon: const Icon(Icons.refresh, color: Colors.white),
              ),
            ],
          ),
          Text('${semua.length} dokumen di HP Anda', style: const TextStyle(color: Colors.white70)),
          const SizedBox(height: 16),
          TextField(
            controller: kotakCari,
            onChanged: (_) => setState(() {}),
            style: const TextStyle(color: Colors.black87),
            decoration: InputDecoration(
              filled: true,
              fillColor: Colors.white,
              hintText: 'Cari nama file...',
              hintStyle: const TextStyle(color: Colors.black45),
              prefixIcon: const Icon(Icons.search, color: AppTheme.biru),
              suffixIcon: kotakCari.text.isEmpty
                  ? null
                  : IconButton(
                      icon: const Icon(Icons.close, color: Colors.black45),
                      onPressed: () => setState(kotakCari.clear),
                    ),
              border: OutlineInputBorder(
                borderRadius: BorderRadius.circular(30),
                borderSide: BorderSide.none,
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget barisKategori() {
    return SizedBox(
      height: 132,
      child: ListView(
        scrollDirection: Axis.horizontal,
        padding: const EdgeInsets.all(12),
        children: [
          for (final (kode, label, ikon, warna) in kategori)
            GestureDetector(
              onTap: () => setState(() => filter = kode),
              child: AnimatedContainer(
                duration: const Duration(milliseconds: 200),
                width: 88,
                margin: const EdgeInsets.only(right: 10),
                decoration: BoxDecoration(
                  color: filter == kode ? warna : warna.withValues(alpha: 0.12),
                  borderRadius: BorderRadius.circular(20),
                ),
                child: Column(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    Icon(ikon, color: filter == kode ? Colors.white : warna, size: 30),
                    const SizedBox(height: 6),
                    Text(label,
                        style: TextStyle(
                            fontWeight: FontWeight.bold,
                            color: filter == kode ? Colors.white : warna)),
                    Text(
                      '${semua.where((e) => kode == 'Semua' || e.group == kode).length}',
                      style: TextStyle(fontSize: 12, color: filter == kode ? Colors.white70 : warna),
                    ),
                  ],
                ),
              ),
            ),
        ],
      ),
    );
  }

  Widget mintaIzin() {
    return Center(
      child: Padding(
        padding: const EdgeInsets.all(28),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            const Icon(Icons.lock_open, size: 56, color: AppTheme.biru),
            const SizedBox(height: 12),
            const Text(
              'Izinkan akses file agar semua dokumen di HP bisa ditampilkan.',
              textAlign: TextAlign.center,
            ),
            const SizedBox(height: 16),
            FilledButton(onPressed: FileService.mintaIzin, child: const Text('Izinkan akses')),
          ],
        ),
      ),
    );
  }
}
