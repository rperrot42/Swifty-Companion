# Apprendre Flutter — exercices Swifty Companion

Progression en petits exercices, un concept à la fois, avant d'attaquer le projet.
Les explications complètes de chaque notion sont dans le dossier [`lecons/`](lecons/README.md).

| # | Exercice | Concept | Statut |
|---|----------|---------|--------|
| 1 | Afficher un texte centré | `StatelessWidget`, `build()`, arbre de widgets | ✅ |
| 2 | Empiler et espacer plusieurs éléments | `Column`, `Padding`, `SizedBox`, alignement | ✅ |
| 3 | Un compteur écrit de zéro | `StatefulWidget`, `State`, `setState()` | ✅ |
| 4 | Un champ dont on relit le texte | `TextEditingController`, `initState()`, `dispose()` | ✅ |
| 5 | Faire déborder l'écran puis le réparer | clavier, overflow, défilement | ✅ |
| 6 | Parler à l'API 42 à la main, avec `curl` | OAuth2, token, HTTP, codes d'erreur | ✅ (étape C à finir) |
| 7 | Obtenir un token depuis l'app Flutter | packages, `async`/`await`, `http`, JSON | ✅ |
| 8 | L'architecture réseau propre | classes, composition, responsabilités, constantes | ⏳ en cours |

À partir de l'exercice 6, on travaille sur le vrai projet.

## 📍 Où on en est (fin de session du 01/12)

**Fait** : toute la couche réseau et les données.
- `ApiClient`, `TokenManager`, `Api42Service`, injectés depuis `main()`.
- Le service valide le login (liste blanche + `Uri.encodeComponent`), et traduit les erreurs :
  `NotFoundException` → `UserNotFoundException`, `CheckedFromJsonException` → `InvalidResponseException`.
- Les DTO dans `lib/models/` avec `json_serializable`, testés sur un vrai profil
  (2 cursus, 69 projets, 4 échoués).
- Leçon 16 : DTO et `json_serializable`.

**Pour reprendre :**
1. **Commiter** le travail du jour (avec les fichiers `.g.dart`).
2. Les getters de logique dans les DTO : niveau entier et **pourcentage** d'un skill,
   **cursus principal** (`kind == 'main'`, sinon le dernier), **projets à afficher**
   (attention à *Exam Rank 03* : `in_progress` mais `validated? == true`).
3. Les finitions du service : `getProfil` → `fetchUser`, champs privés,
   `HttpHeaders.authorizationHeader`, `RegExp` en `static final`.
4. **L'écran de recherche** : état de chargement, bouton désactivé, message pour chaque
   exception (`switch` exhaustif), puis **navigation** vers la vue profil.
5. **La vue profil** : photo, infos, skills (niveau + %), projets réussis/échoués.
6. Bonus : nouvel essai unique sur 401.

---

## Exercice 4 : le champ de texte

**Objectif** : un champ où tu tapes un login, un bouton « Rechercher », et en dessous
le texte `Recherche de : rperrot` qui apparaît quand tu appuies.

### Les nouvelles notions

**`TextField`** : le champ de saisie. `decoration:` ajoute un libellé et une bordure :

```dart
TextField(
  decoration: InputDecoration(
    labelText: 'Login',
    border: OutlineInputBorder(),
  ),
),
```

**`TextEditingController`** : la « télécommande » du champ. Tu la branches sur le
`TextField` avec `controller:`, puis tu lis ce qui est tapé avec `_controller.text`.

- C'est une **variable du `State`** (comme `_counter`), car elle doit survivre aux
  rafraîchissements. Jamais dans `build()`, jamais dans le widget.
- Sa valeur est un objet neuf : `TextEditingController()`.
  Avec un texte de départ : `TextEditingController(text: 'rperrot')`.
- Autres actions : `_controller.text = 'abc';`, `_controller.clear();`.

**`initState()` et `dispose()`** : méthodes du cycle de vie du `State`, réécrites avec `@override`.

| Méthode | Quand Flutter l'appelle | Pour quoi faire |
|---------|-------------------------|-----------------|
| `initState()` | une fois, à la création du `State` | créer ce qui doit l'être |
| `build()` | à chaque rafraîchissement | construire l'écran |
| `dispose()` | une fois, quand la page disparaît | **libérer** le controller |

