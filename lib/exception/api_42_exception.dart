/// Erreurs métier de l'API 42.
///
/// La famille est `sealed` : toutes les sous-classes sont dans ce fichier,
/// ce qui permet un `switch` exhaustif dans l'interface.
sealed class Api42Exception implements Exception {
  const Api42Exception();
}

/// Le login demandé n'existe pas (HTTP 404).
final class UserNotFoundException extends Api42Exception {
  final String login;

  const UserNotFoundException(this.login);

  @override
  String toString() => 'UserNotFoundException: user "$login" does not exist';
}

/// Le login saisi n'a pas la forme d'un login 42 (vide, ou avec des caractères
/// non autorisés). Lancée avant toute requête : l'API n'est pas appelée.
final class InvalidLoginException extends Api42Exception {
  final String login;

  const InvalidLoginException(this.login);

  @override
  String toString() => 'InvalidLoginException: "$login" is not a valid login';
}

/// La ressource demandée n'existe pas (HTTP 404).
///
/// Lancée par `ApiClient`, qui ne sait pas ce que représente [path].
/// C'est à l'appelant de la traduire si besoin (par exemple en
/// [UserNotFoundException] pour un login).
final class NotFoundException extends Api42Exception {
  final String path;

  const NotFoundException(this.path);

  @override
  String toString() => 'NotFoundException: nothing found at "$path"';
}

/// Pas de connexion réseau (mode avion, serveur introuvable...).
final class NetworkException extends Api42Exception {
  const NetworkException();

  @override
  String toString() => 'NetworkException: network is unavailable';
}

/// Le serveur n'a pas répondu dans le délai imparti.
final class ApiTimeoutException extends Api42Exception {
  const ApiTimeoutException();

  @override
  String toString() =>
      'ApiTimeoutException: the server did not respond in time';
}

/// Les identifiants (UID/SECRET) sont refusés, ou le token reste invalide
/// même après renouvellement (HTTP 401, `invalid_client`).
final class AuthenticationException extends Api42Exception {
  const AuthenticationException();

  @override
  String toString() =>
      'AuthenticationException: API credentials or token were rejected';
}

/// Trop de requêtes envoyées en peu de temps (HTTP 429).
final class RateLimitException extends Api42Exception {
  const RateLimitException();

  @override
  String toString() => 'RateLimitException: too many requests';
}

/// Erreur du serveur (5xx) ou code HTTP inattendu.
final class ServerException extends Api42Exception {
  final int statusCode;

  const ServerException(this.statusCode);

  @override
  String toString() => 'ServerException: unexpected HTTP status $statusCode';
}

/// La réponse est arrivée avec un bon code, mais son contenu est inutilisable :
/// JSON invalide, champ attendu absent ou d'un type inattendu.
final class InvalidResponseException extends Api42Exception {
  /// Les champs absents ou invalides (vide si le corps n'est pas du JSON).
  final List<String> invalidFields;

  /// Le corps de la réponse n'est pas du JSON.
  const InvalidResponseException.notJson() : invalidFields = const [];

  /// Un ou plusieurs champs attendus sont absents ou d'un type inattendu.
  const InvalidResponseException.invalidFields(this.invalidFields);

  @override
  String toString() => invalidFields.isEmpty
      ? 'InvalidResponseException: response body is not valid JSON'
      : 'InvalidResponseException: invalid value for ${invalidFields.join(', ')}';
}
