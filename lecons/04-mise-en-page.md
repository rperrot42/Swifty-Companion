# 04 — La mise en page

## La règle d'or

> **Les contraintes descendent, les tailles remontent, le parent positionne.**

1. Le parent dit à l'enfant : « tu peux faire au maximum telle taille ».
2. L'enfant choisit sa taille dans ces limites et la renvoie.
   (Une `Column` prend toute la hauteur ; un `Text`, juste ce qu'il lui faut.)
3. Le parent place l'enfant. (`Center` au milieu ; `Padding` et le `body` du
   `Scaffold` en haut à gauche.)

Quand une mise en page ne fait pas ce que tu veux, pose-toi ces trois questions :
quelle place offre le parent ? quelle taille prend l'enfant ? où le parent le place-t-il ?

Et : **un widget de mise en page ne contrôle que ce qui se passe à l'intérieur de lui.**
Pour placer la `Column` elle-même, c'est à son parent d'agir. Pour placer les textes
dans la `Column`, c'est à la `Column` d'agir.

## `Column` : empiler verticalement

```dart
Column(
  mainAxisAlignment: MainAxisAlignment.center,
  crossAxisAlignment: CrossAxisAlignment.start,
  children: [
    Text('A'),
    Text('B'),
  ],
)
```

Une `Column` a **deux axes** :

| Axe | Direction (pour une `Column`) | Réglage | Valeurs |
|-----|-------------------------------|---------|---------|
| principal (*main*) | **vertical**, le sens où elle empile | `mainAxisAlignment` | `start`, `center`, `end`, `spaceEvenly`, `spaceBetween`... |
| secondaire (*cross*) | **horizontal**, perpendiculaire | `crossAxisAlignment` | `start` (gauche), `center` (défaut), `end`, `stretch` |

Une `Row` (aligner horizontalement) marche pareil, avec les axes **inversés**.

### La taille d'une `Column`

- **En hauteur** : elle prend **toute la hauteur** disponible, et empile ses enfants à
  partir du haut.
- **En largeur** : elle est seulement **aussi large que son enfant le plus large**.

D'où ce piège : dans le `body` d'un `Scaffold`, une `Column` sans rien autour apparaît
**en haut à gauche** (le `body` place son enfant en haut à gauche, et la `Column` est
étroite). Ses textes sont centrés **entre eux**, pas sur l'écran.

`mainAxisSize: MainAxisSize.min` : la `Column` ne prend que la hauteur de ses enfants.

## `Center` : centrer

`Center` prend tout l'espace et place son enfant **au milieu, dans les deux sens**.

Mais **on ne peut centrer que ce qui est plus petit que soi** (comme un meuble dans une
pièce : un meuble aussi haut que le plafond ne peut plus monter ni descendre).

| Enfant de `Center` | Sa taille | Effet |
|--------------------|-----------|-------|
| `Text` | petit dans les deux sens | centré en hauteur et en largeur |
| `Column` | étroite mais **toute la hauteur** | centrée en largeur seulement |

### Centrer une `Column` pour de vrai

Il faut régler les deux axes :

```dart
Center(                                          // horizontalement
  child: Column(
    mainAxisAlignment: MainAxisAlignment.center, // verticalement
    children: [...],
  ),
)
```

Autre solution : `Center` + `mainAxisSize: MainAxisSize.min` sur la `Column`.

## `Padding` : la marge

```dart
Padding(
  padding: EdgeInsets.all(16),
  child: ...,
)
```

| `EdgeInsets` | Effet |
|--------------|-------|
| `EdgeInsets.all(16)` | 16 px des quatre côtés |
| `EdgeInsets.symmetric(horizontal: 16)` | à gauche et à droite |
| `EdgeInsets.only(top: 8, left: 16)` | côté par côté |

Un `Padding` **ne centre rien** : il retire la marge puis place son enfant **en haut à gauche**.

## `SizedBox` : un espace vide

```dart
SizedBox(height: 8)   // dans une Column
SizedBox(width: 8)    // dans une Row
```

La façon standard d'espacer les éléments.

## Mise en page « fiche de profil »

```dart
Padding(
  padding: EdgeInsets.all(16),
  child: Column(
    crossAxisAlignment: CrossAxisAlignment.start,
    children: [
      Text('Login : rperrot'),
      SizedBox(height: 8),
      Text('Niveau : 7.42'),
    ],
  ),
)
```

- Le `Padding` (parent) place la `Column` en haut à gauche, avec une marge.
- `CrossAxisAlignment.start` aligne les textes à gauche **entre eux**.

Pour un bloc centré avec marge : `Padding` → `Center` → `Column`.
Chaque widget fait une seule chose ; on les emboîte pour combiner.

## Outils dans l'IDE

- **Option+Entrée** sur un widget : « Wrap with Padding », « Wrap with Center »,
  « Remove this widget »...
- Touche `p` dans le terminal de `flutter run` : **debug paint**, pour voir les cadres.
