import 'dart:async';

import 'package:material_ui/material_ui.dart';
import 'package:webview_flutter/webview_flutter.dart';
import 'package:flutter/services.dart';

import 'screens/pdf_viewer_screen.dart';
import 'screens/saved_bulletins_screen.dart';
import 'screens/offline_screen.dart';

import 'services/external_link_service.dart';
import 'services/connectivity_service.dart';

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

class _ParishHomePageState extends State<ParishHomePage>
    with WidgetsBindingObserver {
  static const String homeUrl = 'https://www.ollsouthwick.org/';

  static const String bulletinUrl = 'https://www.ollsouthwick.org/bulletin';

  static const String massTimesUrl = 'https://www.ollsouthwick.org/#MassTimes';

  late final WebViewController controller;

  final ConnectivityService connectivityService = ConnectivityService();

  StreamSubscription<bool>? connectivitySubscription;

  int loadingProgress = 0;
  int selectedIndex = 0;

  bool scrollToNews = false;
  bool pdfViewerOpen = false;
  bool externalLinkOpening = false;

  bool checkingConnectivity = true;
  bool hasNetworkConnection = true;
  bool websiteLoadFailed = false;
  bool retryInProgress = false;

  String lastRequestedUrl = homeUrl;

  @override
  void initState() {
    super.initState();

    WidgetsBinding.instance.addObserver(this);

    controller = WebViewController()
      ..setJavaScriptMode(JavaScriptMode.unrestricted)
      ..setNavigationDelegate(
        NavigationDelegate(
          onNavigationRequest: handleNavigation,

          onPageStarted: (String url) {
            if (!mounted) return;

            final uri = Uri.tryParse(url);

            if (uri != null && ExternalLinkService.isParishWebsite(uri)) {
              lastRequestedUrl = url;
            }

            setState(() {
              loadingProgress = 0;
            });
          },

          onProgress: (int progress) {
            if (mounted) {
              setState(() {
                loadingProgress = progress;
              });
            }
          },

          onPageFinished: (String url) async {
            if (!mounted || websiteLoadFailed || !hasNetworkConnection) {
              return;
            }

            await enableSameWindowLinks();

            if (scrollToNews) {
              scrollToNews = false;
              await jumpToNews();
            }
          },

          onWebResourceError: handleWebResourceError,
        ),
      );

    initializeConnectivity();
  }

  // CONNECTIVITY MANAGEMENT

  Future<void> initializeConnectivity() async {
    connectivitySubscription = connectivityService.connectionChanges.listen(
      (connected) {
        if (!checkingConnectivity) {
          handleConnectivityChange(connected);
        }
      },
      onError: (Object error) {
        debugPrint('Connectivity monitoring error: $error');
      },
    );

    bool connected = true;

    try {
      connected = await connectivityService.hasNetworkConnection();
    } catch (error) {
      debugPrint('Initial connectivity check failed: $error');
    }

    if (!mounted) return;

    setState(() {
      hasNetworkConnection = connected;
      checkingConnectivity = false;
    });

    if (connected) {
      await loadParishPage(homeUrl);
    }
  }

  Future<void> handleConnectivityChange(bool connected) async {
    if (!mounted) return;

    final wasConnected = hasNetworkConnection;

    setState(() {
      hasNetworkConnection = connected;
    });

    debugPrint('Network connection available: $connected');

    if (!connected) {
      return;
    }

    if (!wasConnected) {
      await retryConnection();
    }
  }

  @override
  void didChangeAppLifecycleState(AppLifecycleState state) {
    if (state == AppLifecycleState.resumed) {
      recheckConnectivity();
    }
  }

  Future<void> recheckConnectivity() async {
    if (checkingConnectivity) return;

    try {
      final connected = await connectivityService.hasNetworkConnection();

      if (!mounted) return;

      await handleConnectivityChange(connected);
    } catch (error) {
      debugPrint('Connectivity check failed: $error');
    }
  }

  Future<void> retryConnection() async {
    if (!mounted || retryInProgress) return;

    setState(() {
      retryInProgress = true;
    });

    try {
      final connected = await connectivityService.hasNetworkConnection();

      if (!mounted) return;

      setState(() {
        hasNetworkConnection = connected;
      });

      if (connected) {
        await loadParishPage(lastRequestedUrl);
      }
    } catch (error) {
      debugPrint('Retry failed: $error');

      if (mounted) {
        setState(() {
          websiteLoadFailed = true;
        });
      }
    } finally {
      if (mounted) {
        setState(() {
          retryInProgress = false;
        });
      }
    }
  }

  // WEBSITE LOADING AND ERROR HANDLING

  Future<void> loadParishPage(String url) async {
    if (!mounted) return;

    lastRequestedUrl = url;

    if (!hasNetworkConnection) {
      return;
    }

    setState(() {
      websiteLoadFailed = false;
      loadingProgress = 0;
    });

    try {
      await controller.loadRequest(Uri.parse(url));
    } catch (error) {
      debugPrint('Website loading error: $error');

      if (mounted) {
        setState(() {
          websiteLoadFailed = true;
          loadingProgress = 100;
        });
      }
    }
  }

  void handleWebResourceError(WebResourceError error) {
    debugPrint('WebView error: ${error.description}');

    // Ignore errors involving embedded website resources.
    if (error.isForMainFrame != true) {
      return;
    }

    if (!mounted) return;

    setState(() {
      websiteLoadFailed = true;
      loadingProgress = 100;
    });
  }

  // WEBSITE NAVIGATION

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
      lastRequestedUrl = request.url;

      return NavigationDecision.navigate;
    }

    // Open external websites outside the parish app.
    if (ExternalLinkService.isExternalWebsite(uri)) {
      openExternalLink(uri);
      return NavigationDecision.prevent;
    }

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

  // BULLETIN FUNCTIONALITY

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

  // WEBSITE JAVASCRIPT SUPPORT

  Future<void> enableSameWindowLinks() async {
    try {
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
    } catch (error) {
      debugPrint('Link handler error: $error');
    }
  }

  Future<void> jumpToNews() async {
    try {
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
    } catch (error) {
      debugPrint('News navigation error: $error');
    }
  }

  // NATIVE NAVIGATION

  Future<void> navigateTo(int index) async {
    if (!mounted) return;

    setState(() {
      selectedIndex = index;
    });

    scrollToNews = false;

    switch (index) {
      case 0:
        await loadParishPage(homeUrl);
        break;

      case 1:
        await loadParishPage(bulletinUrl);
        break;

      case 2:
        if (!hasNetworkConnection || websiteLoadFailed) {
          scrollToNews = true;
          await loadParishPage(homeUrl);
          break;
        }

        final currentUrl = await controller.currentUrl();

        if (currentUrl == homeUrl || currentUrl == massTimesUrl) {
          await jumpToNews();
        } else {
          scrollToNews = true;
          await loadParishPage(homeUrl);
        }
        break;

      case 3:
        await loadParishPage(massTimesUrl);
        break;
    }
  }

  Future<void> goBack() async {
    if (!hasNetworkConnection || websiteLoadFailed) {
      await navigateTo(0);
      return;
    }

    if (await controller.canGoBack()) {
      await controller.goBack();
    } else {
      await navigateTo(0);
    }
  }

  // WEBSITE ERROR SCREEN

  Widget buildWebsiteErrorScreen() {
    return Center(
      child: SingleChildScrollView(
        padding: const EdgeInsets.all(24),
        child: ConstrainedBox(
          constraints: const BoxConstraints(maxWidth: 400),
          child: Column(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              const Icon(
                Icons.cloud_off_outlined,
                size: 72,
                color: Color(0xFF294F53),
              ),

              const SizedBox(height: 24),

              const Text(
                'Unable to load the parish website',
                textAlign: TextAlign.center,
                style: TextStyle(fontSize: 22, fontWeight: FontWeight.bold),
              ),

              const SizedBox(height: 16),

              const Text(
                'The website may be temporarily unavailable '
                'or your internet connection may be interrupted. '
                'Please try again.',
                textAlign: TextAlign.center,
                style: TextStyle(fontSize: 16),
              ),

              const SizedBox(height: 24),

              SizedBox(
                width: double.infinity,
                child: FilledButton.icon(
                  onPressed: retryInProgress ? null : retryConnection,
                  icon: const Icon(Icons.refresh),
                  label: const Text('Try Again'),
                ),
              ),

              const SizedBox(height: 12),

              SizedBox(
                width: double.infinity,
                child: OutlinedButton.icon(
                  onPressed: openSavedBulletins,
                  icon: const Icon(Icons.folder_open),
                  label: const Text('Saved Bulletins'),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  // APPLICATION BODY

  Widget buildBody() {
    return Stack(
      fit: StackFit.expand,
      children: [
        // Keep the WebView mounted to preserve its state.
        Offstage(
          offstage:
              checkingConnectivity ||
              !hasNetworkConnection ||
              websiteLoadFailed,
          child: Column(
            children: [
              if (loadingProgress < 100)
                LinearProgressIndicator(value: loadingProgress / 100),
              Expanded(child: WebViewWidget(controller: controller)),
            ],
          ),
        ),

        if (checkingConnectivity)
          const Center(child: CircularProgressIndicator())
        else if (!hasNetworkConnection)
          OfflineScreen(
            onRetry: retryConnection,
            onSavedBulletins: openSavedBulletins,
          )
        else if (websiteLoadFailed)
          buildWebsiteErrorScreen(),
      ],
    );
  }

  // RESOURCE CLEANUP

  @override
  void dispose() {
    WidgetsBinding.instance.removeObserver(this);
    connectivitySubscription?.cancel();

    super.dispose();
  }

  // MAIN APPLICATION INTERFACE

  @override
  Widget build(BuildContext context) {
    return PopScope(
      canPop: false,
      onPopInvokedWithResult: (didPop, result) async {
        if (didPop) return;

        if (!hasNetworkConnection || websiteLoadFailed) {
          if (selectedIndex != 0) {
            await navigateTo(0);
          } else {
            await SystemNavigator.pop();
          }

          return;
        }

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
            if (selectedIndex == 1 ||
                !hasNetworkConnection ||
                websiteLoadFailed)
              IconButton(
                icon: const Icon(Icons.folder_open),
                tooltip: 'Saved Bulletins',
                onPressed: openSavedBulletins,
              ),
            IconButton(
              icon: const Icon(Icons.refresh),
              tooltip: 'Refresh',
              onPressed: retryInProgress ? null : retryConnection,
            ),
          ],
        ),
        body: SafeArea(child: buildBody()),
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
