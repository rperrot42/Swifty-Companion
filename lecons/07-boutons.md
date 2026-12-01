# 07 — Les boutons

Il n'y a pas un seul « bouton » : il y a **plusieurs widgets bouton**, qui fonctionnent
tous pareil et ne diffèrent que par l'apparence.

| Widget | Apparence | Usage |
|--------|-----------|-------|
| `ElevatedButton` | fond coloré, légère ombre | action principale (« Rechercher ») |
| `FilledButton` | fond plein, sans ombre | action principale, style moderne |
| `OutlinedButton` | un contour | action secondaire |
| `TextButton` | texte seul | action discrète (« Annuler ») |
| `IconButton` | une icône seule (`icon:` au lieu de `child:`) | petites actions |
| `FloatingActionButton` | rond, flottant en bas à droite | celui de l'app de démo |

## Les deux paramètres essentiels

```dart
ElevatedButton(
  onPressed: _incrementCounter,   // ① ce qui se passe au clic
  child: Text('+'),               // ② ce qui est affiché dedans
),
```

### ① `onPressed` : la fonction à appeler

Tu **donnes** la fonction au bouton ; c'est lui qui l'appellera au moment du clic.

- `onPressed: _incrementCounter` ✅ : donne la fonction.
- `onPressed: _incrementCounter()` ❌ : l'appelle **tout de suite** pendant `build()` et
  donne son résultat (rien) au bouton.

**`onPressed: null`** désactive le bouton (il devient gris). Utile pendant un chargement :

```dart
onPressed: _isLoading ? null : _search,
```

### ② `child` : le contenu

Un widget comme les autres : `Text`, `Icon`, ou une `Row` avec icône et texte.

## Fonction nommée ou fonction anonyme

```dart
onPressed: _incrementCounter,      // une fonction déjà écrite

onPressed: () {                     // une fonction anonyme, écrite sur place
  print('clic !');
},
```

`() { ... }` est une fonction sans nom et sans paramètre. Pratique pour une action
courte, comme la navigation vers une autre page.
