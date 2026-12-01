# 03 — Les conventions de code Dart

## Indentation : 2 espaces

- **2 espaces** par niveau, **jamais de tabulation**. C'est la norme officielle de Dart.
- Quand tu ouvres `(` ou `[` et passes à la ligne, le contenu est décalé de 2 espaces.
- La fermeture revient **au niveau de la ligne qui l'a ouverte**.

```dart
body: Center(              ← ouvre au niveau 0
  child: Column(           ← +2 espaces, ouvre au niveau 1
    children: [            ← +2 espaces, ouvre au niveau 2
      Text('...'),         ← +2 espaces
    ],                     ← ferme au niveau 2
  ),                       ← ferme au niveau 1
),                         ← ferme au niveau 0
```

Chaque fermeture est **juste sous** ce qu'elle ferme : une parenthèse en trop ou
manquante saute aux yeux.

## Virgules finales

Une virgule après **chaque** paramètre et chaque élément de liste, **même le dernier** :

```dart
children: [
  Text('A'),
  Text('B'),   ← virgule même ici
],             ← et ici
```

- Ajouter un élément ne demande pas de toucher la ligne d'avant.
- Le formateur sait qu'il doit mettre un paramètre par ligne.
- Avec Dart 3.7 et plus, le formateur ajoute ou retire ces virgules lui-même.

Une ligne **courte** (moins de 80 caractères) peut rester sur une seule ligne :
`AppBar(title: Text('Swifty Companion'))`.

## Virgule ou point-virgule ?

- **Virgule `,`** : sépare des paramètres ou des éléments de liste.
- **Point-virgule `;`** : termine une **instruction** (`return ...;`, `_counter++;`).

## Ordre des paramètres

Les réglages d'abord (`mainAxisAlignment`, `padding`...), **`child` / `children` en dernier**.
On lit « comment le widget se comporte », puis « ce qu'il contient ».
(Règle d'analyse : `sort_child_properties_last`.)

## Nommage

| Quoi | Style | Exemple |
|------|-------|---------|
| Classes, widgets | `UpperCamelCase` | `MyApp`, `SearchPage`, `_SearchPageState` |
| Variables, paramètres, fonctions | `lowerCamelCase` | `body`, `userLogin`, `fetchUser()` |
| Fichiers | `snake_case.dart` | `search_page.dart` |
| Privé (visible dans ce fichier seulement) | commence par `_` | `_counter`, `_incrementCounter()` |

- **Dart est sensible à la casse** : `Body` ≠ `body`.
- Après le `_`, on garde la convention : `_HomePageState`, pas `_myHomePageState`.
- Mets un `_` à tout ce qui ne sert qu'à l'intérieur de la classe.
- Les noms de tes classes sont **libres** : `MyHomePage` n'est qu'un nom choisi par la démo.
  Préfère des noms qui disent ce que fait l'écran : `SearchPage`, `ProfilePage`.

## Guillemets

Dart accepte `"..."` et `'...'`. La convention est les **guillemets simples** : `Text('Hello')`.

## Insérer une variable dans un texte

```dart
'Compteur : $_counter'          // une variable
'Total : ${a + b}'              // une expression, entre accolades
```

Attention : `"counter '$_counter'"` affiche les apostrophes à l'écran (`counter '3'`).

## `@override`

À mettre **au-dessus de chaque méthode réécrite** : `build()`, `createState()`,
`initState()`, `dispose()`. **Jamais sur un constructeur** (un constructeur n'est pas hérité).
Sans lui, une faute de frappe (`biuld`) passerait inaperçue.

## Constructeur d'un widget

Chaque widget a cette ligne, par convention :

```dart
const SearchPage({super.key});
```

## Ne pas formater à la main

- **Cmd+Option+L** dans IntelliJ / Android Studio.
- `dart format lib` dans le terminal.
- Mieux : « Format code on save » dans les réglages Flutter de l'IDE.
- `dart analyze lib` pour voir les erreurs et les suggestions de style.
