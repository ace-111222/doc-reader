import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

import 'screens/favorites_screen.dart';
import 'screens/home_screen.dart';
import 'screens/recent_screen.dart';
import 'screens/settings_screen.dart';
import 'services/file_service.dart';
import 'services/storage_service.dart';
import 'theme/app_theme.dart';
import 'viewers/document_viewer.dart';

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();
  await Store.i.load();
  runApp(const DocReaderApp());
}

class DocReaderApp extends StatelessWidget {
  const DocReaderApp({super.key});

  @override
  Widget build(BuildContext context) {
    return ListenableBuilder(
      listenable: Store.i,
      builder: (context, _) => MaterialApp(
        title: 'Doc Reader',
        debugShowCheckedModeBanner: false,
        theme: AppTheme.terang(),
        darkTheme: AppTheme.gelap(),
        themeMode: Store.i.mode,
        home: const Utama(),
      ),
    );
  }
}

class Utama extends StatefulWidget {
  const Utama({super.key});

  @override
  State<Utama> createState() => _UtamaState();
}

class _UtamaState extends State<Utama> {
  static const saluran = MethodChannel('buka_file');
  int tab = 0;

  @override
  void initState() {
    super.initState();
    // Menerima file dari WhatsApp atau Berkas
    saluran.setMethodCallHandler((call) async {
      if (call.method == 'fileBaru') await terima(call.arguments as Map);
    });
    saluran.invokeMapMethod<String, String>('fileAwal').then((data) {
      if (data != null) terima(data);
    });
  }

  Future<void> terima(Map data) async {
    final item = await FileService.impor(data['path'] as String, data['nama'] as String);
    if (mounted) bukaDokumen(context, item);
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: IndexedStack(
        index: tab,
        children: const [HomeScreen(), RecentScreen(), FavoritesScreen(), SettingsScreen()],
      ),
      bottomNavigationBar: NavigationBar(
        selectedIndex: tab,
        onDestinationSelected: (i) => setState(() => tab = i),
        destinations: const [
          NavigationDestination(icon: Icon(Icons.home), label: 'Beranda'),
          NavigationDestination(icon: Icon(Icons.history), label: 'Terbaru'),
          NavigationDestination(icon: Icon(Icons.star_border), label: 'Favorit'),
          NavigationDestination(icon: Icon(Icons.settings), label: 'Pengaturan'),
        ],
      ),
    );
  }
}
