import 'package:flutter_test/flutter_test.dart';
import 'package:http/http.dart' as http;
import 'package:swifty_companion/exception/api_42_exception.dart';
import 'package:swifty_companion/pages/api_42_exception_message.dart';

import '../helpers/fake_api.dart';

void main() {
  setUpAll(loadFakeEnv);

  group('fetchUser: success', () {
    test('returns the parsed student', () async {
      final api = FakeApi();
      final user = await api.service.fetchUser('jdoe');
      expect(user.login, 'jdoe');
      expect(user.displayname, 'Jane Doe');
    });

    test('normalizes the login (spaces, upper case)', () async {
      final api = FakeApi();
      await api.service.fetchUser('  JDoe ');
      expect(api.requestsTo('/v2/users/jdoe'), hasLength(1));
    });

    test('sends the token as a Bearer header', () async {
      final api = FakeApi();
      await api.service.fetchUser('jdoe');
      final request = api.requestsTo('/v2/users/jdoe').single;
      expect(request.headers['Authorization'], 'Bearer token-1');
    });

    test('two searches reuse the same token', () async {
      final api = FakeApi();
      await api.service.fetchUser('jdoe');
      await api.service.fetchUser('jdoe');
      expect(api.tokenCalls, 1);
      expect(api.userCalls, 2);
    });
  });

  // Security: what the user types is checked before reaching the API, so
  // nothing can change the requested URL (other endpoint, query, ...).
  group('fetchUser: input validation (no request sent)', () {
    const invalidLogins = [
      '',
      '   ',
      'john doe',
      '../me',
      'jdoe/../../v2/me',
      'jdoe?page=2',
      'jdoe#x',
      '<script>',
      "jdoe' OR 1=1",
      'jdoe%2F..',
      'jdoé',
    ];

    for (final login in invalidLogins) {
      test('rejects "$login"', () async {
        final api = FakeApi();
        await expectLater(
          api.service.fetchUser(login),
          throwsA(isA<InvalidLoginException>()),
        );
        expect(api.requests, isEmpty, reason: 'the API must not be called');
      });
    }

    test('accepts letters, digits, "-" and "_"', () async {
      final api = FakeApi();
      await api.service.fetchUser('j-doe_42');
      expect(api.requestsTo('/v2/users/j-doe_42'), hasLength(1));
    });
  });

  group('fetchUser: error simulations', () {
    test('unknown login (404) → UserNotFoundException', () async {
      final api = FakeApi();
      api.onUser = (_) async => jsonResponse({}, 404);
      await expectLater(
        api.service.fetchUser('nobody'),
        throwsA(
          isA<UserNotFoundException>().having(
            (e) => e.login,
            'login',
            'nobody',
          ),
        ),
      );
    });

    test('token refused (401) → AuthenticationException', () async {
      final api = FakeApi();
      api.onUser = (_) async => jsonResponse({}, 401);
      await expectLater(
        api.service.fetchUser('jdoe'),
        throwsA(isA<AuthenticationException>()),
      );
    });

    test('too many requests (429) → RateLimitException', () async {
      final api = FakeApi();
      api.onUser = (_) async => jsonResponse({}, 429);
      await expectLater(
        api.service.fetchUser('jdoe'),
        throwsA(isA<RateLimitException>()),
      );
    });

    test('server down (500) → ServerException', () async {
      final api = FakeApi();
      api.onUser = (_) async => http.Response('', 500);
      await expectLater(
        api.service.fetchUser('jdoe'),
        throwsA(isA<ServerException>()),
      );
    });

    test('no network while getting the token → NetworkException', () async {
      final api = FakeApi();
      api.onToken = (_) => throw http.ClientException('offline');
      await expectLater(
        api.service.fetchUser('jdoe'),
        throwsA(isA<NetworkException>()),
      );
      expect(api.userCalls, 0);
    });

    test('profile with a missing field → InvalidResponseException', () async {
      final api = FakeApi();
      api.onUser = (_) async => jsonResponse(userJson()..remove('wallet'));
      await expectLater(
        api.service.fetchUser('jdoe'),
        throwsA(
          isA<InvalidResponseException>().having(
            (e) => e.invalidFields,
            'fields',
            ['wallet'],
          ),
        ),
      );
    });

    test('body that is not JSON → InvalidResponseException', () async {
      final api = FakeApi();
      api.onUser = (_) async => http.Response('<html></html>', 200);
      await expectLater(
        api.service.fetchUser('jdoe'),
        throwsA(isA<InvalidResponseException>()),
      );
    });
  });

  group('fetchImage: cache and failures', () {
    const url = 'https://cdn.intra.42.fr/users/medium_jdoe.jpg';

    test('downloads an image once, then serves it from the cache', () async {
      final api = FakeApi();
      api.onImage = (_) async => http.Response.bytes([1, 2, 3], 200);

      final first = await api.service.fetchImage(url);
      final second = await api.service.fetchImage(url);

      expect(first, [1, 2, 3]);
      expect(second, [1, 2, 3]);
      expect(api.imageCalls, 1);
    });

    test('simultaneous calls share one download', () async {
      final api = FakeApi();
      api.onImage = (_) async => http.Response.bytes([1], 200);
      await Future.wait([
        api.service.fetchImage(url),
        api.service.fetchImage(url),
      ]);
      expect(api.imageCalls, 1);
    });

    test('a failure returns null instead of throwing', () async {
      final api = FakeApi();
      api.onImage = (_) async => http.Response('', 404);
      expect(await api.service.fetchImage(url), isNull);
    });

    test('a failure is not cached: the next call retries', () async {
      final api = FakeApi();
      api.onImage = (_) => throw http.ClientException('offline');
      expect(await api.service.fetchImage(url), isNull);

      api.onImage = (_) async => http.Response.bytes([7], 200);
      expect(await api.service.fetchImage(url), [7]);
      expect(api.imageCalls, 2);
    });

    test('an invalid URL returns null without any request', () async {
      final api = FakeApi();
      expect(await api.service.fetchImage('http://[bad'), isNull);
      expect(api.imageCalls, 0);
    });

    test('the image request carries the token', () async {
      final api = FakeApi();
      api.onImage = (_) async => http.Response.bytes([1], 200);
      await api.service.fetchImage(url);
      final request = api.requests.firstWhere(
        (r) => r.url.host != 'api.intra.42.fr',
      );
      expect(request.headers['Authorization'], startsWith('Bearer '));
    });
  });

  group('error messages shown to the user', () {
    final all = <Api42Exception>[
      const InvalidLoginException('a b'),
      const UserNotFoundException('nobody'),
      const NotFoundException('/v2/x'),
      const NetworkException(),
      const ApiTimeoutException(),
      const AuthenticationException(),
      const RateLimitException(),
      const ServerException(500),
      const InvalidResponseException.notJson(),
      const InvalidResponseException.invalidFields(['wallet']),
    ];

    test('every error has a non-empty message', () {
      for (final e in all) {
        expect(e.userMessage, isNotEmpty, reason: '$e');
      }
    });

    test('no message leaks a credential or a technical detail', () {
      for (final e in all) {
        expect(e.userMessage, isNot(contains(fakeSecret)));
        expect(e.userMessage, isNot(contains('Exception')));
        expect(e.userMessage, isNot(contains('Bearer')));
      }
    });

    test('the "not found" message names the login', () {
      expect(
        const UserNotFoundException('nobody').userMessage,
        contains('nobody'),
      );
    });
  });
}
