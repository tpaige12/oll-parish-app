import 'dart:io';

import 'package:material_ui/material_ui.dart';
import 'package:http/http.dart' as http;
import 'package:path_provider/path_provider.dart';
import 'package:share_plus/share_plus.dart';

import 'bulletin_storage.dart';

class BulletinSharing {
  static Future<File> prepareBulletin(Uri uri) async {
    final savedFile = await BulletinStorage.getBulletinFile(uri);

    if (await savedFile.exists()) {
      return savedFile;
    }

    final response = await http.get(uri).timeout(const Duration(seconds: 60));

    if (response.statusCode != 200) {
      throw Exception('Download failed: HTTP ${response.statusCode}');
    }

    final bytes = response.bodyBytes;

    if (bytes.length < 5 || String.fromCharCodes(bytes.take(5)) != '%PDF-') {
      throw Exception('Invalid PDF file.');
    }

    final tempDirectory = await getTemporaryDirectory();

    final shareRoot = Directory('${tempDirectory.path}/shared_bulletins');

    await shareRoot.create(recursive: true);

    final shareDirectory = await shareRoot.createTemp('share_');

    final fileName = BulletinStorage.getFileName(uri);

    final file = File('${shareDirectory.path}/$fileName');

    await file.writeAsBytes(bytes, flush: true);

    return file;
  }

  static Future<void> shareFile(
    File file, {
    required Rect sharePositionOrigin,
  }) async {
    if (!await file.exists()) {
      throw Exception('Bulletin file not found.');
    }

    await SharePlus.instance.share(
      ShareParams(
        files: [XFile(file.path, mimeType: 'application/pdf')],
        subject: 'Our Lady of the Lake Parish Bulletin',
        sharePositionOrigin: sharePositionOrigin,
      ),
    );
  }
}
