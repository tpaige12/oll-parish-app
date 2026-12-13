import 'package:material_ui/material_ui.dart';
import 'package:pdfrx/pdfrx.dart';

class PdfViewerScreen extends StatelessWidget {
  final Uri pdfUri;

  const PdfViewerScreen({
    super.key,
    required this.pdfUri,
  });

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        backgroundColor: const Color(0xFF294F53),
        foregroundColor: Colors.white,
        title: const Text('Parish Bulletin'),
      ),
      body: SafeArea(
        child: PdfViewer.uri(pdfUri),
      ),
    );
  }
}