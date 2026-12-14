import 'package:flutter_test/flutter_test.dart';
import 'package:json_annotation/json_annotation.dart';
import 'package:swifty_companion/models/user_dto.dart';

import '../helpers/fake_api.dart';

void main() {
  group('UserDto.fromJson (parsing the API response)', () {
    test('reads every field of a complete profile', () {
      final user = UserDto.fromJson(userJson());

      expect(user.login, 'jdoe');
      expect(user.displayname, 'Jane Doe');
      expect(user.wallet, 719);
      expect(user.correctionPoint, 4);
      expect(user.image?.versions?.medium, contains('medium_jdoe'));
      expect(user.cursusUsers.single.level, 11.60);
      expect(user.cursusUsers.single.skills, hasLength(3));
      expect(user.projectsUsers, hasLength(3));
    });

    test('reads the "validated?" key (with a question mark)', () {
      final projects = UserDto.fromJson(userJson()).projectsUsers;
      expect(projects[0].validated, isTrue);
      expect(projects[1].validated, isFalse);
      expect(projects[2].validated, isNull); // in progress: not graded yet
    });

    test('optional fields can be null', () {
      final user = UserDto.fromJson(
        userJson(displayname: null, email: null, phone: null, imageUrl: null),
      );
      expect(user.displayname, isNull);
      expect(user.email, isNull);
      expect(user.phone, isNull);
      expect(user.image?.versions?.medium, isNull);
    });

    test('missing lists become empty lists, not a crash', () {
      final json = userJson()
        ..remove('cursus_users')
        ..remove('projects_users');
      final user = UserDto.fromJson(json);
      expect(user.cursusUsers, isEmpty);
      expect(user.projectsUsers, isEmpty);
    });

    test('an integer level (e.g. 7) is read as a double', () {
      final json = userJson(cursusUsers: [mainCursusJson()..['level'] = 7]);
      expect(UserDto.fromJson(json).cursusUsers.single.level, 7.0);
    });

    test('a missing required field fails with the name of the field', () {
      final json = userJson()..remove('login');
      expect(
        () => UserDto.fromJson(json),
        throwsA(
          isA<CheckedFromJsonException>().having((e) => e.key, 'key', 'login'),
        ),
      );
    });

    test('a field with the wrong type fails with the name of the field', () {
      final json = userJson()..['wallet'] = 'a lot';
      expect(
        () => UserDto.fromJson(json),
        throwsA(
          isA<CheckedFromJsonException>().having((e) => e.key, 'key', 'wallet'),
        ),
      );
    });
  });
}
