# 02 — Les widgets et la structure d'une app

## Tout est un widget

Un texte, un bouton, une marge, un écran entier : **tout est un widget**.
On construit l'interface en **emboîtant** des widgets les uns dans les autres,
comme des boîtes dans des boîtes. Cet emboîtement s'appelle **l'arbre de widgets**.

```
MaterialApp          ← l'application entière
└── Scaffold         ← un écran
    ├── appBar: AppBar     ← la barre du haut
    └── body: Center       ← le contenu, centré
              └── Text     ← le texte
```

## Les widgets de base

**`MaterialApp`** : la **racine** de l'app, une seule par application. Elle met en place
le thème (couleurs, polices), la navigation entre écrans et la langue.
Son paramètre `home:` indique **le premier écran** à afficher.
(« Material » = Material Design, le style de Google. Il existe `CupertinoApp` pour le
style iOS, mais `MaterialApp` marche très bien sur iPhone.)

**`Scaffold`** (« échafaudage ») : la **structure d'un écran**. Il fournit des
emplacements prévus d'avance : `appBar:` (barre du haut), `body:` (le contenu),
`floatingActionButton:` (bouton rond). Il pose aussi le fond blanc, le style de texte par
défaut, et gère le clavier. **Un `Scaffold` par écran.**

**`AppBar`** : la barre de titre. `title:` attend un **widget** (souvent un `Text`).
Sur un 2e écran, elle affiche automatiquement la flèche de retour.

**`Center`** : place son unique enfant au milieu de l'espace disponible.
Il ne dessine rien lui-même.

**`Text`** : affiche une chaîne de caractères.

> En résumé : **`MaterialApp` gère l'application, `Scaffold` construit une page.**

## Deux familles de widgets

- Ceux **qui affichent** quelque chose : `Text`, `Icon`, `Image`, les boutons.
- Ceux **qui organisent** les autres (invisibles) : `Center`, `Column`, `Padding`.

## `child` ou `children`

| Paramètre | Contient | Widgets |
|-----------|----------|---------|
| `child:` | **un seul** widget | `Center`, `Padding`, les boutons |
| `children:` | une **liste** `[ a, b, c ]` | `Column`, `Row` |

## Paramètres nommés et positionnels

Presque tous les paramètres des widgets sont **nommés** : le nom, deux-points, la valeur.

```dart
Padding(padding: EdgeInsets.all(8), child: Icon(Icons.star))
//      ^^^^^^^                     ^^^^^
//      nom                         nom
```

Sans le nom, Dart ne sait pas à quoi correspond la valeur et refuse de compiler.

Exception : le **texte** de `Text` est **positionnel** (pas de nom devant) :
`Text('Bonjour')`.

### Chaque paramètre appartient à un widget précis

`body:` est un paramètre de `Scaffold`. Si tu enlèves le `Scaffold`, `body:` n'existe plus :
`MaterialApp` ne connaît que `home:`, `theme:`, `title:`...

Pour voir les paramètres d'un widget : **Cmd+clic** sur son nom dans l'IDE,
ou la doc sur `api.flutter.dev`.

## Une classe ou un widget construit ?

- `Text` tout seul désigne **la classe** (le modèle).
- `Text('Hello')` **construit un widget** à partir de ce modèle.

Il faut toujours les parenthèses pour obtenir un widget.

## La méthode `build()`

Chaque widget décrit ce qu'il affiche dans sa méthode `build()`. Sa signature est **imposée** :

```dart
@override
Widget build(BuildContext context) {
  return ...;   // le widget à afficher
}
```

```
Widget        build      (BuildContext   context)
↑             ↑           ↑              ↑
ce qu'elle    son nom     le type du     le nom du
renvoie                   paramètre      paramètre
```

- `@override` : tu réécris une méthode héritée du parent (ici `StatelessWidget`).
- `BuildContext` indique au widget où il se trouve dans l'arbre (utile plus tard, par
  exemple pour naviguer). Ne le remplace pas par autre chose.
- N'oublie pas le **`return`**, sinon le widget est créé puis jeté.

## Ce que montrent les expériences de l'exercice 1

| Expérience | Résultat | Pourquoi |
|------------|----------|----------|
| changer le texte et sauvegarder | mise à jour instantanée | le hot reload injecte le code sans redémarrer |
| retirer `Center` | le texte va **en haut à gauche** | le `body` du `Scaffold` place son enfant en haut à gauche |
| retirer `Scaffold` (`home: Text(...)`) | fond **noir**, texte **rouge souligné de jaune**, plus d'`AppBar` | c'est le `Scaffold` qui fournit le fond, l'`AppBar` et le style de texte. Le soulignement jaune signale un texte sans style Material autour |

## Changer les couleurs de l'app

```dart
MaterialApp(
  theme: ThemeData(
    colorScheme: ColorScheme.fromSeed(seedColor: Colors.teal),
  ),
  home: ...,
)
```

Flutter génère toute une palette harmonieuse à partir d'une seule couleur.
