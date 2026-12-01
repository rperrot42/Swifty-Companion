# 09 — Les controllers et le cycle de vie

## Qu'est-ce qu'un controller ?

Un **objet qui permet de piloter un widget depuis ton code** : lire ce qu'il contient,
le modifier, réagir à ses changements. Une **télécommande** branchée sur le widget.

### Pourquoi on en a besoin

Les widgets sont recréés à chaque `build()` et ne gardent rien. On ne peut donc pas
demander au `TextField` « qu'est-ce qui a été tapé ? ». Il faut un objet **stable**,
rangé dans le `State`, qui garde le texte et fait le lien : le `TextEditingController`.

```
_SearchPageState
├── _controller  ←───────────────┐  vit dans le State, garde le texte
│                                │
└── build()                      │
      └── TextField(             │
            controller: _controller,   ← le champ est branché dessus
          )
```

### Ce qu'il permet

```dart
_controller.text            // lire        → 'rperrot'
_controller.text = 'abc';   // écrire dans le champ
_controller.clear();        // vider
```

### Où le mettre

C'est une **variable du `State`**, au même endroit que `_counter`.

| Où | Résultat |
|----|----------|
| dans `build()` | un nouveau controller vide à chaque rafraîchissement : texte perdu ❌ |
| dans le widget (`SearchPage`) | recréé à tout moment, champs `final` : même problème ❌ |
| dans le `State` | créé une fois, survit aux rafraîchissements ✅ |

> Tout ce qui doit survivre entre deux rafraîchissements va dans le `State`.

### Quelle valeur lui donner

Un controller n'est pas une valeur simple comme un `int` : c'est un **objet**, créé avec
son constructeur `TextEditingController()`.

```dart
// Façon 1 : déclaré vide, créé dans initState()
late final TextEditingController _controller;

// Façon 2 : créé directement (plus court, suffisant la plupart du temps)
final _controller = TextEditingController();

// Avec un texte de départ (pratique pendant le développement)
final _controller = TextEditingController(text: 'rperrot');
```

**`late`** : Dart exige normalement une valeur dès la déclaration. `late` dit :
« je promets de la remplir avant de m'en servir ».
La façon 1 sert quand la création dépend de quelque chose pas encore disponible à la
déclaration (par exemple `widget.xxx`).

### D'autres controllers

Même principe partout : `ScrollController` (défilement), `PageController` (carrousel),
`AnimationController` (animations). Créés une fois, branchés dans `build()`, libérés dans `dispose()`.

## Le cycle de vie du `State`

| Méthode | Quand Flutter l'appelle | Pour quoi faire |
|---------|-------------------------|-----------------|
| `initState()` | **une fois**, à la création du `State` | créer ce qui doit l'être |
| `build()` | **à chaque** rafraîchissement | construire l'écran |
| `dispose()` | **une fois**, quand la page disparaît | libérer les ressources |

```dart
@override
void initState() {
  super.initState();                     // EN PREMIER
  _controller = TextEditingController();
}

@override
void dispose() {
  _controller.dispose();
  super.dispose();                       // EN DERNIER
}
```

### Pourquoi `dispose()`

Le controller garde une liste de tous ceux qui l'écoutent (dont le `TextField`). Si la page
disparaît sans `dispose()`, il reste en mémoire pour rien : **fuite de mémoire**.

> Tout ce que tu crées, tu le libères dans `dispose()`.

## `super` : appeler la version du parent

- `this` = ta classe. `super` = la classe parente (`State`).
- En écrivant `@override void initState()`, tu **remplaces** la version du parent.
  Sans `super.initState()`, le code de Flutter qui s'y trouvait ne s'exécuterait plus.
- C'est un **contrat** : Flutter marque ces méthodes `@mustCallSuper`, et l'IDE t'avertit
  si tu oublies l'appel.

### Pourquoi l'ordre est inversé

Une maison :
- **Construire** (`initState`) : d'abord les fondations (le parent), puis les meubles (toi).
- **Démolir** (`dispose`) : d'abord tu sors les meubles (toi), puis on démolit (le parent).

Ton nettoyage doit s'exécuter pendant que le `State` existe encore entièrement.

### Et `build()` ?

Pas de `super.build()` : il n'y a pas de travail parent à préserver. La règle concerne
les méthodes de **cycle de vie** : `initState()`, `dispose()`, `didUpdateWidget()`...