Règle : tout ce que tu crées, tu le libères dans `dispose()` (sinon fuite de mémoire).

- `super.initState();` **en premier** : le parent pose les fondations, puis toi.
- `super.dispose();` **en dernier** : tu sors tes meubles, puis le parent démolit.

### Deux façons de créer le controller

```dart
// Façon 1 : déclaré vide, créé dans initState()
late final TextEditingController _controller;   // late = « rempli plus tard, promis »

@override
void initState() {
  super.initState();
  _controller = TextEditingController();
}

// Façon 2 (plus courte, suffisante ici) : créé directement
final _controller = TextEditingController();
```

Dans les deux cas, garde le `dispose()`.

### Les étapes

1. **Une page propre** : crée `SearchPage` (`StatefulWidget`) + `_SearchPageState`,
   et mets `SearchPage()` dans le `home:` de `MaterialApp`.
2. **Les variables** dans `_SearchPageState` :
   - le controller (façon 1 ou 2) ;
   - `String _searchedLogin = '';`
3. **`initState()`** (si façon 1) : crée le controller.
4. **`dispose()`** : `_controller.dispose();` puis `super.dispose();`.
5. **`build()`** : une `Column` avec
   - le `TextField` branché sur `_controller`,
   - un `ElevatedButton` « Rechercher »,
   - un `Text` qui affiche le login recherché.
6. **Au clic** : dans un `setState()`, copie `_controller.text` dans `_searchedLogin`.
7. **Affichage conditionnel** : n'affiche `Recherche de : …` que si
   `_searchedLogin.isNotEmpty` (un `if` dans `children: [ ]`).

### Les expériences

1. Tape un login, appuie sur le bouton : le texte apparaît ?
2. Clique dans le champ : que devient la mise en page quand le clavier s'ouvre ?
3. Bonus : ajoute `onSubmitted:` au `TextField` pour lancer la recherche avec la touche
   « Entrée ». Il attend une fonction qui reçoit la valeur tapée : `(value) { ... }`.

---

### Ce qu'on a retenu de l'exercice 4

- Le controller sert à **lire** le champ. L'affichage passe par une **variable normale**
  (`_login`) modifiée dans `setState()`.
- Une variable du `State` contient **la donnée brute** (`'rperrot'`) ; `build()` décide
  **comment l'afficher** (`'Recherche de : $_login'`).
- On n'« ajoute » jamais un widget : on décrit la page selon les valeurs
  (`if (_login.isNotEmpty) Text(...)`), et `setState()` fait le reste.
- Taper dans le champ ne change pas le `Text` : seul le controller change,
  personne n'appelle `setState()`.

---

## Exercice 5 : le clavier et le débordement

**Objectif** : comprendre la bande rayée jaune et noire (« overflow ») et la réparer.

Provoqué en tournant l'iPhone **en paysage** avec le **clavier ouvert** :

```
A RenderFlex overflowed by 23 pixels on the bottom.
constraints: BoxConstraints(0.0<=w<=820.0, 0.0<=h<=81.0)
```

Correction : envelopper le contenu dans un `SingleChildScrollView`.

```dart
SingleChildScrollView(
  padding: EdgeInsets.all(16),   // la marge défile avec le contenu
  child: Column(...),
)
```

Explications complètes : [`lecons/11-overflow-et-defilement.md`](lecons/11-overflow-et-defilement.md).

---

## Aide-mémoire des notions vues

