import 'dart:async';
import 'dart:io';
import 'dart:typed_data';

class SecurePdfService {
  static const int maxPdfSize = 50 * 1024 * 1024;

  static const int maxRedirects = 5;

  static const Duration downloadTimeout = Duration(seconds: 60);

  static const Set<int> redirectStatusCodes = {301, 302, 303, 307, 308};

  // Validate the URL before establishing a connection.

  static bool isSecureUrl(Uri uri) {
    return uri.scheme == 'https' &&
        uri.hasAuthority &&
        uri.host.isNotEmpty &&
        uri.userInfo.isEmpty;
  }

  static void validateUrl(Uri uri) {
    if (!isSecureUrl(uri)) {
      throw ArgumentError('PDF retrieval requires a valid HTTPS URL.');
    }
  }

  // Retrieve a PDF using a dedicated HTTP client.

  static Future<Uint8List> fetchPdf(Uri uri) async {
    validateUrl(uri);

    final client = HttpClient()..connectionTimeout = downloadTimeout;

    try {
      return await _retrievePdf(client, uri).timeout(downloadTimeout);
    } finally {
      client.close(force: true);
    }
  }

  // Handle redirects and validate the downloaded content.

  static Future<Uint8List> _retrievePdf(
    HttpClient client,
    Uri initialUri,
  ) async {
    Uri currentUri = initialUri;

    int redirectCount = 0;

    while (true) {
      validateUrl(currentUri);

      final request = await client.getUrl(currentUri);

      request.followRedirects = false;

      request.headers.set(
        HttpHeaders.acceptHeader,
        'application/pdf, application/octet-stream',
      );

      final response = await request.close();

      // Process redirects manually.

      if (redirectStatusCodes.contains(response.statusCode)) {
        if (redirectCount >= maxRedirects) {
          throw const HttpException('Maximum PDF redirects exceeded.');
        }

        final location = response.headers.value(HttpHeaders.locationHeader);

        if (location == null || location.isEmpty) {
          throw const HttpException('Invalid PDF redirect.');
        }

        final nextUri = currentUri.resolve(location);

        validateUrl(nextUri);

        await response.drain<void>();

        currentUri = nextUri;

        redirectCount++;

        continue;
      }

      // Require a successful HTTP response.

      if (response.statusCode != HttpStatus.ok) {
        throw HttpException(
          'PDF retrieval failed: HTTP ${response.statusCode}',
        );
      }

      // Check the advertised content length.

      if (response.contentLength > maxPdfSize) {
        throw const HttpException(
          'PDF exceeds the maximum permitted file size.',
        );
      }

      final buffer = BytesBuilder(copy: false);

      int totalBytes = 0;

      // Enforce the size limit during retrieval.

      await for (final chunk in response) {
        totalBytes += chunk.length;

        if (totalBytes > maxPdfSize) {
          throw const HttpException(
            'PDF exceeds the maximum permitted file size.',
          );
        }

        buffer.add(chunk);
      }

      final bytes = buffer.takeBytes();

      validatePdf(bytes);

      return bytes;
    }
  }

  // Validate the PDF file signature.

  static void validatePdf(Uint8List bytes) {
    if (bytes.length < 5 || String.fromCharCodes(bytes.take(5)) != '%PDF-') {
      throw const FormatException('Retrieved content is not a valid PDF.');
    }

    if (bytes.length > maxPdfSize) {
      throw const FormatException(
        'PDF exceeds the maximum permitted file size.',
      );
    }
  }
}
