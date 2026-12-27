import 'package:flutter/material.dart';

import '../services/storage_service.dart';

class SettingsScreen extends StatelessWidget {
  const SettingsScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('Pengaturan')),
      body: ListenableBuilder(
        listenable: Store.i,
        builder: (context, _) => ListView(
          children: [
            const ListTile(title: Text('Tampilan')),
            for (final m in ThemeMode.values)
              ListTile(
                title: Text(const ['Ikuti HP', 'Terang', 'Gelap'][m.index]),
                trailing: Store.i.mode == m ? const Icon(Icons.check) : null,
                onTap: () {
                  Store.i.mode = m;
                  Store.i.save();
                },
              ),
          ],
        ),
      ),
    );
  }
}
