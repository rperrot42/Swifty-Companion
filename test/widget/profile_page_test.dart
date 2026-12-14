import 'package:fl_chart/fl_chart.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:swifty_companion/models/user_dto.dart';
import 'package:swifty_companion/pages/profile_page.dart';

import '../helpers/fake_api.dart';

/// Shows the profile page of the student described by [json].
Future<void> pumpProfile(
  WidgetTester tester,
  Map<String, dynamic> json, {
  FakeApi? api,
}) async {
  final fake = api ?? FakeApi();
  await tester.pumpWidget(
    MaterialApp(
      home: ProfilePage(
        api42service: fake.service,
        user: UserDto.fromJson(json),
      ),
    ),
  );
  await tester.pumpAndSettle(); // let the photo finish loading
}

void main() {
  setUpAll(loadFakeEnv);

  group('ProfilePage: header (at least 4 details + photo)', () {
    testWidgets('shows name, login, email, wallet and correction points', (
      tester,
    ) async {
      await pumpProfile(tester, userJson());

      expect(find.text('Jane Doe'), findsOneWidget);
      expect(find.text('jdoe'), findsWidgets); // header + app bar
      expect(find.text('jdoe@student.42.fr'), findsOneWidget);
      expect(find.text('719'), findsOneWidget);
      expect(find.text('4'), findsOneWidget);
    });

    testWidgets('a hidden phone number is not displayed', (tester) async {
      await pumpProfile(tester, userJson(phone: 'hidden'));
      expect(find.text('Phone'), findsNothing);
      expect(find.text('hidden'), findsNothing);
    });

    testWidgets('a visible phone number is displayed', (tester) async {
      await pumpProfile(tester, userJson(phone: '+33 6 00 00 00 00'));
      expect(find.text('+33 6 00 00 00 00'), findsOneWidget);
    });

    testWidgets('without full name, the login is used as the title', (
      tester,
    ) async {
      await pumpProfile(tester, userJson(displayname: null));
      expect(find.text('Jane Doe'), findsNothing);
      expect(find.text('jdoe'), findsWidgets);
    });

    testWidgets('without email, the email row is hidden', (tester) async {
      await pumpProfile(tester, userJson(email: null));
      expect(find.text('Email'), findsNothing);
    });

    testWidgets('shows the level and its percentage', (tester) async {
      await pumpProfile(tester, userJson());
      expect(find.text('Level 11 - 60 %'), findsOneWidget);
      final bar = tester.widget<LinearProgressIndicator>(
        find.byType(LinearProgressIndicator),
      );
      expect(bar.value, closeTo(0.60, 0.001));
    });

    testWidgets('the photo is downloaded once with the token', (tester) async {
      final api = FakeApi();
      await pumpProfile(tester, userJson(), api: api);
      expect(api.imageCalls, 1);
    });

    testWidgets('a photo that fails to load does not break the page', (
      tester,
    ) async {
      final api = FakeApi(); // default image answer: 404
      await pumpProfile(tester, userJson(), api: api);
      expect(tester.takeException(), isNull);
      expect(find.text('Jane Doe'), findsOneWidget);
    });

    testWidgets('a student without photo gets the placeholder', (tester) async {
      final api = FakeApi();
      await pumpProfile(tester, userJson(imageUrl: null), api: api);
      expect(api.imageCalls, 0);
      expect(find.text('Jane Doe'), findsOneWidget);
    });
  });

  group('ProfilePage: skills', () {
    testWidgets('draws the radar with level of each skill', (tester) async {
      await pumpProfile(tester, userJson());
      expect(find.byType(RadarChart), findsOneWidget);
    });

    testWidgets('fewer than 3 skills: no radar, a message instead', (
      tester,
    ) async {
      final cursus = mainCursusJson(
        skills: [
          {'name': 'Unix', 'level': 1.5},
        ],
      );
      await pumpProfile(tester, userJson(cursusUsers: [cursus]));
      expect(find.byType(RadarChart), findsNothing);
      expect(find.text('impossible to print skill'), findsOneWidget);
    });
  });

  group('ProfilePage: projects (failed ones included)', () {
    testWidgets('finished projects: passed and failed, with marks', (
      tester,
    ) async {
      await pumpProfile(tester, userJson());

      expect(find.text('libft'), findsOneWidget);
      expect(find.text('125'), findsOneWidget);
      expect(find.byIcon(Icons.check_circle), findsOneWidget);

      expect(find.text('ft_printf'), findsOneWidget);
      expect(find.byIcon(Icons.cancel), findsOneWidget); // the failed one

      // In progress projects are on the other side of the switch.
      expect(find.text('webserv'), findsNothing);
    });

    testWidgets('the switch shows the projects in progress', (tester) async {
      await pumpProfile(tester, userJson());

      await tester.ensureVisible(find.byType(Switch));
      await tester.tap(find.byType(Switch));
      await tester.pumpAndSettle();

      expect(find.text('Projects in progress'), findsOneWidget);
      expect(find.text('webserv'), findsOneWidget);
      expect(find.text('libft'), findsNothing);
    });

    testWidgets('most recent finished project comes first', (tester) async {
      await pumpProfile(tester, userJson());
      final printfY = tester.getTopLeft(find.text('ft_printf')).dy;
      final libftY = tester.getTopLeft(find.text('libft')).dy;
      expect(printfY, lessThan(libftY)); // ft_printf graded after libft
    });

    testWidgets('projects of another cursus are not mixed in', (tester) async {
      final json = userJson(
        projectsUsers: [
          ...defaultProjectsJson(),
          projectJson(
            name: 'C Piscine Shell 00',
            status: 'finished',
            validated: true,
            finalMark: 100,
            markedAt: '2023-07-05T10:00:00.000Z',
            cursusIds: [9],
          ),
        ],
      );
      await pumpProfile(tester, json);
      expect(find.text('C Piscine Shell 00'), findsNothing);
    });

    testWidgets('no project: an empty-state message', (tester) async {
      await pumpProfile(tester, userJson(projectsUsers: []));
      expect(find.text('Aucun projet à afficher'), findsOneWidget);
    });
  });

  group('ProfilePage: cursus selector', () {
    testWidgets('changing the cursus updates level and projects', (
      tester,
    ) async {
      final json = userJson(
        cursusUsers: [mainCursusJson(), piscineJson(level: 9.12)],
        projectsUsers: [
          ...defaultProjectsJson(),
          projectJson(
            name: 'C Piscine Shell 00',
            status: 'finished',
            validated: true,
            finalMark: 100,
            markedAt: '2023-07-05T10:00:00.000Z',
            cursusIds: [9],
          ),
        ],
      );
      await pumpProfile(tester, json);
      expect(find.text('Level 11 - 60 %'), findsOneWidget);

      await tester.tap(find.byWidgetPredicate((w) => w is DropdownButton));
      await tester.pumpAndSettle();
      await tester.tap(find.text('cursus C Piscine').last);
      await tester.pumpAndSettle();

      expect(find.text('Level 9 - 12 %'), findsOneWidget);
      expect(find.text('C Piscine Shell 00'), findsOneWidget);
      expect(find.text('libft'), findsNothing);
    });
  });

  group('ProfilePage: navigation and layout', () {
    testWidgets('the app bar shows the login and a back arrow', (tester) async {
      await tester.pumpWidget(
        MaterialApp(
          home: Builder(
            builder: (context) => TextButton(
              onPressed: () => Navigator.push(
                context,
                MaterialPageRoute(
                  builder: (_) => ProfilePage(
                    api42service: FakeApi().service,
                    user: UserDto.fromJson(userJson()),
                  ),
                ),
              ),
              child: const Text('open'),
            ),
          ),
        ),
      );
      await tester.tap(find.text('open'));
      await tester.pumpAndSettle();

      expect(find.widgetWithText(AppBar, 'jdoe'), findsOneWidget);
      expect(find.byType(BackButton), findsOneWidget);
    });

    testWidgets('no overflow on a small phone screen', (tester) async {
      tester.view.physicalSize = const Size(320, 640);
      tester.view.devicePixelRatio = 1;
      addTearDown(tester.view.reset);

      await pumpProfile(tester, userJson());
      expect(tester.takeException(), isNull);
    });

    testWidgets('no overflow in landscape', (tester) async {
      tester.view.physicalSize = const Size(844, 390);
      tester.view.devicePixelRatio = 1;
      addTearDown(tester.view.reset);

      await pumpProfile(tester, userJson());
      expect(tester.takeException(), isNull);
    });
  });
}
