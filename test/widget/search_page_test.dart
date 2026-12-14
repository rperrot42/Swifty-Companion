import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:http/http.dart' as http;
import 'package:swifty_companion/pages/profile_page.dart';
import 'package:swifty_companion/pages/search_page.dart';

import '../helpers/fake_api.dart';

/// Shows the search page, wired to a fake API.
Future<void> pumpSearchPage(WidgetTester tester, FakeApi api) {
  return tester.pumpWidget(
    MaterialApp(home: SearchPage(api42service: api.service)),
  );
}

/// Types [login] and presses the search button.
Future<void> search(WidgetTester tester, String login) async {
  await tester.enterText(find.byType(TextField), login);
  await tester.tap(find.byType(ElevatedButton));
  await tester.pumpAndSettle();
}

void main() {
  setUpAll(loadFakeEnv);

  group('SearchPage: display', () {
    testWidgets('shows the login field and the search button', (tester) async {
      await pumpSearchPage(tester, FakeApi());

      expect(find.widgetWithText(TextField, 'Login'), findsOneWidget);
      expect(find.byType(ElevatedButton), findsOneWidget);
    });

    testWidgets('a found student appears with login and full name', (
      tester,
    ) async {
      await pumpSearchPage(tester, FakeApi());
      await search(tester, 'jdoe');

      // Look inside the result card (the field also contains "jdoe").
      final result = find.byType(ListTile);
      expect(
        find.descendant(of: result, matching: find.text('jdoe')),
        findsOneWidget,
      );
      expect(
        find.descendant(of: result, matching: find.text('Jane Doe')),
        findsOneWidget,
      );
      expect(find.byIcon(Icons.chevron_right), findsOneWidget);
    });

    testWidgets('tapping the result opens the profile, back returns', (
      tester,
    ) async {
      await pumpSearchPage(tester, FakeApi());
      await search(tester, 'jdoe');

      await tester.tap(find.text('Jane Doe'));
      await tester.pumpAndSettle();
      expect(find.byType(ProfilePage), findsOneWidget);

      await tester.tap(find.byType(BackButton));
      await tester.pumpAndSettle();
      expect(find.byType(ProfilePage), findsNothing);
      expect(find.byType(SearchPage), findsOneWidget);
    });

    testWidgets('shows a loading state and disables the button meanwhile', (
      tester,
    ) async {
      final api = FakeApi();
      final answer = Completer<http.Response>();
      api.onUser = (_) => answer.future; // the server "thinks"
      await pumpSearchPage(tester, api);

      await tester.enterText(find.byType(TextField), 'jdoe');
      await tester.tap(find.byType(ElevatedButton));
      await tester.pump();

      expect(find.text('loading ...'), findsOneWidget);
      final button = tester.widget<ElevatedButton>(find.byType(ElevatedButton));
      expect(button.onPressed, isNull, reason: 'no double search');

      answer.complete(jsonResponse(userJson()));
      await tester.pumpAndSettle();
      expect(find.text('loading ...'), findsNothing);
      expect(find.text('Jane Doe'), findsOneWidget);
    });
  });

  // Every failure must end with a readable message, never a crash or an
  // endless loading.
  group('SearchPage: error messages', () {
    testWidgets('empty login', (tester) async {
      final api = FakeApi();
      await pumpSearchPage(tester, api);
      await search(tester, '   ');

      expect(find.text("The login can't be empty."), findsOneWidget);
      expect(api.requests, isEmpty);
    });

    testWidgets('invalid characters', (tester) async {
      final api = FakeApi();
      await pumpSearchPage(tester, api);
      await search(tester, '../me');

      expect(find.textContaining('can only contain'), findsOneWidget);
      expect(api.requests, isEmpty);
    });

    testWidgets('unknown login', (tester) async {
      final api = FakeApi()..onUser = (_) async => jsonResponse({}, 404);
      await pumpSearchPage(tester, api);
      await search(tester, 'nobody');

      expect(
        find.text('No student found with the login "nobody".'),
        findsOneWidget,
      );
    });

    testWidgets('no network (airplane mode)', (tester) async {
      final api = FakeApi()
        ..onToken = (_) => throw http.ClientException('offline');
      await pumpSearchPage(tester, api);
      await search(tester, 'jdoe');

      expect(find.textContaining('No internet connection'), findsOneWidget);
    });

    testWidgets('server error', (tester) async {
      final api = FakeApi()..onUser = (_) async => http.Response('', 500);
      await pumpSearchPage(tester, api);
      await search(tester, 'jdoe');

      expect(find.textContaining('returned an error (500)'), findsOneWidget);
    });

    testWidgets('too many requests', (tester) async {
      final api = FakeApi()..onUser = (_) async => http.Response('', 429);
      await pumpSearchPage(tester, api);
      await search(tester, 'jdoe');

      expect(find.textContaining('Too many requests'), findsOneWidget);
    });

    testWidgets('unexpected response', (tester) async {
      final api = FakeApi()
        ..onUser = (_) async => jsonResponse(userJson()..remove('login'));
      await pumpSearchPage(tester, api);
      await search(tester, 'jdoe');

      expect(find.textContaining('unexpected response'), findsOneWidget);
    });

    testWidgets('a new search clears the previous error', (tester) async {
      final api = FakeApi()..onUser = (_) async => jsonResponse({}, 404);
      await pumpSearchPage(tester, api);
      await search(tester, 'nobody');
      expect(find.textContaining('No student found'), findsOneWidget);

      api.onUser = (_) async => jsonResponse(userJson());
      await search(tester, 'jdoe');
      expect(find.textContaining('No student found'), findsNothing);
      expect(find.text('Jane Doe'), findsOneWidget);
    });
  });
}
