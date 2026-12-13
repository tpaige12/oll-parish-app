import 'dart:io';

import 'package:http/http.dart' as http;
import 'package:path_provider/path_provider.dart';

class BulletinStorage {
  static Future<Directory> getBulletinDirectory() async {
    final appDirectory = await getApplicationDocumentsDirectory();

    final bulletinDirectory = Directory('${appDirectory.path}/bulletins');

    if (!await bulletinDirectory.exists()) {
      await bulletinDirectory.create(recursive: true);
    }

    return bulletinDirectory;
  }

  static String getFileName(Uri uri) {
    if (uri.pathSegments.isEmpty) {
      throw ArgumentError('Invalid bulletin URL.');
    }

    final fileName = uri.pathSegments.last;

    if (!RegExp(
      r'^[a-zA-Z0-9_-]+\.pdf$',
      caseSensitive: false,
    ).hasMatch(fileName)) {
      throw ArgumentError('Invalid bulletin filename.');
    }

    return fileName;
  }

  static Future<File> getBulletinFile(Uri uri) async {
    final directory = await getBulletinDirectory();
    final fileName = getFileName(uri);

    return File('${directory.path}/$fileName');
  }

  static Future<bool> isDownloaded(Uri uri) async {
    final file = await getBulletinFile(uri);
    return await file.exists();
  }

  static Future<File> downloadBulletin(Uri uri) async {
    final file = await getBulletinFile(uri);

    if (await file.exists()) {
      return file;
    }

    final response = await http.get(uri).timeout(const Duration(seconds: 60));

    if (response.statusCode != 200) {
      throw Exception('Download failed: HTTP ${response.statusCode}');
    }

    final bytes = response.bodyBytes;

    if (bytes.length < 5 || String.fromCharCodes(bytes.take(5)) != '%PDF-') {
      throw Exception('Downloaded file is not a valid PDF.');
    }

    final temporaryFile = File('${file.path}.tmp');

    try {
      await temporaryFile.writeAsBytes(bytes, flush: true);

      return await temporaryFile.rename(file.path);
    } finally {
      if (await temporaryFile.exists()) {
        await temporaryFile.delete();
      }
    }
  }

  static Future<List<File>> getSavedBulletins() async {
    final directory = await getBulletinDirectory();

    final files = await directory
        .list()
        .where(
          (entity) =>
              entity is File && entity.path.toLowerCase().endsWith('.pdf'),
        )
        .cast<File>()
        .toList();

    files.sort((a, b) => b.path.compareTo(a.path));

    return files;
  }

  static Future<void> deleteBulletin(File file) async {
    if (await file.exists()) {
      await file.delete();
    }
  }
}
