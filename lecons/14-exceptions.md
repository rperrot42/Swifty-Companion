# 14 — Les exceptions : `throw`, `try`, `catch`

Le sujet exige de **gérer toutes les erreurs** (login introuvable, réseau, etc.).
En Dart, ça passe par les exceptions.

## Deux familles d'échecs

| Échec | Exemple | Ce qui se passe tout seul |
|-------|---------|---------------------------|
| le serveur répond « non » | `401`, `404`, `invalid_client`, `500` | **rien** : `http` renvoie une réponse normale, avec un mauvais `statusCode` |
| le serveur ne répond pas | mode avion, timeout | `http` **lance une exception** automatiquement |

Le premier cas est le plus traître : sans vérifier le `statusCode`, le code lit
`data['access_token']` dans une réponse d'erreur, obtient `null`, et plante plus loin
avec un message incompréhensible.

> Toujours vérifier `response.statusCode` **avant** de lire le corps.

## Lancer : `throw`

```dart
if (response.statusCode != 200) {
  throw Exception('Impossible d\'obtenir un token (code ${response.statusCode})');
}
// ici, on sait que le code est 200
```

- `throw` interrompt **immédiatement** la fonction ; la suite n'est pas exécutée.
- L'exception **remonte** à la fonction appelante, puis à la suivante, jusqu'à ce que
  quelqu'un l'attrape. Si personne ne l'attrape : erreur dans la console, et l'action échoue.
- `Exception('message')` est la classe d'exception de base.

## Attraper : `try` / `catch`

```dart
try {
  await api.fetchToken();          // ① on essaie
  print('token obtenu');           //   seulement si ① a réussi
} catch (e) {
  print('Erreur : $e');            // ② sinon on arrive ici ; e = l'exception
}
```

`catch` attrape **les deux familles** : les `throw` de ton code, et les exceptions lancées
par `http` (pas de réseau).

### `finally` : ce qui s'exécute dans tous les cas

```dart
try {
  ...
} catch (e) {
  ...
} finally {
  // exécuté que ça ait réussi ou échoué
  // utile pour arrêter un indicateur de chargement
}
```

## Qui lance, qui attrape ?

| Où | Rôle | Pourquoi |
|----|------|----------|
| le **service** (`Api42Service`) | **lance** (`throw`) | il sait **ce qui** a échoué, pas comment l'afficher |
| la **page** (`SearchPage`) | **attrape** (`try` / `catch`) | elle sait **comment** prévenir l'utilisateur (message + `setState()`) |

### ❌ Le piège : avaler l'erreur

```dart
// dans le service — À NE PAS FAIRE
try {
  final response = await http.post(...);
  ...
} catch (e) {
  print(e);    // l'erreur disparaît ici
}
```

La page croit que tout s'est bien passé ; l'utilisateur voit une app qui ne réagit pas.
C'est l'équivalent du `curl -s` qui échoue en silence.

## Distinguer les erreurs : `on`

Pour afficher le **bon** message, on attrape chaque type d'exception séparément :

```dart
try {
  ...
} on SocketException {
  // pas de réseau                (import 'dart:io';)
} on TimeoutException {
  // le serveur met trop de temps (import 'dart:async';)
} catch (e) {
  // tout le reste
}
```

Les `on` sont testés **dans l'ordre** ; le `catch` final attrape ce qui reste.

### Créer ses propres exceptions

```dart
class UserNotFoundException implements Exception {
  final String login;
  UserNotFoundException(this.login);

  @override
  String toString() => 'Le login $login est introuvable';
}
```

Puis : `throw UserNotFoundException(login);` dans le service, et
`on UserNotFoundException catch (e) { ... }` dans la page.

`implements Exception` : la classe « se comporte comme » une exception.
`toString()` : le texte affiché quand on fait `print(e)` ou `'$e'`.

## Un vrai système d'exceptions (celui du projet)

`throw Exception('texte')` oblige la page à **lire le texte** pour savoir ce qui s'est
passé : fragile. Le projet utilise une **hiérarchie d'exceptions métier, scellée**.

```
Api42Exception                  ← sealed : la famille complète, fermée
├── NetworkException            ← pas de réseau
├── ApiTimeoutException         ← le serveur ne répond pas à temps
├── AuthenticationException     ← UID/SECRET refusés, ou token invalide même après renouvellement
├── UserNotFoundException       ← 404 sur /v2/users/:login
├── RateLimitException          ← 429, trop de requêtes
├── ServerException             ← 5xx et tout code inattendu
└── InvalidResponseException    ← code 200, mais contenu inutilisable (JSON invalide, champ absent)
```

### Les trois principes

1. **Le service traduit les erreurs techniques en erreurs métier.** La page ne voit jamais
   `SocketException` (`dart:io`) ni `ClientException` (package `http`) : ce sont des
   détails d'implémentation. Ils sont convertis **à un seul endroit**. Changer de package
   HTTP ne touche pas la page.
