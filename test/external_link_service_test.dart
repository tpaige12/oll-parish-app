import 'package:flutter_test/flutter_test.dart';

import 'package:oll_parish_app/services/external_link_service.dart';

void main() {
  group('Trusted parish website validation', () {
    test('Accepts the official parish website', () {
      expect(
        ExternalLinkService.isParishWebsite(
          Uri.parse('https://www.ollsouthwick.org/'),
        ),
        isTrue,
      );
    });

    test('Accepts parish hostname without www', () {
      expect(
        ExternalLinkService.isParishWebsite(
          Uri.parse('https://ollsouthwick.org/'),
        ),
        isTrue,
      );
    });

    test('Accepts parish bulletin page', () {
      expect(
        ExternalLinkService.isParishWebsite(
          Uri.parse('https://www.ollsouthwick.org/bulletin'),
        ),
        isTrue,
      );
    });

    test('Accepts parish Mass Times anchor', () {
      expect(
        ExternalLinkService.isParishWebsite(
          Uri.parse('https://www.ollsouthwick.org/#MassTimes'),
        ),
        isTrue,
      );
    });

    test('Rejects insecure HTTP parish URL', () {
      expect(
        ExternalLinkService.isParishWebsite(
          Uri.parse('http://www.ollsouthwick.org/'),
        ),
        isFalse,
      );
    });

    test('Rejects deceptive hostname suffix', () {
      expect(
        ExternalLinkService.isParishWebsite(
          Uri.parse('https://www.ollsouthwick.org.example.com/'),
        ),
        isFalse,
      );
    });

    test('Rejects deceptive hostname prefix', () {
      expect(
        ExternalLinkService.isParishWebsite(
          Uri.parse('https://fake-ollsouthwick.org/'),
        ),
        isFalse,
      );
    });

    test('Rejects unapproved parish subdomains', () {
      expect(
        ExternalLinkService.isParishWebsite(
          Uri.parse('https://other.ollsouthwick.org/'),
        ),
        isFalse,
      );
    });

    test('Rejects nonstandard HTTPS ports', () {
      expect(
        ExternalLinkService.isParishWebsite(
          Uri.parse('https://www.ollsouthwick.org:8443/'),
        ),
        isFalse,
      );
    });

    test('Rejects embedded credentials', () {
      expect(
        ExternalLinkService.isParishWebsite(
          Uri.parse('https://user:password@ollsouthwick.org/'),
        ),
        isFalse,
      );
    });
  });

  group('PDF link validation', () {
    test('Accepts HTTPS PDF links', () {
      expect(
        ExternalLinkService.isPdfLink(
          Uri.parse('https://example.com/bulletin.pdf'),
        ),
        isTrue,
      );
    });

    test('Accepts uppercase PDF extensions', () {
      expect(
        ExternalLinkService.isPdfLink(
          Uri.parse('https://example.com/bulletin.PDF'),
        ),
        isTrue,
      );
    });

    test('Accepts PDF links with query parameters', () {
      expect(
        ExternalLinkService.isPdfLink(
          Uri.parse('https://example.com/bulletin.pdf?v=2'),
        ),
        isTrue,
      );
    });

    test('Rejects insecure HTTP PDF links', () {
      expect(
        ExternalLinkService.isPdfLink(
          Uri.parse('http://example.com/bulletin.pdf'),
        ),
        isFalse,
      );
    });

    test('Rejects deceptive PDF extensions', () {
      expect(
        ExternalLinkService.isPdfLink(
          Uri.parse('https://example.com/bulletin.pdf.exe'),
        ),
        isFalse,
      );
    });

    test('Rejects local PDF file links', () {
      expect(
        ExternalLinkService.isPdfLink(Uri.parse('file:///bulletin.pdf')),
        isFalse,
      );
    });
  });

  group('External website validation', () {
    test('Accepts external HTTPS websites', () {
      expect(
        ExternalLinkService.isExternalWebsite(
          Uri.parse('https://example.com/'),
        ),
        isTrue,
      );
    });

    test('Accepts HTTP websites for external handling', () {
      expect(
        ExternalLinkService.isExternalWebsite(Uri.parse('http://example.com/')),
        isTrue,
      );
    });

    test('Does not classify parish website as external', () {
      expect(
        ExternalLinkService.isExternalWebsite(
          Uri.parse('https://www.ollsouthwick.org/'),
        ),
        isFalse,
      );
    });

    test('Rejects external URLs containing credentials', () {
      expect(
        ExternalLinkService.isSupportedExternalLink(
          Uri.parse('https://user:password@example.com/'),
        ),
        isFalse,
      );
    });

    test('Rejects web URLs without a hostname', () {
      expect(
        ExternalLinkService.isWebLink(Uri.parse('https:///page')),
        isFalse,
      );
    });
  });

  group('Telephone and email validation', () {
    test('Accepts telephone links', () {
      expect(
        ExternalLinkService.isTelephoneLink(Uri.parse('tel:+15550100100')),
        isTrue,
      );
    });

    test('Rejects empty telephone links', () {
      expect(ExternalLinkService.isTelephoneLink(Uri.parse('tel:')), isFalse);
    });

    test('Accepts email links', () {
      expect(
        ExternalLinkService.isEmailLink(Uri.parse('mailto:office@example.com')),
        isTrue,
      );
    });

    test('Rejects empty email links', () {
      expect(ExternalLinkService.isEmailLink(Uri.parse('mailto:')), isFalse);
    });
  });

  group('Map link validation', () {
    test('Accepts Google Maps links', () {
      expect(
        ExternalLinkService.isMapLink(
          Uri.parse('https://www.google.com/maps/search/parish'),
        ),
        isTrue,
      );
    });

    test('Accepts Apple Maps links', () {
      expect(
        ExternalLinkService.isMapLink(
          Uri.parse('https://maps.apple.com/?q=parish'),
        ),
        isTrue,
      );
    });

    test('Accepts Google Maps short links', () {
      expect(
        ExternalLinkService.isMapLink(
          Uri.parse('https://maps.app.goo.gl/example'),
        ),
        isTrue,
      );
    });

    test('Accepts geographic URI schemes', () {
      expect(
        ExternalLinkService.isMapLink(Uri.parse('geo:42.0,-72.0')),
        isTrue,
      );
    });

    test('Rejects deceptive map hostnames', () {
      expect(
        ExternalLinkService.isMapLink(
          Uri.parse('https://maps.google.com.example.com/'),
        ),
        isFalse,
      );
    });
  });

  group('Unsupported URL scheme rejection', () {
    final unsupportedUrls = [
      'javascript:void(0)',
      'data:text/plain,test',
      'file:///example.txt',
      'ftp://example.com/file',
      'intent://example.com/',
      'content://example/file',
      'customscheme://example.com/',
      'about:blank',
      '/relative/path',
    ];

    for (final url in unsupportedUrls) {
      test('Rejects unsupported external URL: $url', () {
        expect(
          ExternalLinkService.isSupportedExternalLink(Uri.parse(url)),
          isFalse,
        );
      });
    }
  });
}
