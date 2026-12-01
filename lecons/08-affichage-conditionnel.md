# 08 — L'affichage conditionnel

`build()` est rappelé à chaque `setState()`. Pour changer un widget selon une variable,
il suffit d'écrire du **Dart normal** dans `build()` qui choisit quoi afficher.

## Expression ou instruction : pourquoi pas de `if` partout

- **Une instruction** *fait* quelque chose : `if (...) { } else { }`, une boucle.
  Elle ne renvoie pas de valeur.
- **Une expression** *produit une valeur* : `3 + 4`, `Text('a')`, `x > 5 ? a : b`.

Un paramètre de widget (`child:`, `color:`...) attend **une valeur**, donc une expression :

```dart
child: if (_counter > 5) { Text('a') } else { Text('b') },   // ❌ impossible
```

D'où les outils ci-dessous.

## 1. L'opérateur ternaire `? :`

La version **expression** du `if/else` : `condition ? siVrai : siFaux`.

Changer une propriété :

```dart
Text(
  'Compteur : $_counter',
  style: TextStyle(color: _counter > 5 ? Colors.red : Colors.black),
),
```

Choisir entre deux widgets :

```dart
_isLoading ? CircularProgressIndicator() : Text('Résultat'),
```

## 2. Le `if` dans une liste `children: [ ]`

Autorisé spécialement par Dart pour Flutter. Sans accolades, un seul élément par branche :

```dart
children: [
  Text('Compteur : $_counter'),
  if (_counter >= 10) Text('Bravo !'),                       // présent ou absent
  if (_counter > 0) Text('Continue') else Text('Clique !'),  // avec else
],
```

Si la condition est fausse, l'élément **n'existe pas** dans la liste (pas d'espace vide).
Parfait pour un message d'erreur :

```dart
if (_errorMessage != null) Text(_errorMessage!),
```

## 3. Le `switch` en expression (Dart 3)

Pour plusieurs cas :

```dart
child: switch (_counter) {
  0 => Text('Pas encore cliqué'),
  < 10 => Text('Continue !'),
  _ => Text('Champion 🏆'),      // _ = tous les autres cas
},
```

## 4. De vrais `if/else` avant le `return`

`build()` est une fonction normale : avant le `return`, tu écris du Dart classique.

```dart
@override
Widget build(BuildContext context) {
  Widget message;
  if (_counter == 0) {
    message = Text('Pas encore cliqué');
  } else {
    message = Text('Continue !');
  }

  return Scaffold(
    body: Column(children: [message]),
  );
}
```

## 5. Une méthode `_buildXxx()` (le plus lisible)

```dart
Widget _buildMessage() {
  if (_counter == 0) {
    return Text('Pas encore cliqué');
  } else if (_counter < 10) {
    return Text('Continue !');
  } else {
    return Text('Champion 🏆');
  }
}
```

Puis dans l'arbre : `children: [ _buildMessage(), ... ]`.

Un appel de méthode est une expression : il va n'importe où dans l'arbre, et dedans tu
écris tous les `if/else` que tu veux. `build()` reste court. Pour le projet : une méthode
`_buildBody()` qui renvoie l'indicateur de chargement, l'erreur ou le résultat.

## Quand utiliser quoi

| Besoin | Outil |
|--------|-------|
| changer une couleur, un texte | ternaire sur la propriété |
| widget A **ou** widget B | ternaire, ou `switch` expression |
| widget présent **ou absent** | `if` dans `children: [ ]` |
| 3 cas ou plus, logique longue | méthode `Widget _buildXxx()` |
| préparer quelque chose avant | `if/else` classique avant le `return` |
