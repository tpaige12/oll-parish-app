import 'package:material_ui/material_ui.dart';
import 'package:pdfrx/pdfrx.dart';

import '../services/bulletin_storage.dart';

class PdfViewerScreen extends StatefulWidget {
  final Uri pdfUri;

  const PdfViewerScreen({super.key, required this.pdfUri});

  @override
  State<PdfViewerScreen> createState() => _PdfViewerScreenState();
}

class _PdfViewerScreenState extends State<PdfViewerScreen> {
  bool isDownloading = false;
  bool isDownloaded = false;
  bool isChecking = true;

  @override
  void initState() {
    super.initState();
    checkDownloadStatus();
  }

  Future<void> checkDownloadStatus() async {
    try {
      final downloaded = await BulletinStorage.isDownloaded(widget.pdfUri);

      if (!mounted) return;

      setState(() {
        isDownloaded = downloaded;
      });
    } catch (error) {
      debugPrint('Download status error: $error');
    } finally {
      if (mounted) {
        setState(() {
          isChecking = false;
        });
      }
    }
  }

  Future<void> downloadBulletin() async {
    if (isDownloading || isDownloaded) return;

    setState(() {
      isDownloading = true;
    });

    try {
      final file = await BulletinStorage.downloadBulletin(widget.pdfUri);

      debugPrint('Bulletin saved: ${file.path}');

      if (!mounted) return;

      setState(() {
        isDownloaded = true;
      });

      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Bulletin saved for offline reading.')),
      );
    } catch (error) {
      debugPrint('Bulletin download error: $error');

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

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        backgroundColor: const Color(0xFF294F53),
        foregroundColor: Colors.white,
        title: const Text('Parish Bulletin'),
        actions: [
          if (isChecking || isDownloading)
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
              onPressed: downloadBulletin,
            ),
        ],
      ),
      body: SafeArea(child: PdfViewer.uri(widget.pdfUri)),
    );
  }
}
