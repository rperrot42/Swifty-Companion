# 11 — L'overflow et le défilement

## La bande rayée jaune et noire

```
◢◤◢◤◢◤◢◤◢◤◢◤◢◤◢◤◢◤◢◤◢◤◢◤◢◤◢◤◢◤◢◤◢◤◢◤◢◤◢◤◢◤◢◤◢◤◢◤
A RenderFlex overflowed by 23 pixels on the bottom.
```

Ce n'est pas un plantage : l'app tourne toujours. Flutter te prévient que le contenu
**dépasse** de l'espace disponible. Le sujet exige un affichage correct sur toutes les
tailles d'écran : une bande rayée en soutenance est un défaut visible tout de suite.

## Lire le message

```
A RenderFlex overflowed by 23 pixels on the bottom.
The relevant error-causing widget was: Column ... lib/main.dart:54:16
constraints: BoxConstraints(0.0<=w<=820.0, 0.0<=h<=81.0)
```

| Morceau | Signification |
|---------|---------------|
| `RenderFlex` | le nom interne de ce qui affiche une `Column` ou une `Row` |
| `overflowed by 23 pixels on the bottom` | le contenu dépasse de 23 px vers le bas |
| `Column ... main.dart:54:16` | le widget fautif et sa ligne |
| `constraints: ... h<=81.0` | la place maximale que le parent lui donne : 81 px de haut |

## Pourquoi ça arrive

Une `Column` **ne défile pas** : elle affiche tous ses enfants dans la hauteur qu'on lui
donne. Si ça ne rentre pas, elle déborde.

Cas typique : **iPhone en paysage + clavier ouvert**. En paysage, l'écran est peu haut ;
il faut encore retirer l'`AppBar`, le clavier et les marges. Il ne restait que 81 px pour
un contenu de 104 px.

Le `Scaffold` réduit bien le `body` quand le clavier s'ouvre (le contenu n'est pas caché
dessous), mais si le contenu ne tient pas dans l'espace restant, c'est l'overflow.

## La correction : `SingleChildScrollView`

```dart
Scaffold(
  appBar: AppBar(title: Text('Swifty Companion')),
  body: SingleChildScrollView(
    padding: EdgeInsets.all(16),
    child: Column(
      children: [...],
    ),
  ),
)
```

### Pourquoi ça marche : les contraintes changent

| | Contrainte de hauteur donnée à la `Column` | Résultat |
|---|--------------------------------------------|----------|
| sans | `0 <= h <= 81` : « au maximum 81 px » | elle a besoin de 104 px → déborde de 23 px |
| avec `SingleChildScrollView` | `0 <= h <= ∞` : « prends ce qu'il te faut » | elle fait ses 104 px, rien ne dépasse |

Le `SingleChildScrollView` occupe les 81 px visibles et montre **une fenêtre** sur la
`Column`, qu'on fait défiler.

> Pour résoudre un overflow, on ne change pas la taille du contenu :
> on change la contrainte que le parent lui impose. (Les contraintes descendent.)

### Où placer la marge

| Placement | Au défilement |
|-----------|---------------|
| `Padding` → `SingleChildScrollView` | la marge reste fixe, le contenu est coupé à 16 px du bord |
| `SingleChildScrollView(padding: ...)` | la marge défile avec le contenu, qui glisse jusqu'au bord ✅ |

La deuxième est la plus naturelle, et économise un widget.

## ⚠️ Le piège de la hauteur infinie

Dans un `SingleChildScrollView`, la hauteur est **infinie**. Un widget qui veut « prendre
toute la hauteur disponible » ne sait plus quoi faire, et Flutter lève une erreur :

- une `ListView` directement dans la `Column` défilante ;
- un `Expanded` dans cette `Column`.

On verra comment gérer ça pour les listes de skills et de projets du profil
(`shrinkWrap`, ou une page entièrement construite en `ListView`).

## Tester l'affichage

- Tourne l'iPhone en **paysage**.
- Ouvre le **clavier**.
- Essaie un **petit écran** dans le simulateur (iPhone SE) et une **tablette**.
