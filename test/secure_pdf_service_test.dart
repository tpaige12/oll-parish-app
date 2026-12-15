import 'dart:typed_data';

import 'package:flutter_test/flutter_test.dart';

import 'package:oll_parish_app/services/secure_pdf_service.dart';

void main() {
  group('Secure PDF URL validation', () {
    test('Accepts a valid HTTPS PDF URL', () {
      final uri = Uri.parse('https://www.ollsouthwick.org/bulletin.pdf');

      expect(SecurePdfService.isSecureUrl(uri), isTrue);
      expect(() => SecurePdfService.validateUrl(uri), returnsNormally);
    });

    test('Rejects insecure HTTP URLs', () {
      final uri = Uri.parse('http://www.ollsouthwick.org/bulletin.pdf');

      expect(SecurePdfService.isSecureUrl(uri), isFalse);
      expect(() => SecurePdfService.validateUrl(uri), throwsArgumentError);
    });

    test('Rejects URLs containing embedded credentials', () {
      final uri = Uri.parse(
        'https://username:password@example.com/bulletin.pdf',
      );

      expect(SecurePdfService.isSecureUrl(uri), isFalse);
      expect(() => SecurePdfService.validateUrl(uri), throwsArgumentError);
    });

    test('Rejects URLs without a hostname', () {
      final uri = Uri.parse('https:///bulletin.pdf');

      expect(SecurePdfService.isSecureUrl(uri), isFalse);
    });

    test('Rejects local file URLs', () {
      final uri = Uri.parse('file:///bulletin.pdf');

      expect(SecurePdfService.isSecureUrl(uri), isFalse);
    });

    test('Rejects relative URLs', () {
      final uri = Uri.parse('/bulletin.pdf');

      expect(SecurePdfService.isSecureUrl(uri), isFalse);
    });

    test('Rejects unsupported URL schemes', () {
      final uri = Uri.parse('ftp://example.com/bulletin.pdf');

      expect(SecurePdfService.isSecureUrl(uri), isFalse);
    });

    test('PDF retrieval rejects HTTP before downloading', () async {
      final uri = Uri.parse('http://example.com/bulletin.pdf');

      await expectLater(SecurePdfService.fetchPdf(uri), throwsArgumentError);
    });

    test('PDF retrieval rejects embedded credentials', () async {
      final uri = Uri.parse('https://user:password@example.com/bulletin.pdf');

      await expectLater(SecurePdfService.fetchPdf(uri), throwsArgumentError);
    });
  });

  group('PDF content validation', () {
    test('Accepts content with a PDF signature', () {
      final bytes = Uint8List.fromList('%PDF-1.7\nTest content'.codeUnits);

      expect(() => SecurePdfService.validatePdf(bytes), returnsNormally);
    });

    test('Rejects empty content', () {
      expect(
        () => SecurePdfService.validatePdf(Uint8List(0)),
        throwsFormatException,
      );
    });

    test('Rejects incomplete PDF signatures', () {
      final bytes = Uint8List.fromList('%PDF'.codeUnits);

      expect(() => SecurePdfService.validatePdf(bytes), throwsFormatException);
    });

    test('Rejects HTML disguised as a PDF', () {
      final bytes = Uint8List.fromList(
        '<html><body>Error</body></html>'.codeUnits,
      );

      expect(() => SecurePdfService.validatePdf(bytes), throwsFormatException);
    });

    test('Rejects ordinary text content', () {
      final bytes = Uint8List.fromList('This is not a PDF document.'.codeUnits);

      expect(() => SecurePdfService.validatePdf(bytes), throwsFormatException);
    });

    test('Rejects content exceeding maximum PDF size', () {
      final bytes = Uint8List(SecurePdfService.maxPdfSize + 1);

      bytes.setRange(0, 5, '%PDF-'.codeUnits);

      expect(() => SecurePdfService.validatePdf(bytes), throwsFormatException);
    });
  });

  group('PDF security configuration', () {
    test('Maximum PDF size is 50 MiB', () {
      expect(SecurePdfService.maxPdfSize, 50 * 1024 * 1024);
    });

    test('Maximum redirect count is five', () {
      expect(SecurePdfService.maxRedirects, 5);
    });

    test('Download timeout is 60 seconds', () {
      expect(SecurePdfService.downloadTimeout, const Duration(seconds: 60));
    });
  });
}
