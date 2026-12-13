import 'dart:io';

import 'package:material_ui/material_ui.dart';
import 'package:pdfrx/pdfrx.dart';

import '../services/bulletin_storage.dart';
import '../services/bulletin_sharing.dart';

class SavedBulletinsScreen extends StatefulWidget {
  const SavedBulletinsScreen({super.key});

  @override
  State<SavedBulletinsScreen> createState() => _SavedBulletinsScreenState();
}

class _SavedBulletinsScreenState extends State<SavedBulletinsScreen> {
  List<File> bulletins = [];
  bool isLoading = true;
  String? loadError;

  @override
  void initState() {
    super.initState();
    loadBulletins();
  }

  Future<void> loadBulletins() async {
    try {
      final files = await BulletinStorage.getSavedBulletins();

      if (!mounted) return;

      setState(() {
        bulletins = files;
        isLoading = false;
        loadError = null;
      });
    } catch (error) {
      debugPrint('Saved bulletins error: $error');

      if (!mounted) return;

      setState(() {
        isLoading = false;
        loadError = 'Unable to load saved bulletins.';
      });
    }
  }

  String bulletinTitle(File file) {
    final name = file.uri.pathSegments.last;

    final match = RegExp(r'^(\d{4})(\d{2})(\d{2})').firstMatch(name);

    if (match == null) return name;

    const months = [
      'January',
      'February',
      'March',
      'April',
      'May',
      'June',
      'July',
      'August',
      'September',
      'October',
      'November',
      'December',
    ];

    final year = match.group(1)!;
    final month = int.parse(match.group(2)!);
    final day = int.parse(match.group(3)!);

    if (month < 1 || month > 12) return name;

    return '${months[month - 1]} $day, $year';
  }

  Future<void> openBulletin(File file) async {
    await Navigator.of(context).push(
      MaterialPageRoute<void>(
        builder: (context) =>
            OfflineBulletinViewer(file: file, title: bulletinTitle(file)),
      ),
    );
  }

  Future<void> deleteBulletin(File file) async {
    final confirmed = await showDialog<bool>(
      context: context,
      builder: (dialogContext) => AlertDialog(
        title: const Text('Delete bulletin?'),
        content: Text(
          'Remove the bulletin for '
          '${bulletinTitle(file)} from this device?',
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(dialogContext, false),
            child: const Text('Cancel'),
          ),
          TextButton(
            onPressed: () => Navigator.pop(dialogContext, true),
            child: const Text('Delete'),
          ),
        ],
      ),
    );

    if (confirmed != true || !mounted) return;

    try {
      await BulletinStorage.deleteBulletin(file);
      await loadBulletins();

      if (!mounted) return;

      ScaffoldMessenger.of(context)
          .showSnackBar(const SnackBar(content: Text('Bulletin deleted.')));
    } catch (error) {
      debugPrint('Delete error: $error');

      if (!mounted) return;

      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Unable to delete bulletin.')),
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        backgroundColor: const Color(0xFF294F53),
        foregroundColor: Colors.white,
        title: const Text('Saved Bulletins'),
      ),
      body: SafeArea(
        child: isLoading
            ? const Center(child: CircularProgressIndicator())
            : loadError != null
            ? Center(child: Text(loadError!))
            : bulletins.isEmpty
            ? const Center(
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    Icon(Icons.folder_open, size: 64),
                    SizedBox(height: 16),
                    Text('No saved bulletins'),
                    SizedBox(height: 8),
                    Text(
                      'Download a bulletin '
                      'to read it offline.',
                    ),
                  ],
                ),
              )
            : ListView.separated(
                itemCount: bulletins.length,
                separatorBuilder: (_, _) => const Divider(height: 1),
                itemBuilder: (context, index) {
                  final file = bulletins[index];

                  return ListTile(
                    leading: const Icon(
                      Icons.picture_as_pdf,
                      color: Color(0xFF294F53),
                    ),
                    title: Text(bulletinTitle(file)),
                    subtitle: FutureBuilder<int>(
                      future: file.length(),
                      builder: (context, snapshot) {
                        if (!snapshot.hasData) {
                          return const Text('Available offline');
                        }

                        final size = snapshot.data! / (1024 * 1024);

                        return Text(
                          '${size.toStringAsFixed(2)} MB'
                          ' • Available offline',
                        );
                      },
                    ),
                    onTap: () => openBulletin(file),
                    trailing: IconButton(
                      icon: const Icon(Icons.delete_outline),
                      tooltip: 'Delete bulletin',
                      onPressed: () => deleteBulletin(file),
                    ),
                  );
                },
              ),
      ),
    );
  }
}

class OfflineBulletinViewer extends StatefulWidget {
  final File file;
  final String title;

  const OfflineBulletinViewer({
    super.key,
    required this.file,
    required this.title,
  });

  @override
  State<OfflineBulletinViewer> createState() => _OfflineBulletinViewerState();
}

class _OfflineBulletinViewerState extends State<OfflineBulletinViewer> {
  bool isSharing = false;

  Future<void> shareBulletin(BuildContext buttonContext) async {
    if (isSharing) return;

    final box = buttonContext.findRenderObject() as RenderBox?;

    if (box == null || !box.hasSize) return;

    final shareOrigin = box.localToGlobal(Offset.zero) & box.size;

    setState(() {
      isSharing = true;
    });

    try {
      await BulletinSharing.shareFile(
        widget.file,
        sharePositionOrigin: shareOrigin,
      );
    } catch (error) {
      debugPrint('Offline bulletin sharing error: $error');

      if (!mounted) return;

      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Unable to share bulletin.')),
      );
    } finally {
      if (mounted) {
        setState(() {
          isSharing = false;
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
        title: Text(widget.title),
        actions: [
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
                onPressed: () => shareBulletin(buttonContext),
              ),
            ),
        ],
      ),
      body: SafeArea(child: PdfViewer.file(widget.file.path)),
    );
  }
}
