abstract final class ApiConfig {
  static const timeout = Duration(seconds: 10);
  static const String scheme = "https";
}

abstract final class ApiPaths {
  static const String api42Path = "api.intra.42.fr";
  static const String createTokenPath = "/oauth/token";
  static const String getInfoUser = "v2/users";
}

enum HttpMethod { post, get, put, delete }
