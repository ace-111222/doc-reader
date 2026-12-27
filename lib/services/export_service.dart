import 'package:share_plus/share_plus.dart';

Future<void> bagikan(String path) async {
  await SharePlus.instance.share(ShareParams(files: [XFile(path)]));
}
