import 'dart:async';
import 'dart:io';

import 'package:flutter_test/flutter_test.dart';
import 'package:http/http.dart' as http;
import 'package:http/testing.dart';
import 'package:swifty_companion/api/api_client.dart';
import 'package:swifty_companion/api/api_config.dart';
import 'package:swifty_companion/exception/api_42_exception.dart';

import '../helpers/fake_api.dart';

/// An ApiClient whose only server always answers with [handler].
ApiClient clientAnswering(
  Future<http.Response> Function(http.Request) handler,
) => ApiClient(httpClient: MockClient(handler));

Future<Map<String, dynamic>> getSomething(ApiClient client) =>
    client.request(HttpMethod.get, '/v2/something');

void main() {
  group('ApiClient: success', () {
    test('decodes a JSON body', () async {
      final client = clientAnswering((_) async => jsonResponse({'ok': true}));
      expect(await getSomething(client), {'ok': true});
    });

    test('calls the 42 API over HTTPS', () async {
      late Uri calledUrl;
      final client = clientAnswering((request) async {
        calledUrl = request.url;
        return jsonResponse({});
      });
      await getSomething(client);
      expect(calledUrl.scheme, 'https');
      expect(calledUrl.host, 'api.intra.42.fr');
    });

    test('download returns the raw bytes', () async {
      final client = clientAnswering(
        (_) async => http.Response.bytes([1, 2, 3], 200),
      );
      final bytes = await client.download(Uri.parse('https://cdn.x/a.jpg'));
      expect(bytes, [1, 2, 3]);
    });
  });

  // Each HTTP error code must become a precise exception, so the UI can
  // show the right message.
  group('ApiClient: HTTP error codes', () {
    final cases = <int, Matcher>{
      401: isA<AuthenticationException>(),
      404: isA<NotFoundException>(),
      429: isA<RateLimitException>(),
      500: isA<ServerException>().having((e) => e.statusCode, 'code', 500),
      503: isA<ServerException>().having((e) => e.statusCode, 'code', 503),
      // A redirection is not a success either.
      302: isA<ServerException>().having((e) => e.statusCode, 'code', 302),
    };

    cases.forEach((status, matcher) {
      test('HTTP $status', () async {
        final client = clientAnswering((_) async => http.Response('', status));
        await expectLater(getSomething(client), throwsA(matcher));
      });
    });

    test('download also checks the status code', () async {
      final client = clientAnswering((_) async => http.Response('', 404));
      await expectLater(
        client.download(Uri.parse('https://cdn.x/a.jpg')),
        throwsA(isA<NotFoundException>()),
      );
    });
  });

  group('ApiClient: network failures', () {
    test('no connection (SocketException) → NetworkException', () async {
      final client = clientAnswering(
        (_) => throw const SocketException('Network is unreachable'),
      );
      await expectLater(getSomething(client), throwsA(isA<NetworkException>()));
    });

    test('HTTP client failure (ClientException) → NetworkException', () async {
      final client = clientAnswering(
        (_) => throw http.ClientException('Connection closed'),
      );
      await expectLater(getSomething(client), throwsA(isA<NetworkException>()));
    });

    test('server too slow (TimeoutException) → ApiTimeoutException', () async {
      // Simulates the end of ApiConfig.timeout without waiting 10 seconds.
      final client = clientAnswering((_) => throw TimeoutException('slow'));
      await expectLater(
        getSomething(client),
        throwsA(isA<ApiTimeoutException>()),
      );
    });
  });

  group('ApiClient: unusable body', () {
    test('HTML instead of JSON → InvalidResponseException', () async {
      final client = clientAnswering(
        (_) async => http.Response('<html>Maintenance</html>', 200),
      );
      await expectLater(
        getSomething(client),
        throwsA(isA<InvalidResponseException>()),
      );
    });

    test('empty body → InvalidResponseException', () async {
      final client = clientAnswering((_) async => http.Response('', 200));
      await expectLater(
        getSomething(client),
        throwsA(isA<InvalidResponseException>()),
      );
    });
  });
}
