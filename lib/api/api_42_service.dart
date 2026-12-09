import 'dart:typed_data';

import 'package:json_annotation/json_annotation.dart';
import 'package:swifty_companion/models/user_dto.dart';
import 'package:swifty_companion/auth/token_manager.dart';

import '../exception/api_42_exception.dart';
import 'api_client.dart';
import 'api_config.dart';

class Api42Service {
  final ApiClient _apiClient;
  final TokenManager _tokenManager;

  /// Les photos déjà demandées, par URL. On garde le `Future` (pas les
  /// octets) pour qu'un 2e appel pendant le téléchargement attende le même,
  /// au lieu d'en lancer un second.
  final Map<String, Future<Uint8List?>> _imageCache = {};

  Api42Service(this._apiClient, this._tokenManager);

  Future<UserDto> fetchUser(String login) async {
    final cleaned = login.trim().toLowerCase();
    if (!RegExp(regexApi.loginRegex).hasMatch(cleaned)) {
      throw InvalidLoginException(login);
    }
    String token = await _tokenManager.getValidToken();
    try {
      Map<String, dynamic> json = await _apiClient.request(
        HttpMethod.get,
        ApiPaths.users + Uri.encodeComponent(cleaned),
        headers: {'Authorization': 'Bearer $token'},
      );
      return UserDto.fromJson(json);
    } on NotFoundException {
      throw UserNotFoundException(cleaned);
    } on CheckedFromJsonException catch (e) {
      throw InvalidResponseException.invalidFields([e.key ?? 'unknown']);
    }
  }

  /// Renvoie une photo de profil, téléchargée une seule fois puis gardée
  /// en cache tant que l'appli est ouverte.
  ///
  /// Renvoie `null` si l'image n'a pas pu être chargée, au lieu de lancer
  /// une exception : ce n'est qu'une photo, la page reste utilisable sans.
  Future<Uint8List?> fetchImage(String url) async {
    final bytes = await _imageCache.putIfAbsent(
      url,
      () => _downloadImage(url),
    );
    // Un échec (réseau coupé...) n'est pas gardé : on retentera la prochaine fois.
    if (bytes == null) {
      _imageCache.remove(url);
    }
    return bytes;
  }

  /// Télécharge une photo. Le CDN de 42 exige le token.
  Future<Uint8List?> _downloadImage(String url) async {
    final uri = Uri.tryParse(url);
    if (uri == null) {
      return null;
    }
    try {
      final token = await _tokenManager.getValidToken();
      return await _apiClient.download(
        uri,
        headers: {'Authorization': 'Bearer $token'},
      );
    } on Api42Exception {
      return null;
    }
  }
}
