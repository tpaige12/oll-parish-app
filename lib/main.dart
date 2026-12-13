import 'package:material_ui/material_ui.dart';
import 'package:webview_flutter/webview_flutter.dart';

void main() {
  runApp(const ParishApp());
}

class ParishApp extends StatelessWidget {
  const ParishApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'Our Lady of the Lake',
      debugShowCheckedModeBanner: false,
      theme: ThemeData(
        colorScheme: ColorScheme.fromSeed(seedColor: const Color(0xFF17365D)),
        useMaterial3: true,
      ),
      home: const ParishHomePage(),
    );
  }
}

class ParishHomePage extends StatefulWidget {
  const ParishHomePage({super.key});

  @override
  State<ParishHomePage> createState() => _ParishHomePageState();
}

class _ParishHomePageState extends State<ParishHomePage> {
  static const String homeUrl = 'https://www.ollsouthwick.org/';

  late final WebViewController controller;

  int loadingProgress = 0;

  @override
  void initState() {
    super.initState();

    controller = WebViewController()
      ..setJavaScriptMode(JavaScriptMode.unrestricted)
      ..setNavigationDelegate(
        NavigationDelegate(
          onProgress: (int progress) {
            if (mounted) {
              setState(() {
                loadingProgress = progress;
              });
            }
          },
        ),
      )
      ..loadRequest(Uri.parse(homeUrl));
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        backgroundColor: const Color(0xFF17365D),
        foregroundColor: Colors.white,
        title: const Text('Our Lady of the Lake'),
        actions: [
          IconButton(
            icon: const Icon(Icons.refresh),
            tooltip: 'Refresh',
            onPressed: () {
              controller.reload();
            },
          ),
        ],
      ),
      body: SafeArea(
        child: Column(
          children: [
            if (loadingProgress < 100)
              LinearProgressIndicator(value: loadingProgress / 100),
            Expanded(child: WebViewWidget(controller: controller)),
          ],
        ),
      ),
      bottomNavigationBar: BottomAppBar(
        child: Row(
          mainAxisAlignment: MainAxisAlignment.spaceEvenly,
          children: [
            IconButton(
              icon: const Icon(Icons.arrow_back),
              tooltip: 'Back',
              onPressed: () async {
                if (await controller.canGoBack()) {
                  await controller.goBack();
                }
              },
            ),
            IconButton(
              icon: const Icon(Icons.home),
              tooltip: 'Home',
              onPressed: () {
                controller.loadRequest(Uri.parse(homeUrl));
              },
            ),
            IconButton(
              icon: const Icon(Icons.arrow_forward),
              tooltip: 'Forward',
              onPressed: () async {
                if (await controller.canGoForward()) {
                  await controller.goForward();
                }
              },
            ),
          ],
        ),
      ),
    );
  }
}