2. **`sealed` : le compilateur vérifie que tous les cas sont gérés.** Les sous-classes d'une
   classe `sealed` sont toutes dans le même fichier : la liste est fermée. Un `switch` sur
   l'exception devient **exhaustif** ; oublier un cas = erreur de compilation.
   > Argument de soutenance : « toutes les erreurs sont gérées, et c'est le compilateur qui le garantit ».
3. **Les exceptions portent des données, pas du texte.** `UserNotFoundException(login)`,
   `ServerException(statusCode)`. C'est la page qui choisit le message.

### La famille scellée

```dart
// lib/services/api_42_exceptions.dart
sealed class Api42Exception implements Exception {
  const Api42Exception();
}

final class UserNotFoundException extends Api42Exception {
  final String login;
  const UserNotFoundException(this.login);
}

// … les autres sur le même modèle
```

| Mot-clé | Effet |
|---------|-------|
| `sealed` | famille fermée → `switch` exhaustif possible |
| `final class` | personne ne peut en hériter |
| `implements Exception` | se lance et s'attrape comme une exception |

### La traduction, à un seul endroit du service : `_send`

**Le problème** : le token (`http.post`) et le profil (`http.get`) peuvent échouer de la
même façon (pas de réseau, serveur trop lent). Sans méthode commune, il faudrait copier
le même `try` / `on` / `throw` dans chaque méthode.

**La solution** : `_send`, une méthode privée qui reçoit une requête **déjà lancée**,
l'attend avec un délai maximum, et traduit les erreurs réseau.

```dart
Future<http.Response> _send(Future<http.Response> request) async {
  try {
    return await request.timeout(const Duration(seconds: 10));
  } on TimeoutException {          // dart:async
    throw const ApiTimeoutException();
  } on SocketException {           // dart:io
    throw const NetworkException();
  } on http.ClientException {      // package http : enveloppe souvent les erreurs réseau
    throw const NetworkException();
  }
}
```

| Ligne | Rôle |
|-------|------|
| `Future<http.Response> request` | une requête en cours (le « ticket ») |
| `request.timeout(...)` | abandonne au bout de 10 s en lançant une `TimeoutException` |
| `return await ...` | si tout va bien, renvoie la réponse telle quelle |
| les `on ... throw` | remplacent l'erreur technique par l'erreur métier |

Utilisation : on entoure simplement la requête habituelle.

```dart
final response = await _send(http.post(...));
final response = await _send(http.get(...));
```

- Le package `http` n'a **aucun délai par défaut** : sans `.timeout(...)`, une requête peut
  attendre indéfiniment (chargement infini).
- `_send` ne regarde **pas** le `statusCode` : un 404 est une réponse bien **arrivée**.
  C'est à chaque méthode (`fetchToken`, `fetchUser`) de donner un sens au code.

```
_send       → la réponse est-elle arrivée ?          (commun à toutes les requêtes)
fetchUser   → que veut dire ce code pour un profil ?  (propre à chaque requête)
```

#### Variante pour le bonus : passer une fonction

```dart
Future<http.Response> _send(Future<http.Response> Function() request) async {
  ...
  return await request().timeout(...);   // on APPELLE la fonction pour lancer la requête
}

final response = await _send(() => http.get(...));
```

Ici, `_send` reçoit une **fonction qui crée la requête**, pas la requête elle-même. Elle
peut donc la **relancer** : utile pour le bonus (sur un 401, redemander un token puis
refaire la requête). Inutile tant qu'on ne relance rien.

Puis, toujours dans le service, les codes HTTP :

| Code | Exception |
|------|-----------|
| `200` | pas d'exception, on lit le JSON |
| `401` | `AuthenticationException` (après une tentative de renouvellement du token, pour `/v2`) |
| `404` | `UserNotFoundException(login)` |
| `429` | `RateLimitException` |
| autre | `ServerException(statusCode)` |

### Dans la page : un `switch` exhaustif

```dart
try {
  ...
} on Api42Exception catch (e) {
  final message = switch (e) {
    NetworkException() => 'Pas de connexion Internet',
    UserNotFoundException(:final login) => 'Le login « $login » est introuvable',
    // … un cas par sous-classe, sinon : erreur de compilation
  };
  setState(() => _error = message);
}
```

`UserNotFoundException(:final login)` est un **pattern** (Dart 3) : il vérifie le type et
extrait le champ `login` en une écriture.

Pour vérifier que l'exhaustivité fonctionne : commente un cas, le code ne doit plus compiler.

## Résumé

1. Le service vérifie le `statusCode` et **lance** une exception métier précise.
2. Les erreurs réseau et les timeouts, lancés par `http` et `dart:async`, sont **traduits**
   en exceptions métier dans `_send()`.
3. La page **attrape** `api_42_exception.dart` et gère chaque cas avec un `switch` exhaustif,
   puis affiche le message avec `setState()`.
4. On n'avale **jamais** une erreur sans la transmettre ou l'afficher.
