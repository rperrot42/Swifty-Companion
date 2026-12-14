import 'dart:convert';

import 'package:flutter_dotenv/flutter_dotenv.dart';
import 'package:http/http.dart' as http;
import 'package:http/testing.dart';
import 'package:swifty_companion/api/api_42_service.dart';
import 'package:swifty_companion/api/api_client.dart';
import 'package:swifty_companion/auth/token_manager.dart';

/// Fake credentials: tests never read the real `.env` file.
const fakeUid = 'fake-uid';
const fakeSecret = 'fake-secret-value';

/// Loads fake credentials into dotenv, as `main()` does with the real file.
void loadFakeEnv() {
  dotenv.loadFromString(
    envString: 'API_42_UID=$fakeUid\nAPI_42_SECRET=$fakeSecret',
  );
}

/// A JSON response, encoded in UTF-8 (names can contain accents).
http.Response jsonResponse(Object body, [int status = 200]) {
  return http.Response.bytes(
    utf8.encode(json.encode(body)),
    status,
    headers: {'content-type': 'application/json; charset=utf-8'},
  );
}

typedef Handler = Future<http.Response> Function(http.Request request);

/// A fake 42 API: it answers like the real one, without any network.
///
/// Each endpoint has a default answer that a test can replace to simulate
/// an error (404, timeout, invalid JSON...). It also records every request,
/// so tests can check what the app sent (headers, body, number of calls).
class FakeApi {
  final List<http.Request> requests = [];

  int tokenCalls = 0;
  int userCalls = 0;
  int imageCalls = 0;

  /// Answer of `POST /oauth/token`. Default: a token valid for 2 hours.
  late Handler onToken = (request) async =>
      jsonResponse({'access_token': 'token-$tokenCalls', 'expires_in': 7200});

  /// Answer of `GET /v2/users/:login`. Default: a valid student.
  late Handler onUser = (request) async => jsonResponse(userJson());

  /// Answer of an image download (another host). Default: not found.
  late Handler onImage = (request) async => http.Response('', 404);

  late final MockClient client = MockClient((request) {
    requests.add(request);
    if (request.url.host != 'api.intra.42.fr') {
      imageCalls++;
      return onImage(request);
    }
    if (request.url.path == '/oauth/token') {
      tokenCalls++;
      return onToken(request);
    }
    if (request.url.path.startsWith('/v2/users/')) {
      userCalls++;
      return onUser(request);
    }
    return Future.value(http.Response('unknown route', 404));
  });

  late final ApiClient apiClient = ApiClient(httpClient: client);
  late final TokenManager tokenManager = TokenManager(apiClient);
  late final Api42Service service = Api42Service(apiClient, tokenManager);

  /// Requests sent to a given path.
  List<http.Request> requestsTo(String path) =>
      requests.where((r) => r.url.path == path).toList();
}

/// A fictional student, in the format of `GET /v2/users/:login`.
/// Every field can be overridden to build edge cases.
Map<String, dynamic> userJson({
  String login = 'jdoe',
  String? displayname = 'Jane Doe',
  String? email = 'jdoe@student.42.fr',
  String? phone = 'hidden',
  int wallet = 719,
  int correctionPoint = 4,
  String? imageUrl = 'https://cdn.intra.42.fr/users/medium_jdoe.jpg',
  List<Map<String, dynamic>>? cursusUsers,
  List<Map<String, dynamic>>? projectsUsers,
}) {
  return {
    'id': 1,
    'login': login,
    'displayname': displayname,
    'email': email,
    'phone': phone,
    'wallet': wallet,
    'correction_point': correctionPoint,
    'location': null,
    'kind': 'student',
    'image': {
      'link': imageUrl,
      'versions': {'medium': imageUrl},
    },
    'cursus_users': cursusUsers ?? [mainCursusJson()],
    'projects_users': projectsUsers ?? defaultProjectsJson(),
  };
}

/// The 42cursus (id 21), with enough skills to draw the radar.
Map<String, dynamic> mainCursusJson({
  double level = 11.60,
  List<Map<String, dynamic>>? skills,
  String beginAt = '2023-11-06T08:00:00.000Z',
}) {
  return {
    'level': level,
    'grade': 'Member',
    'begin_at': beginAt,
    'end_at': null,
    'cursus': {
      'id': 21,
      'name': '42cursus',
      'slug': '42cursus',
      'kind': 'main',
    },
    'skills':
        skills ??
        [
          {'name': 'Rigor', 'level': 8.34},
          {'name': 'Unix', 'level': 4.44},
          {'name': 'Algorithms & AI', 'level': 4.51},
        ],
  };
}

/// The C Piscine (id 9), started before the 42cursus.
Map<String, dynamic> piscineJson({double level = 9.12}) {
  return {
    'level': level,
    'grade': null,
    'begin_at': '2023-07-03T08:00:00.000Z',
    'end_at': '2023-07-28T08:00:00.000Z',
    'cursus': {
      'id': 9,
      'name': 'C Piscine',
      'slug': 'c-piscine',
      'kind': 'piscine',
    },
    'skills': [
      {'name': 'Unix', 'level': 2.0},
    ],
  };
}

Map<String, dynamic> projectJson({
  required String name,
  required String status,
  bool? validated,
  int? finalMark,
  String? markedAt,
  List<int> cursusIds = const [21],
}) {
  return {
    'status': status,
    'validated?': validated,
    'final_mark': finalMark,
    'marked_at': markedAt,
    'cursus_ids': cursusIds,
    'project': {'id': name.hashCode, 'name': name, 'slug': name},
  };
}

/// One passed, one failed and one in-progress project in the 42cursus.
List<Map<String, dynamic>> defaultProjectsJson() => [
  projectJson(
    name: 'libft',
    status: 'finished',
    validated: true,
    finalMark: 125,
    markedAt: '2023-11-15T10:00:00.000Z',
  ),
  projectJson(
    name: 'ft_printf',
    status: 'finished',
    validated: false,
    finalMark: 0,
    markedAt: '2023-11-23T10:00:00.000Z',
  ),
  projectJson(name: 'webserv', status: 'in_progress'),
];
