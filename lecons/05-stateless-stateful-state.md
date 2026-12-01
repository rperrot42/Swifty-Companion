# 05 — Stateless, Stateful et State

## Le bon critère

La question à se poser : **« ce widget doit-il se souvenir de quelque chose qui change ? »**

- **`StatelessWidget`** : non. Ce qu'il affiche dépend uniquement de ce que son parent lui donne.
- **`StatefulWidget`** : oui. Il garde une donnée qui évolue (son **état**), et l'écran
  doit se mettre à jour quand elle change.

⚠️ Ce n'est **pas** « avec ou sans événement ». Un bouton qui fait un `print()` ou qui
ouvre une page réagit à un clic mais ne mémorise rien : il reste stateless.

| Widget | Type | Pourquoi |
|--------|------|----------|
| un titre, une icône | Stateless | rien ne change |
| un bouton « Retour » | Stateless | un événement, mais rien à mémoriser |
| un compteur | Stateful | le nombre change |
| la vue de recherche | Stateful | le controller du champ, l'état de chargement, l'erreur |
| une case à cocher | Stateful | elle se souvient si elle est cochée |

## `extends` : hériter d'une classe

`extends` = « ma classe est une version de cette classe-là ». Elle **hérite** de tout ce
que le parent sait faire ; tu n'ajoutes ou ne réécris que ce qui t'est propre.

```dart
class MyApp extends StatelessWidget { ... }
```

`StatelessWidget` est écrit par Flutter. En l'étendant, `MyApp` devient un widget
affichable, et tu n'as qu'à fournir `build()`. `@override` = « je réécris une méthode héritée ».

## La paire widget + `State`

Un `StatefulWidget` est **toujours deux classes** :

```dart
// 1. Le widget : l'étiquette. Recréé souvent, ne garde rien.
class SearchPage extends StatefulWidget {
  const SearchPage({super.key});

  @override
  State<SearchPage> createState() => _SearchPageState();
}

// 2. Le State : la pièce elle-même. Créé une fois, garde les données.
class _SearchPageState extends State<SearchPage> {
  int _counter = 0;                        // les variables

  @override
  Widget build(BuildContext context) {     // l'écran, qui lit les variables
    return Text('$_counter');
  }
}
```

| Classe | Contient |
|--------|----------|
| le widget (`SearchPage`) | le constructeur + `createState()`. **C'est tout.** |
| le `State` (`_SearchPageState`) | **les variables** + **`build()`** + `setState()` + `initState()`/`dispose()` |

### Pourquoi `build()` est dans le `State`

- Les variables doivent **survivre** aux rafraîchissements. Le widget est jeté et recréé par
  Flutter à tout moment (et ses champs sont `final`) ; le `State`, lui, reste en vie.
- `build()` doit **lire** ces variables pour les afficher : il est rangé **avec elles**.
- Pour un `StatelessWidget`, il n'y a pas de variables qui changent, donc `build()` reste
  dans le widget.

| | Le widget | Le `State` |
|---|-----------|------------|
| durée de vie | recréé à chaque `build()` du parent | créé une fois, garde ses données |
| contient | des valeurs fixes (`final`) passées par le parent | les variables qui changent |
| analogie | l'étiquette sur la porte / la fiche de commande | la pièce et ses meubles / le plat qui cuit |

### `createState()`

Sa signature est imposée :

```dart
@override
State<SearchPage> createState() => _SearchPageState();
```

- Elle renvoie un `State<SearchPage>`, **pas un `Widget`**.
- Elle ne prend **aucun** paramètre.
- Elle ne construit **pas** l'écran : son seul rôle est de dire « mon `State`, c'est celui-ci ».
- `=>` est un raccourci pour `{ return ...; }` quand la fonction tient en une expression.

### `State<SearchPage>`

Le `<SearchPage>` entre chevrons dit au `State` **à quel widget il appartient**.
Grâce à lui, `widget.xxx` donne accès aux valeurs du widget (ex. `widget.title`).

### Ce que le `State` hérite de Flutter

- `setState()` (tu ne l'écris jamais toi-même) ;
- la propriété `widget` ;
- `initState()` et `dispose()`, que tu peux réécrire.

### Le `_` devant `_SearchPageState`

La classe est **privée** : seul `createState()` a besoin de la créer.

## L'ordre d'exécution au lancement

```dart
void main() {
  runApp(const MyApp());                              // ①
}

class MyApp extends StatelessWidget {
  Widget build(BuildContext context) {                // ②
    return MaterialApp(home: SearchPage());           // ③
  }
}

class SearchPage extends StatefulWidget {
  State<SearchPage> createState() => _SearchPageState();   // ④
}

class _SearchPageState extends State<SearchPage> {
  int _counter = 0;                                   // ⑤
  Widget build(BuildContext context) { ... }          // ⑥
}
```

1. `main()` dit : « affiche `MyApp` ».
2. Flutter appelle le `build()` de `MyApp`.
3. `MyApp` répond : « je suis une `MaterialApp`, mon premier écran est `SearchPage` ».
4. `SearchPage` est Stateful : Flutter appelle `createState()` **une seule fois** et garde
   le `State` créé.
5. Les variables du `State` sont initialisées.
6. Flutter appelle le `build()` du `State` : l'écran apparaît.

Ensuite, à chaque `setState()`, Flutter **recommence seulement l'étape ⑥**.

Pour le voir : mets un `print('createState')` dans `createState()` et un
`print('build')` dans `build()`. Au lancement : les deux. À chaque clic : seulement `build`.

## `home:` est obligatoire, `MyHomePage` non

- `home:` est un **paramètre de `MaterialApp`** : imposé (ou un système de routes).
- Le nom de ta classe est **libre**. Pour le projet : `SearchPage` et `ProfilePage`.
- Séparer l'application (`MyApp`) de chaque écran (une classe par écran, chacune avec son
  `Scaffold`) devient indispensable dès qu'il y a plusieurs pages.
