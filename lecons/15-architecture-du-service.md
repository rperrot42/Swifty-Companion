# 15 — L'architecture du service API (`Api42Service`)

Fichier : `lib/services/api_42_service.dart`. Cette leçon explique chaque choix,
pour pouvoir le défendre en soutenance.

## Vue d'ensemble

```
La page appelle :  fetchUser('rperrot')
                        │
                        ▼
               _authorizedGet(uri) ───► _getValidToken()
                        │                    │ token gardé et valide ? → on le réutilise
                        │                    │ sinon → _fetchToken() (POST /oauth/token)
                        ▼
                     _send(requête)     ← délai max + erreurs réseau → exceptions métier
                        │
                        ▼
               réponse 401 ? → on oublie le token, nouvel essai UNE fois (bonus)
                        │
                        ▼
                  _checkStatus()        ← codes HTTP → exceptions métier
                        │
                        ▼
                  _decodeObject()       ← JSON invalide → InvalidResponseException
                        │
                        ▼
              Map<String, dynamic> renvoyée à la page
```

**Une seule méthode publique : `fetchUser(login)`.** La page ne sait pas qu'un token
existe. Tout le reste est privé (`_`).

## Une méthode = une responsabilité

| Méthode | Son seul travail |
|---------|------------------|
| `fetchUser` | orchestrer : construire l'URL, faire la requête, gérer le nouvel essai sur 401 |
| `_authorizedGet` | faire un `GET` avec le token dans l'en-tête |
| `_getValidToken` | décider : réutiliser le token ou en demander un |
| `_fetchToken` | obtenir un token et le mémoriser |
| `_send` | attendre la réponse au plus 10 s, traduire les erreurs réseau |
| `_checkStatus` | traduire les codes HTTP d'échec |
| `_decodeObject` | transformer le texte en `Map`, ou échouer proprement |

Avant, tout était dans une seule méthode : un bug dans le JSON obligeait à relire la
requête, les statuts et le stockage. Maintenant, chaque problème a **un seul endroit**.

## Les choix, un par un

### Le token : demandé au besoin, réutilisé, renouvelé

```dart
final stillValid = token != null &&
    expiresAt != null &&
    DateTime.now().isBefore(expiresAt.subtract(_expiryMargin));
```

- **Exigence du sujet** : pas de token par requête. Le token est gardé dans `_token`.
- **Marge de 60 s** (`_expiryMargin`) : on renouvelle un peu **avant** l'expiration, pour
  ne pas envoyer un token qui expire pendant le trajet de la requête.
- **Variables locales** `token` et `expiresAt` : Dart ne « promeut » pas les champs de
  classe (leçon 14, erreur `isEmpty`), mais il promeut les variables locales.

### Le nouvel essai sur 401 (bonus du sujet)

```dart
if (response.statusCode == HttpStatus.unauthorized) {
  _clearToken();
  response = await _authorizedGet(uri);
}
```

Même avec la marge, un token peut être refusé avant sa date (révocation). On l'oublie,
on en prend un neuf, et on réessaie **une seule fois** : si ça échoue encore,
`_checkStatus` lance `AuthenticationException`. Jamais de boucle infinie.

### La demande de token partagée : `_pendingToken`

```dart
return _pendingToken ??= _fetchToken().whenComplete(() => _pendingToken = null);
```

Si deux recherches partent en même temps sans token, sans cette ligne, **deux** tokens
seraient demandés. Ici, la deuxième réutilise la demande déjà en cours.

- `a ??= b` : « si `a` est `null`, lui donner `b` ; dans tous les cas, renvoyer `a` ».
- `whenComplete` : quand la demande se termine (succès ou échec), on efface `_pendingToken`
  pour que la prochaine expiration déclenche une nouvelle demande.

### L'URL : `Uri(pathSegments: ...)`

```dart
Uri(scheme: 'https', host: _host, pathSegments: ['v2', 'users', login])
```

Plutôt que `'https://api.intra.42.fr/v2/users/$login'`. Le login vient de l'utilisateur :
s'il contient `/`, `?` ou un espace, une simple chaîne fabriquerait une **autre URL**.
`pathSegments` **encode** chaque morceau : le login reste un seul segment, quoi qu'il contienne.

### Les codes HTTP : `HttpStatus` et `switch`

```dart
switch (response.statusCode) {
  case HttpStatus.ok: return;
  case HttpStatus.unauthorized: throw const AuthenticationException();
  case HttpStatus.notFound when login != null: throw UserNotFoundException(login);
  case HttpStatus.tooManyRequests: throw const RateLimitException();
  case final code: throw ServerException(code);
}
```

- `HttpStatus.notFound` plutôt que `404` : le code se lit tout seul (constantes de `dart:io`).
- `when login != null` : une **garde**. Un 404 n'est « utilisateur introuvable » que si on
  cherchait un utilisateur. Un 404 sur `/oauth/token` serait une erreur serveur.
- `case final code` : attrape **tout le reste** et récupère le code dans `code`.

### Le JSON : `_decodeObject`

Vérifie que le corps est du JSON **et** que c'est un objet (`{ ... }`). Sinon,
`InvalidResponseException`. Les champs précis sont ensuite vérifiés par un **map pattern**
(`if (data case {'access_token': String token, 'expires_in': int seconds})`).

### Le client HTTP injecté : `http.Client`

```dart
Api42Service({http.Client? client}) : _client = client ?? http.Client();
```

- On utilise **un** `http.Client` réutilisé, plutôt que `http.post(...)` qui en crée un à
  chaque appel : la connexion au serveur est réutilisée, c'est plus rapide.
- Le paramètre optionnel `client` permet, dans des **tests**, de donner un faux client qui
  renvoie des réponses préparées (404, 500...), sans réseau. C'est l'**injection de dépendance**.
- `close()` libère la connexion quand le service n'est plus utilisé.

### Les constantes : `static const`

`_host`, `_timeout`, `_expiryMargin` : des valeurs fixes, **nommées**, en un seul endroit.
`static` = elles appartiennent à la classe, pas à chaque objet.

### Jamais de `print` du token

Afficher le token dans les logs, c'est le diffuser. Le service ne l'affiche nulle part.

## Une seule instance pour toute l'app

Créer `Api42Service()` à chaque recherche ferait perdre le token à chaque fois. Le service
est créé **une fois** dans `main.dart` et **transmis** à la page par son constructeur.
