import 'package:flutter_test/flutter_test.dart';
import 'package:swifty_companion/models/dto_rules.dart';
import 'package:swifty_companion/models/user_dto.dart';
import 'package:swifty_companion/utils/level_rules.dart';
import 'package:swifty_companion/utils/text_rules.dart';

import '../helpers/fake_api.dart';

void main() {
  group('LevelRules (level → whole level + percentage)', () {
    test('splits a level into its whole part and percentage', () {
      expect(11.60.wholeLevel, 11);
      expect(11.60.percentage, 60);
      expect(8.34.wholeLevel, 8);
      expect(8.34.percentage, 34);
    });

    test('a round level has 0 %', () {
      expect(3.0.wholeLevel, 3);
      expect(3.0.percentage, 0);
    });

    test('a level below 1 has whole level 0', () {
      expect(0.42.wholeLevel, 0);
      expect(0.42.percentage, 42);
    });
  });

  group('wrapWords (radar axis labels)', () {
    test('cuts between words, never inside a word', () {
      expect(
        wrapWords('Network & system administration', 12),
        'Network &\nsystem\nadministration',
      );
    });

    test('no line is longer than the limit, except a single long word', () {
      final lines = wrapWords('Object-oriented programming', 12).split('\n');
      expect(lines, ['Object-oriented', 'programming']);
      // "Object-oriented" (15 chars) stays whole rather than being cut.
    });

    test('a short text is left unchanged', () {
      expect(wrapWords('Rigor', 12), 'Rigor');
      expect(wrapWords('DB & Data', 12), 'DB & Data');
    });

    test('an empty text gives an empty text', () {
      expect(wrapWords('', 12), '');
    });
  });

  group('defaultCursus (cursus shown when the profile opens)', () {
    UserDto user(List<Map<String, dynamic>> cursus) =>
        UserDto.fromJson(userJson(cursusUsers: cursus));

    test('prefers the main cursus over a more recent other cursus', () {
      final piscineAfter = piscineJson()..['begin_at'] = '2025-01-01T00:00:00Z';
      final chosen = user([mainCursusJson(), piscineAfter]).defaultCursus;
      expect(chosen?.cursus.name, '42cursus');
    });

    test('without a main cursus, takes the most recent one', () {
      final older = piscineJson();
      final newer = piscineJson()
        ..['begin_at'] = '2024-02-01T00:00:00Z'
        ..['cursus'] = {
          'id': 3,
          'name': 'Discovery',
          'slug': 'discovery',
          'kind': 'external',
        };
      expect(user([older, newer]).defaultCursus?.cursus.name, 'Discovery');
    });

    test('a user without any cursus has no default cursus', () {
      expect(user([]).defaultCursus, isNull);
    });
  });
}
