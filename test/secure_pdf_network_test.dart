import 'dart:async';
import 'dart:io';

import 'package:flutter_test/flutter_test.dart';

import 'package:oll_parish_app/services/secure_pdf_service.dart';

class TestHttpOverrides extends HttpOverrides {
  final SecurityContext testContext;

  TestHttpOverrides(this.testContext);

  @override
  HttpClient createHttpClient(SecurityContext? context) {
    return super.createHttpClient(testContext)..findProxy = (_) => 'DIRECT';
  }
}

void main() {
  HttpServer? server;
  late SecurityContext clientContext;

  final tempPath = Directory.systemTemp.path;
  final directory = '$tempPath\\oll_parish_security_tests';
  final password = Platform.environment['OLL_TEST_PFX_PASSWORD'];

  final pdfBytes = '%PDF-1.7\nTest PDF content\n%%EOF'.codeUnits;

  Uri testUrl(String path) {
    return Uri.parse('https://localhost:${server!.port}$path');
  }

  Future<void> handleRequest(HttpRequest request) async {
    final response = request.response;

    try {
      switch (request.uri.path) {
        case '/valid':
          response.headers.contentType = ContentType('application', 'pdf');
          response.add(pdfBytes);
          break;

        case '/secure-redirect':
          response.statusCode = HttpStatus.found;
          response.headers.set(HttpHeaders.locationHeader, '/valid');
          break;

        case '/insecure-redirect':
          response.statusCode = HttpStatus.found;
          response.headers.set(
            HttpHeaders.locationHeader,
            'http://localhost:${server!.port}/valid',
          );
          break;

        case '/credential-redirect':
          response.statusCode = HttpStatus.found;
          response.headers.set(
            HttpHeaders.locationHeader,
            'https://user:password@localhost:${server!.port}/valid',
          );
          break;

        case '/redirect-chain':
          final remaining = int.parse(
            request.uri.queryParameters['remaining'] ?? '0',
          );

          if (remaining > 0) {
            response.statusCode = HttpStatus.found;
            response.headers.set(
              HttpHeaders.locationHeader,
              '/redirect-chain?remaining=${remaining - 1}',
            );
          } else {
            response.add(pdfBytes);
          }
          break;

        case '/missing-location':
          response.statusCode = HttpStatus.found;
          break;

        case '/not-found':
          response.statusCode = HttpStatus.notFound;
          break;

        case '/server-error':
          response.statusCode = HttpStatus.internalServerError;
          break;

        case '/oversized-header':
          response.contentLength = SecurePdfService.maxPdfSize + 1;
          response.bufferOutput = false;
          response.write('%PDF-');

          await response.flush();

          // Allow the client to reject the advertised size.
          await Future<void>.delayed(const Duration(milliseconds: 500));
          break;

        case '/oversized-stream':
          response.bufferOutput = false;

          final chunk = List<int>.filled(1024 * 1024, 0);

          chunk.setRange(0, 5, '%PDF-'.codeUnits);

          for (var i = 0; i < 51; i++) {
            response.add(chunk);
            await response.flush();
          }
          break;

        case '/invalid-pdf':
          response.headers.contentType = ContentType.html;
          response.write('<html>Not a PDF</html>');
          break;

        case '/slow-response':
          await Future<void>.delayed(
            SecurePdfService.downloadTimeout + const Duration(seconds: 5),
          );
          response.add(pdfBytes);
          break;

        default:
          response.statusCode = HttpStatus.notFound;
      }

      await response.close();
    } catch (_) {
      // Some tests intentionally cause the client to
      // disconnect before the server finishes responding.
      try {
        await response.close();
      } catch (_) {
        // Connection already closed.
      }
    }
  }

  Future<List<int>> fetch(String path) {
    return HttpOverrides.runWithHttpOverrides(
      () => SecurePdfService.fetchPdf(testUrl(path)),
      TestHttpOverrides(clientContext),
    );
  }

  final networkTestsAvailable =
      password != null &&
      password.isNotEmpty &&
      File('$directory\\localhost.pfx').existsSync() &&
      File('$directory\\localhost.pem').existsSync();

  group(
    'Controlled HTTPS PDF network tests',
    skip: networkTestsAvailable
        ? false
        : 'Temporary HTTPS test credentials are unavailable.',
    () {
      setUpAll(() async {
        if (password == null || password.isEmpty) {
          throw StateError('OLL_TEST_PFX_PASSWORD is not configured.');
        }

        final serverContext = SecurityContext();

        serverContext.useCertificateChain(
          '$directory\\localhost.pfx',
          password: password,
        );

        serverContext.usePrivateKey(
          '$directory\\localhost.pfx',
          password: password,
        );

        clientContext = SecurityContext(withTrustedRoots: false);

        clientContext.setTrustedCertificates('$directory\\localhost.pem');

        server = await HttpServer.bindSecure(
          InternetAddress.loopbackIPv4,
          0,
          serverContext,
        );

        server!.listen(handleRequest);
      });

      tearDownAll(() async {
        await server?.close(force: true);
      });

      test('Accepts valid HTTPS PDF retrieval', () async {
        final bytes = await fetch('/valid');

        expect(bytes, orderedEquals(pdfBytes));
      });

      test('Accepts secure HTTPS redirects', () async {
        final bytes = await fetch('/secure-redirect');

        expect(bytes, orderedEquals(pdfBytes));
      });

      test('Rejects HTTPS-to-HTTP redirects', () async {
        await expectLater(fetch('/insecure-redirect'), throwsArgumentError);
      });

      test('Rejects redirects containing credentials', () async {
        await expectLater(fetch('/credential-redirect'), throwsArgumentError);
      });

      test('Accepts exactly five redirects', () async {
        final bytes = await fetch('/redirect-chain?remaining=5');

        expect(bytes, orderedEquals(pdfBytes));
      });

      test('Rejects more than five redirects', () async {
        await expectLater(
          fetch('/redirect-chain?remaining=6'),
          throwsA(
            isA<HttpException>().having(
              (error) => error.message,
              'message',
              contains('Maximum PDF redirects exceeded'),
            ),
          ),
        );
      });

      test('Rejects redirects without a destination', () async {
        await expectLater(
          fetch('/missing-location'),
          throwsA(
            isA<HttpException>().having(
              (error) => error.message,
              'message',
              contains('Invalid PDF redirect'),
            ),
          ),
        );
      });

      test('Rejects HTTP 404 responses', () async {
        await expectLater(
          fetch('/not-found'),
          throwsA(
            isA<HttpException>().having(
              (error) => error.message,
              'message',
              contains('HTTP 404'),
            ),
          ),
        );
      });

      test('Rejects HTTP 500 responses', () async {
        await expectLater(
          fetch('/server-error'),
          throwsA(
            isA<HttpException>().having(
              (error) => error.message,
              'message',
              contains('HTTP 500'),
            ),
          ),
        );
      });

      test('Rejects oversized advertised content', () async {
        await expectLater(
          fetch('/oversized-header'),
          throwsA(
            isA<HttpException>().having(
              (error) => error.message,
              'message',
              contains('maximum permitted file size'),
            ),
          ),
        );
      });

      test('Rejects oversized streamed content', () async {
        await expectLater(
          fetch('/oversized-stream'),
          throwsA(
            isA<HttpException>().having(
              (error) => error.message,
              'message',
              contains('maximum permitted file size'),
            ),
          ),
        );
      });

      test('Rejects HTML instead of PDF content', () async {
        await expectLater(fetch('/invalid-pdf'), throwsFormatException);
      });

      test('Enforces the production download timeout', () async {
        await expectLater(
          fetch('/slow-response'),
          throwsA(isA<TimeoutException>()),
        );
      }, timeout: const Timeout(Duration(seconds: 90)));
    },
  );
}
