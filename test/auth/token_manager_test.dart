import 'package:flutter_test/flutter_test.dart';
import 'package:http/http.dart' as http;
import 'package:swifty_companion/exception/api_42_exception.dart';

import '../helpers/fake_api.dart';

void main() {
  setUpAll(loadFakeEnv);

  group('TokenManager: one token reused, not one per request', () {
    test('asks for a token only once while it is valid', () async {
      final api = FakeApi();

      final first = await api.tokenManager.getValidToken();
      final second = await api.tokenManager.getValidToken();
      final third = await api.tokenManager.getValidToken();

      expect(api.tokenCalls, 1);
      expect([second, third], everyElement(first));
    });

    test('simultaneous requests share a single token request', () async {
      final api = FakeApi();

      final tokens = await Future.wait([
        api.tokenManager.getValidToken(),
        api.tokenManager.getValidToken(),
        api.tokenManager.getValidToken(),
      ]);

      expect(api.tokenCalls, 1);
      expect(tokens.toSet(), hasLength(1));
    });
  });

  group('TokenManager: refresh (bonus)', () {
    test('asks for a new token when the current one expires', () async {
      final api = FakeApi();
      // 30 s left: inside the 60 s safety margin, so already "too old".
      api.onToken = (_) async => jsonResponse({
        'access_token': 'token-${api.tokenCalls}',
        'expires_in': 30,
      });

      final first = await api.tokenManager.getValidToken();
      final second = await api.tokenManager.getValidToken();

      expect(api.tokenCalls, 2);
      expect(second, isNot(first));
    });

    test('a failed refresh can be retried later', () async {
      final api = FakeApi();
      api.onToken = (_) async => http.Response('', 503);
      await expectLater(
        api.tokenManager.getValidToken(),
        throwsA(isA<ServerException>()),
      );

      api.onToken = (_) async =>
          jsonResponse({'access_token': 'ok', 'expires_in': 7200});
      expect(await api.tokenManager.getValidToken(), 'ok');
    });
  });

  group('TokenManager: security of the credentials', () {
    test('sends the credentials in the POST body, never in the URL', () async {
      final api = FakeApi();
      await api.tokenManager.getValidToken();

      final request = api.requestsTo('/oauth/token').single;
      expect(request.method, 'POST');
      expect(request.url.query, isEmpty);
      expect(request.url.toString(), isNot(contains(fakeSecret)));
      expect(request.bodyFields, {
        'grant_type': 'client_credentials',
        'client_id': fakeUid,
        'client_secret': fakeSecret,
      });
    });

    test('the secret is sent to the token endpoint only', () async {
      final api = FakeApi();
      await api.service.fetchUser('jdoe');

      final others = api.requests.where((r) => r.url.path != '/oauth/token');
      expect(others, isNotEmpty);
      for (final request in others) {
        expect(request.body, isNot(contains(fakeSecret)));
        expect(request.headers.values, isNot(contains(contains(fakeSecret))));
      }
    });

    test('refused credentials (401) → AuthenticationException', () async {
      final api = FakeApi();
      api.onToken = (_) async => jsonResponse({'error': 'invalid_client'}, 401);
      await expectLater(
        api.tokenManager.getValidToken(),
        throwsA(isA<AuthenticationException>()),
      );
    });

    test('a response without access_token is rejected', () async {
      final api = FakeApi();
      api.onToken = (_) async => jsonResponse({'expires_in': 7200});
      await expectLater(
        api.tokenManager.getValidToken(),
        throwsA(isA<InvalidResponseException>()),
      );
    });

    test('a response with a wrongly typed expires_in is rejected', () async {
      final api = FakeApi();
      api.onToken = (_) async =>
          jsonResponse({'access_token': 'x', 'expires_in': '7200'});
      await expectLater(
        api.tokenManager.getValidToken(),
        throwsA(isA<InvalidResponseException>()),
      );
    });
  });
}
