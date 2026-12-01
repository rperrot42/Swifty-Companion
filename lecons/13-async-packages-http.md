# 13 — Packages, `async`/`await` et requêtes HTTP en Dart

## Les packages

Un **package** est une bibliothèque de code écrite par d'autres, que tu ajoutes à ton
projet. Ils sont publiés sur **pub.dev** (l'équivalent de npm pour Dart).

```bash
flutter pub add http flutter_dotenv
```

Cette commande :
1. ajoute les packages dans la section `dependencies:` de `pubspec.yaml` ;
2. les télécharge ;
3. met à jour `pubspec.lock` (les versions exactes installées).

### Les deux packages du projet, et comment les justifier

Le sujet exige de **justifier chaque bibliothèque** en soutenance.

| Package | Rôle | Justification |
|---------|------|---------------|
| `http` | envoyer des requêtes HTTP (`GET`, `POST`) | maintenu par l'**équipe Dart** elle-même, c'est le standard. Dart n'a pas d'équivalent aussi simple intégré pour Flutter |
| `flutter_dotenv` | lire le fichier `.env` dans l'app | le sujet impose de mettre les identifiants dans un `.env` ; ce package le lit et expose ses valeurs |

Avant d'ajouter un package : regarde sa page sur pub.dev (popularité, date de dernière
mise à jour, éditeur vérifié). Lis toujours son **README** : il explique l'installation.

### Le `.env` dans l'app

`flutter_dotenv` lit le `.env` comme un **asset** (un fichier embarqué dans l'app).
Il faut donc le déclarer dans `pubspec.yaml` :

```yaml
flutter:
  assets:
    - .env
```

⚠️ Conséquence (voir leçon 12) : le `.env` est **dans l'app installée**. Il n'est pas sur
git, ce qu'exige le sujet, mais quelqu'un qui décortique l'app pourrait le lire.

## Le problème : une requête prend du temps

Une requête vers l'API 42 prend environ 100 ms, parfois plusieurs secondes. Si l'app
attendait **en bloquant tout**, l'écran serait figé pendant ce temps : plus d'animation,
plus de réponse aux clics. Inacceptable.

Dart résout ça avec les **`Future`**.

## `Future` : une valeur qui arrivera plus tard

Pense à un **ticket de commande** dans un fast-food :

| Fast-food | Dart |
|-----------|------|
| tu commandes, on te donne un ticket | tu lances la requête, tu reçois un `Future` |
| tu n'as pas encore ton burger | tu n'as pas encore la réponse |
| tu peux faire autre chose en attendant | l'app reste fluide |
| ton numéro est appelé, tu récupères le burger | la réponse arrive, le `Future` est « complété » |

`Future<String>` = « un ticket pour une `String` qui arrivera plus tard ».

## `async` et `await`

```dart
Future<String> getGreeting() async {           // ① async : la fonction peut attendre
  final response = await http.get(             // ② await : « attends le résultat »
    Uri.parse('https://example.com'),
  );
  return response.body;                        // ③ renvoie la valeur
}
```

1. **`async`** : marque une fonction qui contient des `await`. Elle renvoie
   **automatiquement** un `Future` : on écrit `Future<String>`, même si on fait `return`
   d'une simple `String`.
2. **`await`** : « attends que ce `Future` soit complété, et donne-moi sa valeur ».
   Pendant l'attente, l'app **continue de tourner** (l'écran reste fluide).
3. **`await` n'est autorisé que dans une fonction `async`.**

### Le piège classique : oublier `await`

```dart
final response = http.get(Uri.parse('...'));     // ❌ response est un Future, pas une réponse
final response = await http.get(Uri.parse('...')); // ✅ response est la réponse
```

Sans `await`, tu obtiens le **ticket**, pas le burger. L'analyseur te prévient souvent
avec une erreur de type.

### Appeler une fonction `async` depuis un bouton

```dart
Future<void> _search() async {
  final result = await maFonctionQuiAttend();
  setState(() {
    _result = result;
  });
}

// dans build() :
ElevatedButton(onPressed: _search, child: Text('Rechercher')),
```

`Future<void>` : une fonction asynchrone qui ne renvoie rien.

## Les requêtes avec le package `http`

```dart
import 'package:http/http.dart' as http;
```

`as http` donne un **préfixe** au package : on écrit `http.get(...)`, ce qui montre
clairement d'où vient la fonction.

### GET (lire)

```dart
final response = await http.get(
  Uri.parse('https://exemple.com/ressource'),
  headers: {'Authorization': 'Bearer $token'},
);
```

### POST (envoyer des données)

```dart
final response = await http.post(
  Uri.parse('https://exemple.com/ressource'),
  body: {
    'cle1': 'valeur1',
    'cle2': 'valeur2',
  },
);
```

Un `body` sous forme de `Map` est envoyé comme le `-d cle=valeur` de `curl`.

### La réponse

| Propriété | Contenu |
|-----------|---------|
| `response.statusCode` | le code HTTP : `200`, `401`, `404`... |
| `response.body` | le corps de la réponse, en **texte** (`String`) |

`Uri.parse(...)` transforme une chaîne en adresse (`Uri`), le type qu'attend `http`.

## Lire du JSON

Le corps est du texte. Pour le transformer en données utilisables :

```dart
import 'dart:convert';

final data = jsonDecode(response.body);   // texte JSON → Map
final valeur = data['nom_du_champ'];      // lire un champ
```

`dart:convert` fait partie de Dart : pas de package à installer.

## Les valeurs qui peuvent être absentes : `?` et `!`

Dart distingue une valeur **toujours présente** d'une valeur **peut-être absente** (`null`) :

| Type | Peut être `null` ? |
|------|--------------------|
| `String` | non, jamais |
| `String?` | oui |

Exemple : `dotenv.env['API_42_UID']` est un `String?`, car la clé pourrait ne pas exister
dans le `.env`.

| Écriture | Signification |
|----------|---------------|
| `valeur!` | « je **garantis** que ce n'est pas `null` ». Si c'est `null` quand même : crash |
| `valeur ?? 'défaut'` | « si c'est `null`, prends `'défaut'` » |
| `if (valeur == null) { ... }` | vérifier, puis Dart sait que la valeur existe après |

Préfère vérifier ou `??`. N'utilise `!` que quand l'absence serait vraiment une erreur de
configuration (ce qui est le cas d'une clé manquante dans le `.env`).

## Organiser le code du projet

Avec plusieurs écrans et le code réseau, tout mettre dans `main.dart` devient illisible.
Une organisation simple et courante :

```
lib/
├── main.dart                  ← main() et MyApp seulement
├── pages/
│   ├── search_page.dart       ← vue 1
│   └── profile_page.dart      ← vue 2
└── services/
    └── api_42.dart            ← tout ce qui parle à l'API (token, requêtes)
```

Les pages ne savent pas **comment** on parle à l'API : elles appellent le service.
Si l'API change, un seul fichier est à modifier.

Pour utiliser un fichier dans un autre :

```dart
import 'package:swifty_companion/services/api_42.dart';
```

`swifty_companion` est le nom du projet dans `pubspec.yaml`, et le chemin part de `lib/`.
