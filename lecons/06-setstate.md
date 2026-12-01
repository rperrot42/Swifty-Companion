# 06 — `setState()` et le rafraîchissement

## `setState()` ne crée pas de variable

Ce sont deux choses séparées :

1. **La variable** : c'est toi qui la déclares, une fois, dans le `State`. Elle garde la donnée.
2. **`setState()`** : ne stocke rien. Il **prévient Flutter** que la donnée a changé et
   qu'il faut redessiner.

```dart
class _HomePageState extends State<HomePage> {
  int _counter = 0;              // ① la variable, déclarée une fois

  void _incrementCounter() {
    setState(() {                // ② « Flutter, je modifie quelque chose… »
      _counter++;                //    la modification elle-même
    });                          //    « …redessine l'écran »
  }

  @override
  Widget build(BuildContext context) {
    return Text('$_counter');    // ③ build() relit la variable
  }
}
```

## Comment Flutter sait qu'il faut rafraîchir

**Il ne le sait pas tout seul : c'est toi qui le lui dis.** Flutter ne surveille ni les clics,
ni les variables.

```
1. Tu appuies sur le bouton
2. Le bouton appelle la fonction que tu lui as donnée : _incrementCounter
3. _incrementCounter appelle setState()
4. setState() exécute _counter++, puis pose une étiquette « à redessiner » sur la page
5. Juste avant d'afficher l'image suivante, Flutter regarde les étiquettes
6. Il rappelle build() → nouveau Text avec la nouvelle valeur
```

Le bouton ne connaît pas la page, la page ne connaît pas le bouton. **Le seul lien, c'est
ta fonction qui appelle `setState()`.**

L'effet est instantané car l'écran se redessine jusqu'à 120 fois par seconde (iPhone 15 Pro).

## Sans `setState()`

```dart
void _incrementCounter() {
  _counter++;          // la variable change en mémoire…
  print(_counter);     // …le terminal affiche 1, 2, 3…
}                      // …mais l'écran reste figé : build() n'est jamais rappelé
```

Personne ne pose l'étiquette « à redessiner », donc l'écran garde l'ancienne valeur.

## Pourquoi on a besoin d'un `State`

`build()` est comme **une photo** de la page à un instant donné. Pour changer l'affichage,
Flutter prend une nouvelle photo (rappelle `build()`). Entre deux photos, il faut ranger
la valeur quelque part, sinon chaque photo repartirait de zéro. Cet endroit, c'est le `State`.

> Le `State` répond à la question : « qu'est-ce que la page doit retenir entre deux rafraîchissements ? »

Pour le projet :

| Ce que la page retient | Pourquoi |
|------------------------|----------|
| le login tapé | sinon il s'effacerait |
| « chargement en cours » oui/non | afficher un indicateur pendant l'appel à l'API |
| un message d'erreur | afficher « login introuvable » |

Chacune est une variable du `State`, modifiée avec `setState()`.

## Hot reload, hot restart et l'état

| | Hot reload (`r`) | Hot restart (`R`) |
|---|------------------|-------------------|
| variables du `State` | **conservées** (le compteur reste à 5) | **remises à zéro** |
