import 'dart:async';

import 'package:material_ui/material_ui.dart';
import 'package:webview_flutter/webview_flutter.dart';
import 'package:flutter/services.dart';
import 'package:flutter/foundation.dart' show kDebugMode;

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

  static const Duration websiteTimeout = Duration(seconds: 30);

  static const Color parishColor = Color(0xFF294F53);

  late final WebViewController controller;

  final ConnectivityService connectivityService = ConnectivityService();

  StreamSubscription<bool>? connectivitySubscription;

  Timer? loadingTimeoutTimer;

  int loadingProgress = 0;
  int selectedIndex = 0;

  bool scrollToNews = false;
  bool pdfViewerOpen = false;
  bool externalLinkOpening = false;

  bool checkingConnectivity = true;
  bool hasNetworkConnection = true;
  bool websiteLoadFailed = false;
  bool retryInProgress = false;
  bool pageLoading = false;
  bool recoveringWebsite = false;
  String? recoveryUrl;

  String lastRequestedUrl = homeUrl;

  String websiteErrorMessage =
      'The website may be temporarily unavailable. '
      'Please try again.';

  @override
  void initState() {
    super.initState();

    WidgetsBinding.instance.addObserver(this);

    controller = WebViewController()
      ..setJavaScriptMode(JavaScriptMode.unrestricted)
      ..setNavigationDelegate(
        NavigationDelegate(
          onNavigationRequest: handleNavigation,
          onPageStarted: handlePageStarted,
          onProgress: handleLoadingProgress,
          onPageFinished: handlePageFinished,
          onWebResourceError: handleWebResourceError,
          onHttpError: handleHttpError,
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
        logDebug('Connectivity monitoring error: $error');
      },
    );

    bool connected = true;

    try {
      connected = await connectivityService.hasNetworkConnection();
    } catch (error) {
      logDebug('Initial connectivity check failed: $error');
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

      if (!connected) {
        pageLoading = false;
      }
    });

    logDebug('Network connection available: $connected');

    if (!connected) {
      cancelLoadingTimeout();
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
      logDebug('Connectivity check failed: $error');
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
      logDebug('Retry failed: $error');

      showWebsiteError(
        'Unable to reconnect to the parish website. '
        'Please check your internet connection '
        'and try again.',
      );
    } finally {
      if (mounted) {
        setState(() {
          retryInProgress = false;
        });
      }
    }
  }

  // LOADING TIMEOUT MANAGEMENT

  void startLoadingTimeout() {
    cancelLoadingTimeout();

    loadingTimeoutTimer = Timer(websiteTimeout, () {
      if (!mounted || !pageLoading || !hasNetworkConnection) {
        return;
      }

      logDebug('Website loading timeout: $lastRequestedUrl');

      showWebsiteError(
        'The parish website is taking longer than '
        'expected to respond. Your internet connection '
        'may be slow or temporarily unavailable. '
        'Please try again.',
      );
    });
  }

  void cancelLoadingTimeout() {
    loadingTimeoutTimer?.cancel();
    loadingTimeoutTimer = null;
  }

  void logDebug(String message) {
    if (kDebugMode) {
      debugPrint(message);
    }
  }

  // WEBSITE LOADING

  Future<void> loadParishPage(String url) async {
    if (!mounted) return;

    final uri = Uri.tryParse(url);
    if (uri == null || !ExternalLinkService.isParishWebsite(uri)) {
      logDebug('Blocked unsupported parish URL.');
      return;
    }

    lastRequestedUrl = url;

    if (!hasNetworkConnection) {
      return;
    }

    setState(() {
      if (websiteLoadFailed || recoveringWebsite) {
        recoveringWebsite = true;
        recoveryUrl = url;
      }
      websiteLoadFailed = false;
      loadingProgress = 0;
      pageLoading = true;
    });

    startLoadingTimeout();

    try {
      await controller.loadRequest(uri);
    } catch (error) {
      logDebug('Website loading error: $error');

      showWebsiteError(
        'Unable to load the parish website. '
        'Please check your internet connection '
        'and try again.',
      );
    }
  }

  void handlePageStarted(String url) {
    if (!mounted || !hasNetworkConnection) {
      return;
    }

    if (recoveringWebsite && !_matchesRecoveryUrl(url)) return;

    final uri = Uri.tryParse(url);

    if (uri != null && ExternalLinkService.isParishWebsite(uri)) {
      lastRequestedUrl = url;
    }

    if (websiteLoadFailed) return;

    setState(() {
      loadingProgress = 0;
      pageLoading = true;
    });

    if (loadingTimeoutTimer == null) {
      startLoadingTimeout();
    }
  }

  void handleLoadingProgress(int progress) {
    if (!mounted || websiteLoadFailed || !hasNetworkConnection) {
      return;
    }

    setState(() {
      loadingProgress = progress;
    });
  }

  bool _matchesRecoveryUrl(String url) {
    final expected = Uri.tryParse(recoveryUrl ?? '');
    final actual = Uri.tryParse(url);
    return expected != null &&
        actual != null &&
        expected.removeFragment() == actual.removeFragment();
  }

  Future<void> handlePageFinished(String url) async {
    if (!mounted || websiteLoadFailed || !hasNetworkConnection) {
      return;
    }

    if (recoveringWebsite && !_matchesRecoveryUrl(url)) return;

    cancelLoadingTimeout();

    setState(() {
      recoveringWebsite = false;
      recoveryUrl = null;
      loadingProgress = 100;
      pageLoading = false;
    });

    await enableSameWindowLinks();

    if (scrollToNews) {
      scrollToNews = false;
      await jumpToNews();
    }
  }

  // WEBSITE ERROR HANDLING

  void showWebsiteError(String message) {
    cancelLoadingTimeout();

    if (!mounted) return;

    setState(() {
      websiteLoadFailed = true;
      recoveringWebsite = false;
      recoveryUrl = null;
      websiteErrorMessage = message;
      loadingProgress = 100;
      pageLoading = false;
    });
  }

  void handleWebResourceError(WebResourceError error) {
    logDebug('WebView error: ${error.description}');

    // Ignore errors involving embedded resources.
    if (error.isForMainFrame != true) {
      return;
    }

    showWebsiteError(
      'The parish website could not be reached. '
      'Please check your internet connection '
      'and try again.',
    );
  }

  void handleHttpError(HttpResponseError error) {
    final statusCode = error.response?.statusCode;
    final requestUri = error.request?.uri;
    final expectedUri = Uri.tryParse(lastRequestedUrl);

    logDebug('HTTP response error: $statusCode - $requestUri');

    if (requestUri == null || expectedUri == null) {
      return;
    }

    if (requestUri.removeFragment() != expectedUri.removeFragment()) {
      return;
    }

    if (statusCode == null || statusCode < 400) {
      return;
    }

    if (statusCode == 404) {
      showWebsiteError(
        'The requested parish webpage could not '
        'be found. Try again or select another '
        'section of the app.',
      );
    } else if (statusCode >= 500) {
      showWebsiteError(
        'The parish website is temporarily '
        'unavailable. Please try again later.',
      );
    } else {
      showWebsiteError(
        'The parish website returned an error '
        '(HTTP $statusCode). Please try again.',
      );
    }
  }

  // WEBSITE NAVIGATION

  Future<NavigationDecision> handleNavigation(NavigationRequest request) async {
    final uri = Uri.tryParse(request.url);

    if (uri == null) {
      return NavigationDecision.prevent;
    }

    logDebug('Navigation request: ${request.url}');

    if (!request.isMainFrame) {
      return ExternalLinkService.isSecureWebLink(uri) ||
              uri.toString() == 'about:blank'
          ? NavigationDecision.navigate
          : NavigationDecision.prevent;
    }

    if (ExternalLinkService.isPdfLink(uri)) {
      openNativePdf(uri);
      return NavigationDecision.prevent;
    }

    if (ExternalLinkService.isTelephoneLink(uri)) {
      openExternalLink(uri);
      return NavigationDecision.prevent;
    }

    if (ExternalLinkService.isEmailLink(uri)) {
      openExternalLink(uri);
      return NavigationDecision.prevent;
    }

    if (ExternalLinkService.isMapLink(uri)) {
      openExternalLink(uri);
      return NavigationDecision.prevent;
    }

    if (ExternalLinkService.isParishWebsite(uri)) {
      if (!recoveringWebsite || _matchesRecoveryUrl(request.url)) {
        lastRequestedUrl = request.url;
      }

      return NavigationDecision.navigate;
    }

    if (ExternalLinkService.isExternalWebsite(uri)) {
      openExternalLink(uri);
      return NavigationDecision.prevent;
    }

    return NavigationDecision.prevent;
  }

  Future<void> openExternalLink(Uri uri) async {
    if (!mounted ||
        externalLinkOpening ||
        !ExternalLinkService.isSupportedExternalLink(uri)) {
      return;
    }

    externalLinkOpening = true;

    logDebug('Opening external link: $uri');

    try {
      final opened = await ExternalLinkService.openExternalLink(uri);

      if (!opened && mounted) {
        showLinkError(uri);
      }
    } catch (error) {
      logDebug('External link error: $error');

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

    logDebug('Opening native PDF viewer: $uri');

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
      final currentUrl = await controller.currentUrl();
      final uri = Uri.tryParse(currentUrl ?? '');
      if (!mounted ||
          uri == null ||
          !ExternalLinkService.isParishWebsite(uri)) {
        return;
      }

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
      logDebug('Link handler error: $error');
    }
  }

  Future<void> jumpToNews() async {
    try {
      final currentUrl = await controller.currentUrl();
      final uri = Uri.tryParse(currentUrl ?? '');
      if (!mounted ||
          uri == null ||
          !ExternalLinkService.isParishWebsite(uri)) {
        return;
      }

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
      logDebug('News navigation error: $error');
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
        if (!hasNetworkConnection || websiteLoadFailed || recoveringWebsite) {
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
    if (!hasNetworkConnection || websiteLoadFailed || recoveringWebsite) {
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
                color: parishColor,
              ),

              const SizedBox(height: 24),

              const Text(
                'Unable to load the parish website',
                textAlign: TextAlign.center,
                style: TextStyle(fontSize: 22, fontWeight: FontWeight.bold),
              ),

              const SizedBox(height: 16),

              Text(
                websiteErrorMessage,
                textAlign: TextAlign.center,
                style: const TextStyle(fontSize: 16),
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

  // LOADING INDICATOR

  Widget buildLoadingIndicator() {
    return Column(
      children: [
        LinearProgressIndicator(
          value: loadingProgress > 0 && loadingProgress < 100
              ? loadingProgress / 100
              : null,
        ),
        Container(
          width: double.infinity,
          padding: const EdgeInsets.symmetric(vertical: 6, horizontal: 12),
          color: Theme.of(context).colorScheme.surface,
          child: Text(
            loadingProgress > 0 && loadingProgress < 100
                ? 'Loading parish website... '
                      '$loadingProgress%'
                : 'Loading parish website...',
            textAlign: TextAlign.center,
            style: const TextStyle(fontSize: 12, color: parishColor),
          ),
        ),
      ],
    );
  }

  // APPLICATION BODY

  Widget buildBody() {
    return Stack(
      fit: StackFit.expand,
      children: [
        Offstage(
          offstage:
              checkingConnectivity ||
              !hasNetworkConnection ||
              websiteLoadFailed ||
              recoveringWebsite,
          child: Column(
            children: [
              if (pageLoading) buildLoadingIndicator(),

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
          buildWebsiteErrorScreen()
        else if (recoveringWebsite)
          ColoredBox(
            color: Theme.of(context).colorScheme.surface,
            child: Column(
              children: [
                buildLoadingIndicator(),
                const Expanded(
                  child: Center(child: CircularProgressIndicator()),
                ),
              ],
            ),
          ),
      ],
    );
  }

  // RESOURCE CLEANUP

  @override
  void dispose() {
    WidgetsBinding.instance.removeObserver(this);

    cancelLoadingTimeout();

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

        if (!hasNetworkConnection || websiteLoadFailed || recoveringWebsite) {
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
          backgroundColor: parishColor,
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