### Structure
- `MaterialApp` : l'application (thème, navigation, premier écran via `home:`).
- `Scaffold` : une page (`appBar:`, `body:`, fond, gestion du clavier).
- Chaque paramètre appartient à un widget précis (`body` n'existe que sur `Scaffold`).
- `child:` = un seul enfant ; `children: [ ]` = une liste.

### Mise en page
- **Les contraintes descendent, les tailles remontent, le parent positionne.**
- `Column` : axe principal vertical (`mainAxisAlignment`), axe secondaire horizontal
  (`crossAxisAlignment`). Elle prend toute la hauteur, mais seulement la largeur de son
  enfant le plus large. `mainAxisSize: MainAxisSize.min` la réduit à son contenu.
- `Center` centre dans les deux sens, mais on ne peut centrer que ce qui est plus petit.
- `Padding(padding: EdgeInsets.all(16), child: ...)` : une marge.
- `SizedBox(height: 8)` : un espace vide.

### État
- `StatelessWidget` : rien à mémoriser ; `build()` est dans le widget.
- `StatefulWidget` : une paire de classes.
  - Le widget (`SearchPage`) : constructeur + `createState()` seulement.
  - Le `State` (`_SearchPageState`) : variables + `build()` + `setState()`.
- Ordre au lancement : `createState()` (une fois) → `build()`.
  Puis chaque `setState()` → `build()` à nouveau.
- `setState()` ne crée rien : il modifie, puis prévient Flutter de redessiner.
  Sans lui, la variable change mais l'écran reste figé.

### Conditions dans l'interface
| Besoin | Outil |
|--------|-------|
| changer une couleur, un texte | ternaire `cond ? a : b` |
| widget A **ou** widget B | ternaire, ou `switch` expression |
| widget présent **ou absent** | `if` dans `children: [ ]` |
| logique longue | méthode `Widget _buildXxx()` avec de vrais `if/else` |

Un paramètre attend une **expression** (une valeur) : un `if { } else { }` classique
n'y est pas autorisé, d'où le ternaire.

### Boutons
- `ElevatedButton`, `FilledButton`, `OutlinedButton`, `TextButton`, `IconButton`.
- `onPressed: _maFonction` (sans `()`, on donne la fonction) ;
  `onPressed: null` désactive le bouton.

### Conventions de code
- 2 espaces d'indentation, virgules finales partout, `child`/`children` en dernier.
- Classes en `UpperCamelCase`, variables et fonctions en `lowerCamelCase`,
  fichiers en `snake_case.dart`, `_` devant ce qui est privé.
- `@override` au-dessus de chaque méthode réécrite (jamais sur un constructeur).
- Formater : Cmd+Option+L, ou `dart format lib`. Vérifier : `dart analyze lib`.

### Outils
- `r` hot reload (garde l'état), `R` hot restart (remet tout à zéro), `q` quitter.
- Si le hot reload/restart échoue : Stop puis Run (ou `q` puis `flutter run`).
- `p` dans le terminal : debug paint (voir les cadres des widgets).

---

## Exercice 6 : l'API 42 à la main, avec `curl`

**Objectif** : comprendre OAuth2 et l'API **avant** d'écrire du Dart. `curl` envoie des
requêtes HTTP depuis le terminal : tu verras exactement ce que ton app devra faire.

Leçon associée : [`lecons/12-oauth2-et-api-42.md`](lecons/12-oauth2-et-api-42.md).

⚠️ Ne colle **jamais** le SECRET ni le token dans un chat. Tu peux coller le reste
des réponses (les profils sont publics) en masquant le token.

### Étape A : charger les identifiants dans le terminal

```bash
cd ~/Code/ecole/Swifty-Companion
set -a; source .env; set +a
```

`source .env` lit le fichier, `set -a` transforme chaque ligne en variable d'environnement.
Vérifie sans afficher le secret : `echo ${#API_42_SECRET}` affiche sa **longueur**.

### Étape B : obtenir un token

```bash
curl -s -X POST https://api.intra.42.fr/oauth/token \
  -d grant_type=client_credentials \
  -d client_id="$API_42_UID" \
  -d client_secret="$API_42_SECRET"
```

- `-X POST` : la méthode ; `-d` : un champ du corps de la requête ; `-s` : mode silencieux.
- Repère dans la réponse : `access_token`, `expires_in`, `created_at`.

Range le token dans une variable :

```bash
TOKEN="colle_ici_la_valeur_de_access_token"
```

**Questions** : combien de temps le token est-il valide ? Quel scope a-t-il ?

### Étape C : chercher un étudiant

```bash
curl -s -H "Authorization: Bearer $TOKEN" https://api.intra.42.fr/v2/users/TON_LOGIN
```

`-H` ajoute un en-tête. La réponse est longue ; pour la lire proprement :

```bash
curl -s -H "Authorization: Bearer $TOKEN" https://api.intra.42.fr/v2/users/TON_LOGIN | python3 -m json.tool | less
```

(`q` pour quitter `less`, `/` pour chercher un mot.)

**Questions** : trouve dans le JSON
1. ton email, ton wallet, tes points d'évaluation ;
2. l'URL de ta photo de profil ;
3. ton niveau et tes skills (dans quel champ ? pourquoi y a-t-il plusieurs cursus ?) ;
4. un projet réussi et, si tu en as, un projet échoué : quels champs les distinguent ?

### Étape D : provoquer les erreurs

Ajoute `-w "\n%{http_code}\n"` à la fin de chaque commande pour voir le **code de statut**.

1. Un login qui n'existe pas (`/v2/users/zzzzzzzz`) : quel code ?
2. Sans l'en-tête `Authorization` : quel code ?
3. Avec un token faux (`Bearer abc`) : quel code ?
4. Coupe le Wi-Fi et relance : que se passe-t-il ?

Ce sont exactement les erreurs que l'app devra gérer.

### Étape E : la durée de vie du token

```bash
curl -s -H "Authorization: Bearer $TOKEN" https://api.intra.42.fr/oauth/token/info
```

**Question** : combien de secondes reste-t-il ? Redemande un token (étape B) : est-ce le même ?

---

## Exercice 7 : obtenir un token depuis l'app

**Objectif** : refaire en Dart ce que tu as fait avec `curl` à l'étape B. Quand tu appuies
sur « Rechercher », l'app demande un token à l'API et affiche dans la console sa
**longueur** (jamais le token lui-même).

Leçon associée : [`lecons/13-async-packages-http.md`](lecons/13-async-packages-http.md).

### Étape A : installer les packages

1. `flutter pub add http flutter_dotenv`
2. Ouvre `pubspec.yaml` et vérifie qu'ils sont dans `dependencies:`.
3. Déclare le `.env` comme asset dans `pubspec.yaml` (voir la leçon 13).
4. Lis le README de `flutter_dotenv` sur pub.dev : il montre comment charger le `.env`
   au démarrage de l'app, dans `main()`.

**Question** : pourquoi `main()` doit-elle devenir `async` pour charger le `.env` ?

### Étape B : organiser les fichiers

Crée `lib/services/api_42.dart` (le service) et déplace ta page dans
`lib/pages/search_page.dart`. `main.dart` ne garde que `main()` et `MyApp`.
Pense aux `import`.

### Étape C : la fonction qui demande le token

Dans `lib/services/api_42.dart`, écris une fonction `Future<String> fetchToken()` qui :

1. lit l'UID et le SECRET depuis `dotenv.env` ;
2. envoie le `POST` vers `https://api.intra.42.fr/oauth/token`, avec les **trois mêmes
   champs** que ta commande `curl` de l'étape B de l'exercice 6 ;
3. décode le JSON de la réponse ;
4. renvoie le champ `access_token`.

Traduis ta commande `curl` morceau par morceau :

| `curl` | Dart |
|--------|------|
| `-X POST https://...` | `await http.post(Uri.parse('https://...'), ...)` |
| `-d grant_type=...` | une entrée dans le `body: { ... }` |
| la réponse JSON | `jsonDecode(response.body)` |

### Étape D : l'appeler depuis le bouton

1. Transforme ta fonction du bouton en `Future<void> _search() async`.
2. Appelle `fetchToken()` avec `await`.
3. Affiche la **longueur** du token : `print(token.length);`

Sur l'iPhone, appuie sur « Rechercher » et regarde la console de `flutter run`.

### Les expériences

1. Retire le `await` devant `fetchToken()` : que dit l'analyseur ? Pourquoi ?
2. Appuie deux fois sur « Rechercher » : obtiens-tu le même token ? (affiche
   `token.substring(token.length - 8)`, les 8 derniers caractères)
3. Mets l'iPhone en **mode avion** et appuie sur « Rechercher » : que se passe-t-il dans
   la console ? Et à l'écran ?
4. Change une lettre de `client_id` dans le code : quel `statusCode` reçois-tu ? Que contient
   `response.body` ?

Les expériences 3 et 4 préparent l'exercice suivant : la gestion des erreurs.

---

## Exercice 8 : l'architecture réseau propre

**Objectif** : réorganiser le code réseau en classes qui ont **chacune un seul rôle**,
puis écrire `fetchUser(login)`. Leçons associées : 13, 14.

### L'organisation cible

```
lib/
├── main.dart
├── api/
│   ├── api_config.dart       ← les constantes : hôte, timeout, marge du token
│   ├── api_client.dart       ← le TRANSPORT : envoyer, timeout, erreurs réseau, codes HTTP, JSON
│   ├── api_42_service.dart   ← le MÉTIER : fetchUser(login)
│   └── api_42_exception.dart ← les exceptions métier (sealed)
├── auth/
│   └── token_manager.dart    ← l'AUTHENTIFICATION : obtenir, réutiliser, renouveler le token
├── models/                   ← plus tard : User, Skill, Project
└── pages/
```

```
SearchPage → Api42Service.fetchUser(login)
                ├── TokenManager  → un token valide (réutilisé ou nouveau)
                └── ApiClient     → la requête, les erreurs, le JSON
```

Chaque classe **utilise** celle du dessous en la gardant en champ (composition).
Une **seule** instance de chaque pour toute l'app.

### Étape A : ranger

1. Créer `lib/api/` et `lib/auth/`.
2. Déplacer les fichiers avec **clic droit → Refactor → Move** (F6) : l'IDE met à jour les imports.
3. Vérifier : `dart analyze lib`.

### Étape B : les constantes

`lib/api/api_config.dart`, une classe `abstract final class ApiConfig` avec des `static const` :
l'hôte, le timeout, la marge du token. Jamais de secret dedans (ils restent dans le `.env`).

### Étape C : concevoir `ApiClient` (répondre AVANT de coder)

1. Quelles méthodes publiques ? (un `POST` pour le token, un `GET` pour le profil.) Quels paramètres ?
2. Que renvoient-elles : la `http.Response` brute, ou le JSON décodé ?
3. `ApiClient` ne sait pas ce qu'est un login : comment `Api42Service` saura-t-il lancer
   `UserNotFoundException` sur un 404 ?
4. Où vivent l'hôte et le timeout ?

### Étape D : coder `ApiClient`

Tout ce qui est commun aux requêtes, écrit **une seule fois** : timeout, `SocketException`,
`http.ClientException`, `FormatException`, codes HTTP via `HttpStatus`.

### Étape E : `TokenManager`

Y déplacer la logique actuelle du token (le drapeau, la marge, le `finally`), en utilisant
`ApiClient` pour la requête. Une seule méthode publique : obtenir un token valide.

### Étape F : `Api42Service.fetchUser(login)`

1. Un token via `TokenManager`.
2. Un `GET` vers `/v2/users/<login>` via `ApiClient`, avec `Authorization: Bearer <token>`.
   L'URL avec `Uri(pathSegments: [...])`, pour que le login soit encodé proprement.
3. 404 → `UserNotFoundException(login)`.
4. Bonus : sur un 401, oublier le token, en redemander un, et réessayer **une seule fois**.

### Étape G : brancher la page

- Le service est créé **une fois** dans `main.dart` et transmis à `SearchPage` par son constructeur.
- Au clic : `fetchUser(login)` dans un `try` ; `on Api42Exception` avec un `switch` exhaustif ;
  un `catch` final de sécurité.
- Afficher `data['login']` et `data['email']` pour vérifier.

### Les tests

| Test | Attendu |
|------|---------|
| 3 recherches espacées | **une seule** demande de token |
| double clic au premier lancement | **une seule** demande de token |
| login inexistant | `UserNotFoundException` |
| mode avion | `NetworkException` |
| une lettre changée dans le `.env` | `AuthenticationException` |

---

## Exercice 9 : la page profil (plan validé le 09/12)

### Ce qu'on affiche

| Bloc | Contenu | Source | Dépend du cursus ? |
|---|---|---|---|
| En-tête | photo, nom, login | `image.versions.medium`, `displayname ?? login`, `login` | non |
| | cursus, grade, niveau + barre | `_selectedCursus.cursus.name`, `.grade`, `.level` | **oui** |
| Infos (≥ 4) | email, location, wallet, points de correction, téléphone | `email`, `location ?? 'Unavailable'`, `wallet`, `correctionPoint`, `phone` | non |
| Skills | nom, niveau, %, barre | `_selectedCursus.skills` + `wholeLevel` / `percentage` | **oui** |
| Projets | ✅/❌, nom, note | `projectsFor(cursusId)` (filtré, réussis d'abord) | **oui** |

### Décisions

- `ProfilePage` est **stateful** : un seul état, `_selectedCursus`, initialisé à
  `user.defaultCursus` dans `initState()`. L'en-tête (niveau) **et** les sections en dépendent,
  donc l'état vit dans leur parent commun (« remonter l'état »).
- `defaultCursus` : parmi les cursus `main`, le plus récent ; sinon le plus récent de tous ;
  `null` si aucun cursus (le compilateur ne peut pas garantir une liste non vide, et on ne
  sait pas si tous les comptes de l'API en ont un).
- Le kind `main` n'est pas unique : dans le catalogue, une Discovery Piscine est aussi `main`.
- Sélecteur `CursusSelector` (stateless) construit à partir de `user.cursusUsers` (jamais en dur),
  caché s'il n'y a qu'un cursus ; il prévient la page par un callback `onChanged`,
  c'est la page qui fait le `setState`.
- `displayedProjects` → `projectsFor(int cursusId)` : filtre sur le cursus choisi.
- Une seule page qui défile (`ListView`), juste une `AppBar`, pas de footer.
- Tous les widgets enfants sont stateless (sauf `ProfileAvatar`) et reçoivent le strict nécessaire.

### Les fichiers

```
lib/pages/profile_page.dart     Scaffold + AppBar + ListView, l'état _selectedCursus
lib/widgets/cursus_selector.dart SegmentedButton + callback onChanged
lib/widgets/profile_avatar.dart ✔ fait (FutureBuilder + cache dans le service)
lib/widgets/profile_header.dart photo + nom + login + niveau
lib/widgets/info_row.dart       icône + texte
lib/widgets/section_title.dart  « Skills », « Projects »
lib/widgets/skill_tile.dart     une ligne de skill
lib/widgets/project_tile.dart   une ligne de projet
```

### Les cas vides (à tester sur un compte « bizarre »)

pas de cursus (« No cursus », pas de sélecteur) · aucun skill · aucun projet · pas de photo · `displayname` absent · `phone == "hidden"`

### L'ordre

1. navigation : recherche → tap sur la carte → page (login en titre) → retour
2. `InfoRow` + les infos
3. `ProfileHeader` + niveau du cursus choisi
4. sélecteur de cursus (`setState`)
5. skills du cursus choisi
6. projets du cursus choisi
7. cas vides
8. session style : thème, espacements, hiérarchie, éventuellement onglets

### 📍 Où on en est (fin de session du 09/12, minuit)

Fait : navigation recherche → profil → retour ; `ProfileHeader` (photo avec token et cache,
nom, login, email, téléphone sauf `"hidden"`, niveau + barre) ; extension de niveau sur `double` ;
radar des skills avec `fl_chart` (forme invisible 20/0 pour fixer l'échelle).

Reste, dans l'ordre :
1. **Projets** : `ProjectTile` (✅/❌, nom, note), ratés compris, à partir de `displayedProjects`.
2. Infos manquantes : location (`?? 'Unavailable'`), wallet, points de correction.
3. Liste des skills avec niveau **et pourcentage** (le radar seul ne suffit pas pour le sujet).
4. Radar : pas de radar si moins de 3 skills ; `isMinValueAtCenter: true` ; commentaire sur l'astuce.
5. Cas vides : pas de cursus, pas de skills, pas de projets.
6. `Stack` de la barre : ordre (barre d'abord), `minHeight`, `alignment: Alignment.center`.
7. Permission `INTERNET` dans `android/app/src/main/AndroidManifest.xml` ; retirer `print("nouveau token")`.
8. Si le temps : sélecteur de cursus, passe de style (textTheme, espacements, taille de l'avatar).
