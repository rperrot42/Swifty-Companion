abstract final class ApiConfig {
  static const timeout = Duration(seconds: 10);
  static const String scheme = "https";
}

abstract final class ApiPaths {
  static const String api42Path = "api.intra.42.fr";
  static const String createTokenPath = "/oauth/token";
  static const String users = "v2/users/";
}

abstract final class regexApi {
  static const String loginRegex = r'^[a-z0-9_-]+$';
}

enum HttpMethod { post, get, put, delete }
