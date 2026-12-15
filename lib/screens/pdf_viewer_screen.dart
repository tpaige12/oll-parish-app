import 'dart:io';

import 'package:flutter/foundation.dart';
import 'package:material_ui/material_ui.dart';
import 'package:path_provider/path_provider.dart';
import 'package:pdfrx/pdfrx.dart';

import '../services/bulletin_storage.dart';
import '../services/bulletin_sharing.dart';
import '../services/secure_pdf_service.dart';

class PdfViewerScreen extends StatefulWidget {
  final Uri pdfUri;

  const PdfViewerScreen({super.key, required this.pdfUri});

  @override
  State<PdfViewerScreen> createState() => _PdfViewerScreenState();
}

class _PdfViewerScreenState extends State<PdfViewerScreen> {
  bool isDownloading = false;
  bool isDownloaded = false;
  bool isLoading = true;
  bool isSharing = false;
  bool hasLoadError = false;

  File? viewingFile;
  Directory? viewingDirectory;

  @override
  void initState() {
    super.initState();
    loadBulletin();
  }

  void logDebug(String message) {
    if (kDebugMode) {
      debugPrint(message);
    }
  }

  Future<void> cleanupViewingDirectory(Directory? directory) async {
    if (directory == null) return;

    try {
      if (await directory.exists()) {
        await directory.delete(recursive: true);
      }
    } on FileSystemException catch (error) {
      logDebug('Temporary PDF cleanup error: $error');
    }
  }

  Future<void> loadBulletin() async {
    Directory? temporaryDirectory;

    setState(() {
      isLoading = true;
      hasLoadError = false;
      viewingFile = null;
    });

    try {
      SecurePdfService.validateUrl(widget.pdfUri);

      final savedFile = await BulletinStorage.getBulletinFile(widget.pdfUri);

      if (await savedFile.exists()) {
        if (!mounted) return;

        setState(() {
          viewingFile = savedFile;
          isDownloaded = true;
          isLoading = false;
        });

        return;
      }

      final bytes = await SecurePdfService.fetchPdf(widget.pdfUri);

      if (!mounted) return;

      final tempDirectory = await getTemporaryDirectory();

      final viewingRoot = Directory('${tempDirectory.path}/viewed_bulletins');

      await viewingRoot.create(recursive: true);

      temporaryDirectory = await viewingRoot.createTemp('view_');

      final fileName = BulletinStorage.getFileName(widget.pdfUri);

      final file = File('${temporaryDirectory.path}/$fileName');

      await file.writeAsBytes(bytes, flush: true);

      if (!mounted) {
        await cleanupViewingDirectory(temporaryDirectory);
        return;
      }

      setState(() {
        viewingDirectory = temporaryDirectory;
        viewingFile = file;
        isDownloaded = false;
        isLoading = false;
      });
    } catch (error) {
      logDebug('PDF loading error: $error');

      await cleanupViewingDirectory(temporaryDirectory);

      if (!mounted) return;

      setState(() {
        isLoading = false;
        hasLoadError = true;
      });
    }
  }

  Future<void> downloadBulletin() async {
    if (isDownloading ||
        isDownloaded ||
        isSharing ||
        isLoading ||
        hasLoadError) {
      return;
    }

    setState(() {
      isDownloading = true;
    });

    try {
      final file = await BulletinStorage.downloadBulletin(widget.pdfUri);

      logDebug('Bulletin saved: ${file.path}');

      if (!mounted) return;

      setState(() {
        isDownloaded = true;
      });

      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Bulletin saved for offline reading.')),
      );
    } catch (error) {
      logDebug('Bulletin download error: $error');

      if (!mounted) return;

      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('Unable to download bulletin. Please try again.'),
        ),
      );
    } finally {
      if (mounted) {
        setState(() {
          isDownloading = false;
        });
      }
    }
  }

  Future<void> shareBulletin(BuildContext buttonContext) async {
    if (isSharing || isDownloading || isLoading || hasLoadError) {
      return;
    }

    final box = buttonContext.findRenderObject() as RenderBox?;

    if (box == null || !box.hasSize) return;

    final shareOrigin = box.localToGlobal(Offset.zero) & box.size;

    setState(() {
      isSharing = true;
    });

    try {
      final file = await BulletinSharing.prepareBulletin(widget.pdfUri);

      if (!mounted) return;

      await BulletinSharing.shareFile(file, sharePositionOrigin: shareOrigin);
    } catch (error) {
      logDebug('Bulletin sharing error: $error');

      if (!mounted) return;

      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('Unable to share bulletin. Please try again.'),
        ),
      );
    } finally {
      if (mounted) {
        setState(() {
          isSharing = false;
        });
      }
    }
  }

  Widget buildViewerBody() {
    if (isLoading) {
      return const Center(
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            CircularProgressIndicator(color: Color(0xFF294F53)),
            SizedBox(height: 20),
            Text('Loading parish bulletin...'),
          ],
        ),
      );
    }

    if (hasLoadError || viewingFile == null) {
      return Center(
        child: Padding(
          padding: const EdgeInsets.all(24),
          child: Column(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              const Icon(
                Icons.picture_as_pdf_outlined,
                size: 64,
                color: Color(0xFF294F53),
              ),
              const SizedBox(height: 20),
              const Text(
                'Unable to load bulletin',
                style: TextStyle(fontSize: 20, fontWeight: FontWeight.bold),
                textAlign: TextAlign.center,
              ),
              const SizedBox(height: 12),
              const Text(
                'Please check your internet connection '
                'and try again.',
                textAlign: TextAlign.center,
              ),
              const SizedBox(height: 24),
              FilledButton.icon(
                onPressed: loadBulletin,
                icon: const Icon(Icons.refresh),
                label: const Text('Try Again'),
              ),
            ],
          ),
        ),
      );
    }

    return PdfViewer.file(viewingFile!.path);
  }

  @override
  void dispose() {
    cleanupViewingDirectory(viewingDirectory);
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        backgroundColor: const Color(0xFF294F53),
        foregroundColor: Colors.white,
        title: const Text('Parish Bulletin'),
        actions: [
          if (isDownloading)
            const Padding(
              padding: EdgeInsets.all(16),
              child: SizedBox(
                width: 22,
                height: 22,
                child: CircularProgressIndicator(
                  strokeWidth: 2,
                  color: Colors.white,
                ),
              ),
            )
          else if (isDownloaded)
            IconButton(
              icon: const Icon(Icons.check_circle),
              tooltip: 'Bulletin already saved',
              onPressed: () {
                ScaffoldMessenger.of(context).showSnackBar(
                  const SnackBar(
                    content: Text('This bulletin is already saved.'),
                  ),
                );
              },
            )
          else
            IconButton(
              icon: const Icon(Icons.download),
              tooltip: 'Download bulletin',
              onPressed: isSharing || isLoading || hasLoadError
                  ? null
                  : downloadBulletin,
            ),
          if (isSharing)
            const Padding(
              padding: EdgeInsets.all(16),
              child: SizedBox(
                width: 22,
                height: 22,
                child: CircularProgressIndicator(
                  strokeWidth: 2,
                  color: Colors.white,
                ),
              ),
            )
          else
            Builder(
              builder: (buttonContext) => IconButton(
                icon: const Icon(Icons.share),
                tooltip: 'Share bulletin',
                onPressed: isDownloading || isLoading || hasLoadError
                    ? null
                    : () => shareBulletin(buttonContext),
              ),
            ),
        ],
      ),
      body: SafeArea(child: buildViewerBody()),
    );
  }
}
