import 'package:material_ui/material_ui.dart';
import 'package:webview_flutter/webview_flutter.dart';
import 'package:flutter/services.dart';

import 'screens/pdf_viewer_screen.dart';
import 'screens/saved_bulletins_screen.dart';
import 'services/external_link_service.dart';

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
        colorScheme: ColorScheme.fromSeed(seedColor: const Color(0xFF294F53)),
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

  static const String bulletinUrl = 'https://www.ollsouthwick.org/bulletin';

  static const String massTimesUrl = 'https://www.ollsouthwick.org/#MassTimes';

  late final WebViewController controller;

  int loadingProgress = 0;
  int selectedIndex = 0;

  bool scrollToNews = false;
  bool pdfViewerOpen = false;
  bool externalLinkOpening = false;

  @override
  void initState() {
    super.initState();

    controller = WebViewController()
      ..setJavaScriptMode(JavaScriptMode.unrestricted)
      ..setNavigationDelegate(
        NavigationDelegate(
          onNavigationRequest: handleNavigation,
          onPageStarted: (String url) {
            if (mounted) {
              setState(() {
                loadingProgress = 0;
              });
            }
          },
          onProgress: (int progress) {
            if (mounted) {
              setState(() {
                loadingProgress = progress;
              });
            }
          },
          onPageFinished: (String url) async {
            await enableSameWindowLinks();

            if (scrollToNews) {
              scrollToNews = false;
              await jumpToNews();
            }
          },
        ),
      )
      ..loadRequest(Uri.parse(homeUrl));
  }

  Future<NavigationDecision> handleNavigation(NavigationRequest request) async {
    final uri = Uri.tryParse(request.url);

    if (uri == null) {
      return NavigationDecision.prevent;
    }

    debugPrint('Navigation request: ${request.url}');

    // Preserve embedded website content.
    if (!request.isMainFrame) {
      return NavigationDecision.navigate;
    }

    // Preserve native PDF viewing.
    if (ExternalLinkService.isPdfLink(uri)) {
      openNativePdf(uri);
      return NavigationDecision.prevent;
    }

    // Open the native telephone dialer.
    if (ExternalLinkService.isTelephoneLink(uri)) {
      openExternalLink(uri);
      return NavigationDecision.prevent;
    }

    // Open the native email application.
    if (ExternalLinkService.isEmailLink(uri)) {
      openExternalLink(uri);
      return NavigationDecision.prevent;
    }

    // Open mapping links externally.
    if (ExternalLinkService.isMapLink(uri)) {
      openExternalLink(uri);
      return NavigationDecision.prevent;
    }

    // Keep parish website navigation inside the app.
    if (ExternalLinkService.isParishWebsite(uri)) {
      return NavigationDecision.navigate;
    }

    // Open external websites outside the parish app.
    if (ExternalLinkService.isExternalWebsite(uri)) {
      openExternalLink(uri);
      return NavigationDecision.prevent;
    }

    // Preserve other existing navigation behavior.
    return NavigationDecision.navigate;
  }

  Future<void> openExternalLink(Uri uri) async {
    if (!mounted || externalLinkOpening) return;

    externalLinkOpening = true;

    debugPrint('Opening external link: $uri');

    try {
      final opened = await ExternalLinkService.openExternalLink(uri);

      if (!opened && mounted) {
        showLinkError(uri);
      }
    } catch (error) {
      debugPrint('External link error: $error');

      if (mounted) {
        showLinkError(uri);
      }
    } finally {
      externalLinkOpening = false;
    }
  }

  void showLinkError(Uri uri) {
    String message = 'Unable to open this link.';

    if (ExternalLinkService.isTelephoneLink(uri)) {
      message = 'Unable to open the telephone dialer.';
    } else if (ExternalLinkService.isEmailLink(uri)) {
      message = 'Unable to open an email application.';
    } else if (ExternalLinkService.isMapLink(uri)) {
      message = 'Unable to open the mapping application.';
    } else if (ExternalLinkService.isExternalWebsite(uri)) {
      message = 'Unable to open the external website.';
    }

    ScaffoldMessenger.of(context)
        .showSnackBar(SnackBar(content: Text(message)));
  }

  Future<void> openNativePdf(Uri uri) async {
    if (!mounted || pdfViewerOpen) return;

    pdfViewerOpen = true;

    debugPrint('Opening native PDF viewer: $uri');

    try {
      await Navigator.of(context).push(
        MaterialPageRoute<void>(
          builder: (context) => PdfViewerScreen(pdfUri: uri),
        ),
      );
    } finally {
      pdfViewerOpen = false;
    }
  }

  Future<void> openSavedBulletins() async {
    if (!mounted) return;

    await Navigator.of(context).push(
      MaterialPageRoute<void>(
        builder: (context) => const SavedBulletinsScreen(),
      ),
    );
  }

  Future<void> enableSameWindowLinks() async {
    await controller.runJavaScript('''
      (function() {
        if (window.parishLinkHandlerInstalled) return;

        window.parishLinkHandlerInstalled = true;

        document.addEventListener('click', function(event) {
          const link = event.target.closest('a[href]');

          if (link && link.target.toLowerCase() === '_blank') {
            link.target = '_self';
          }
        }, true);
      })();
    ''');
  }

  Future<void> jumpToNews() async {
    await controller.runJavaScript('''
      (function() {
        const headings = document.querySelectorAll(
          'h1, h2, h3, h4, h5, h6'
        );

        for (const heading of headings) {
          if (heading.textContent
              .toLowerCase()
              .includes('flocknote community')) {
            heading.scrollIntoView({
              behavior: 'smooth',
              block: 'start'
            });
            break;
          }
        }
      })();
    ''');
  }

  Future<void> navigateTo(int index) async {
    setState(() {
      selectedIndex = index;
    });

    scrollToNews = false;

    switch (index) {
      case 0:
        await controller.loadRequest(Uri.parse(homeUrl));
        break;

      case 1:
        await controller.loadRequest(Uri.parse(bulletinUrl));
        break;

      case 2:
        final currentUrl = await controller.currentUrl();

        if (currentUrl == homeUrl || currentUrl == massTimesUrl) {
          await jumpToNews();
        } else {
          scrollToNews = true;
          await controller.loadRequest(Uri.parse(homeUrl));
        }
        break;

      case 3:
        await controller.loadRequest(Uri.parse(massTimesUrl));
        break;
    }
  }

  Future<void> goBack() async {
    if (await controller.canGoBack()) {
      await controller.goBack();
    } else {
      await navigateTo(0);
    }
  }

  @override
  Widget build(BuildContext context) {
    return PopScope(
      canPop: false,
      onPopInvokedWithResult: (didPop, result) async {
        if (didPop) return;

        if (await controller.canGoBack()) {
          await controller.goBack();
        } else {
          final currentUrl = await controller.currentUrl();

          if (currentUrl != homeUrl) {
            await navigateTo(0);
          } else {
            await SystemNavigator.pop();
          }
        }
      },
      child: Scaffold(
        appBar: AppBar(
          backgroundColor: const Color(0xFF294F53),
          foregroundColor: Colors.white,
          title: const Text('Our Lady of the Lake'),
          leading: IconButton(
            icon: const Icon(Icons.arrow_back),
            tooltip: 'Back',
            onPressed: goBack,
          ),
          actions: [
            if (selectedIndex == 1)
              IconButton(
                icon: const Icon(Icons.folder_open),
                tooltip: 'Saved Bulletins',
                onPressed: openSavedBulletins,
              ),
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
        bottomNavigationBar: NavigationBar(
          selectedIndex: selectedIndex,
          onDestinationSelected: navigateTo,
          destinations: const [
            NavigationDestination(
              icon: Icon(Icons.home_outlined),
              selectedIcon: Icon(Icons.home),
              label: 'Home',
            ),
            NavigationDestination(
              icon: Icon(Icons.description_outlined),
              selectedIcon: Icon(Icons.description),
              label: 'Bulletins',
            ),
            NavigationDestination(
              icon: Icon(Icons.notifications_outlined),
              selectedIcon: Icon(Icons.notifications),
              label: 'News',
            ),
            NavigationDestination(
              icon: Icon(Icons.church_outlined),
              selectedIcon: Icon(Icons.church),
              label: 'Mass Times',
            ),
          ],
        ),
      ),
    );
  }
}
