import 'package:url_launcher/url_launcher.dart';

class ExternalLinkService {
  static const Set<String> parishHosts = {
    'ollsouthwick.org',
    'www.ollsouthwick.org',
  };

  static bool isWebLink(Uri uri) {
    return uri.scheme == 'http' || uri.scheme == 'https';
  }

  static bool isParishWebsite(Uri uri) {
    return isWebLink(uri) && parishHosts.contains(uri.host.toLowerCase());
  }

  static bool isPdfLink(Uri uri) {
    return isWebLink(uri) && uri.path.toLowerCase().endsWith('.pdf');
  }

  static bool isTelephoneLink(Uri uri) {
    return uri.scheme == 'tel';
  }

  static bool isEmailLink(Uri uri) {
    return uri.scheme == 'mailto';
  }

  static bool isExternalWebsite(Uri uri) {
    return isWebLink(uri) && !isParishWebsite(uri);
  }

  static Future<bool> openExternalLink(Uri uri) async {
    return await launchUrl(uri, mode: LaunchMode.externalApplication);
  }
}
