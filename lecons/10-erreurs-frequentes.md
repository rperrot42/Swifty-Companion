# 10 — Lire et corriger les erreurs

## Lire un message d'erreur

```
lib/main.dart:11:16: Error: Type 'text' not found.
  Widget build(text context) {
               ^^^^
```

- `lib/main.dart:11:16` = fichier `main.dart`, **ligne 11, colonne 16**.
- Les `^^^^` soulignent l'endroit exact.
- Le message dit précisément ce qui ne va pas. Lis-le avant tout.

Dans l'IDE, les erreurs sont soulignées en rouge ; survole la ligne pour lire le message.
En terminal : `dart analyze lib`.

Types de messages de `dart analyze` :
- **error** : ne compile pas, à corriger.
- **warning** : compile, mais probablement une erreur.
- **info** : suggestion de style.

Si la trace d'erreur ne mentionne **aucun de tes fichiers** (seulement `flutter_tools`,
`vm_service`...), ce n'est pas ton code : voir la leçon 01 (hot restart qui échoue).

## Les erreurs rencontrées jusqu'ici

| Code fautif | Erreur | Correction |
|-------------|--------|------------|
| `MaterialApp(Scaffold(...))` | valeur passée sans nom de paramètre | `MaterialApp(home: Scaffold(...))` |
| `Body: ...` | `The named parameter 'Body' isn't defined` | `body:` (Dart est sensible à la casse) |
| `Center(Text)` | pas de nom de paramètre, et `Text` est la classe, pas un widget | `Center(child: Text('Hello'))` |
| `Text()` | il manque la chaîne | `Text('...')` |
| `Widget build(text context)` | `Type 'text' not found` | la signature est imposée : `Widget build(BuildContext context)` |
| `Column(Text('a'), Text('b'))` | les enfants doivent être nommés et dans une liste | `Column(children: [Text('a'), Text('b')])` |
| une parenthèse fermante en trop | erreur de syntaxe | formater le code et vérifier l'alignement des fermetures |
| `body:` sans `Scaffold` | `body` n'existe pas sur `MaterialApp` | chaque paramètre appartient à un widget précis |
| `Widget createState(BuildContext context) { Scaffold(...) }` | mauvaise signature, et l'écran n'a rien à faire là | `State<X> createState() => _XState();` et l'écran dans le `build()` du `State` |
| `Scaffold(...)` sans `return` | le widget est créé puis jeté | `return Scaffold(...);` |
| `return Scaffold(...),` | virgule au lieu de point-virgule | `return Scaffold(...);` |
| `class _XState extends State<X>` sans `{ }` | une classe sans corps | ajouter `{ ... }` |
| `@override` au-dessus du constructeur | `The annotation 'override' can only be used on ... methods` | le mettre au-dessus de `createState()` |
| `onPressed: _increment()` | la fonction est appelée pendant `build()` | `onPressed: _increment` (sans `()`) |
| `!_login.isEmpty` | `prefer_is_not_empty` (suggestion) | `_login.isNotEmpty` |
| `"texte " + variable` | `prefer_interpolation_to_compose_strings` (suggestion) | `'texte $variable'` |
| `Text(_controller)` | `Text` attend une `String`, pas un controller | afficher une variable `String` du `State` |
| `_counter++` sans `setState()` | aucun message, mais l'écran ne bouge pas | entourer de `setState(() { ... })` |

## Les erreurs de build

`flutter run` affiche souvent un message final vague :

```
Could not build the precompiled application for the device.
Error launching application on iPhone de Raphael.
```

La vraie cause est **plus haut** dans la sortie : remonte jusqu'à la première ligne `Error`.

| Vraie cause | Correction |
|-------------|------------|
| `No file or variants found for asset: images/a_dot_burr.jpeg` | un asset listé dans `pubspec.yaml` n'existe pas (ici, l'exemple du modèle Flutter). Ne lister que des fichiers qui existent, par exemple `- .env` seul |
| `Type 'text' not found` (et autres erreurs Dart) | une erreur dans ton code : `dart analyze lib` la montre plus clairement |

Rappel YAML : l'indentation compte. `assets:` est décalé de 2 espaces sous `flutter:`,
et chaque `- fichier` de 2 espaces de plus.

## Les erreurs de l'API 42 (avec `curl`)

| Message | Cause | Correction |
|---------|-------|------------|
| `{"error":"invalid_client", ... "unknown client, no client authentication included" ...}` | les variables `$API_42_UID` / `$API_42_SECRET` sont **vides** dans ce terminal (nouveau terminal, ou `source` lancé depuis un autre dossier) | `cd` dans le projet, `set -a; source .env; set +a`, puis vérifier avec `echo ${#API_42_UID}` (doit afficher 73) |
| `{"status":401,"error":"The access token is invalid"}` | token absent, faux ou **expiré** | redemander un token |
| code `404`, corps vide | le login n'existe pas | afficher « login introuvable » |
| `Could not resolve host` / timeout, **aucun code HTTP** | pas de réseau | en Dart : une exception à attraper avec `try` / `catch` |
| `curl -s ...` n'affiche **rien du tout** | `-s` (silent) masque aussi les erreurs | utiliser `-sS` (« show errors »), ou taper `echo $?` juste après : `0` = OK, `6` = serveur introuvable, `7` = connexion impossible, `28` = timeout |

**« Sans Wi-Fi » ≠ « sans Internet ».** Un iPhone branché par câble avec le partage de
connexion activé donne Internet au Mac, même Wi-Fi coupé. Pour tester sans réseau sur le
Mac : Wi-Fi coupé **et** iPhone débranché (ou partage désactivé). Pour l'app : mode avion
sur l'iPhone.

## Les « erreurs » qui n'en sont pas

| Ce que tu vois | Explication |
|----------------|-------------|
| texte rouge souligné de jaune, fond noir | il manque le `Scaffold` autour |
| `Column` collée à gauche | normal : elle est étroite, et le `body` ou le `Padding` la place en haut à gauche (leçon 04) |
| `Center` qui ne centre pas une `Column` verticalement | normal : la `Column` prend toute la hauteur (leçon 04) |
| bande rayée jaune et noire, `A RenderFlex overflowed by N pixels` | le contenu ne tient pas dans l'espace : `SingleChildScrollView` (leçon 11) |
