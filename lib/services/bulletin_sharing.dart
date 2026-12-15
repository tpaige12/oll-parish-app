import 'dart:io';

import 'package:material_ui/material_ui.dart';
import 'package:path_provider/path_provider.dart';
import 'package:share_plus/share_plus.dart';

import 'bulletin_storage.dart';
import 'secure_pdf_service.dart';

class BulletinSharing {
  static const Duration temporaryFileRetention = Duration(days: 1);

  static Future<Directory> getShareRoot() async {
    final tempDirectory = await getTemporaryDirectory();

    final shareRoot = Directory('${tempDirectory.path}/shared_bulletins');

    await shareRoot.create(recursive: true);

    return shareRoot;
  }

  static Future<void> cleanupOldShareFiles() async {
    try {
      final shareRoot = await getShareRoot();

      final cutoff = DateTime.now().subtract(temporaryFileRetention);

      await for (final entity in shareRoot.list(followLinks: false)) {
        if (entity is! Directory) continue;

        final name = entity.uri.pathSegments
            .where((segment) => segment.isNotEmpty)
            .last;

        if (!name.startsWith('share_')) continue;

        try {
          final details = await entity.stat();

          if (details.modified.isBefore(cutoff)) {
            await entity.delete(recursive: true);
          }
        } on FileSystemException {
          // Cleanup failure must not prevent sharing.
        }
      }
    } on FileSystemException {
      // Cleanup failure must not prevent sharing.
    }
  }

  static Future<File> prepareBulletin(Uri uri) async {
    SecurePdfService.validateUrl(uri);

    await cleanupOldShareFiles();

    final savedFile = await BulletinStorage.getBulletinFile(uri);

    if (await savedFile.exists()) {
      return savedFile;
    }

    final bytes = await SecurePdfService.fetchPdf(uri);

    final shareRoot = await getShareRoot();

    final shareDirectory = await shareRoot.createTemp('share_');

    final fileName = BulletinStorage.getFileName(uri);

    final file = File('${shareDirectory.path}/$fileName');

    try {
      await file.writeAsBytes(bytes, flush: true);

      return file;
    } catch (_) {
      try {
        await shareDirectory.delete(recursive: true);
      } on FileSystemException {
        // Preserve the original error.
      }

      rethrow;
    }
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
