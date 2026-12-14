import 'dart:async';
import 'dart:io';
import 'dart:typed_data';

import 'package:http/http.dart' as http;

import 'package:swifty_companion/exception/api_42_exception.dart';
import 'package:swifty_companion/api/api_config.dart';

import 'dart:convert';

class ApiClient {
  /// The HTTP client that actually sends the requests. In production it is
  /// the real one (`http.Client()`); tests pass a fake one (`MockClient`)
  /// to simulate responses and failures without any network.
  final http.Client _http;

  ApiClient({http.Client? httpClient}) : _http = httpClient ?? http.Client();

  Future<Map<String, dynamic>> request(
    HttpMethod method,
    String path, {
    Map<String, String>? headers,
    Map<String, String>? body,
  }) async {
    try {
      final Uri uri = Uri(
        scheme: ApiConfig.scheme,
        host: ApiPaths.api42Path,
        path: path,
      );
      final request = switch (method) {
        HttpMethod.get => _http.get(uri, headers: headers),
        HttpMethod.post => _http.post(uri, headers: headers, body: body),
        HttpMethod.put => _http.put(uri, headers: headers, body: body),
        HttpMethod.delete => _http.delete(uri, headers: headers, body: body),
      };

      final response = await _send(request, path);
      return json.decode(response.body);
    } on FormatException {
      throw const InvalidResponseException.notJson();
    }
  }

  /// Télécharge un fichier brut (une image...) depuis une URL complète,
  /// et renvoie ses octets tels quels (pas de décodage JSON).
  Future<Uint8List> download(Uri url, {Map<String, String>? headers}) async {
    final response = await _send(_http.get(url, headers: headers), url.path);
    return response.bodyBytes;
  }

  /// Attend la réponse, vérifie son code HTTP, et traduit les erreurs
  /// réseau en [Api42Exception]. Commun à [request] et [download].
  Future<http.Response> _send(
    Future<http.Response> request,
    String path,
  ) async {
    try {
      final response = await request.timeout(ApiConfig.timeout);
      if (response.statusCode == HttpStatus.unauthorized) {
        throw const AuthenticationException();
      }
      if (response.statusCode == HttpStatus.notFound) {
        throw NotFoundException(path);
      }
      if (response.statusCode == HttpStatus.tooManyRequests) {
        throw const RateLimitException();
      }
      // Succès = un code 2xx (200 à 299).
      if (response.statusCode < HttpStatus.ok ||
          response.statusCode >= HttpStatus.multipleChoices) {
        throw ServerException(response.statusCode);
      }
      return response;
    } on TimeoutException {
      throw const ApiTimeoutException();
    } on SocketException {
      throw const NetworkException();
    } on http.ClientException {
      throw const NetworkException();
    }
  }
}
