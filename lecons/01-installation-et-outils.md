# 01 — Installation et outils

## Créer un projet

```bash
flutter create mon_projet
```

Le nom doit être en **minuscules avec des underscores** (pas de tiret ni de majuscule).

Pour créer le projet **dans un dossier existant** (comme ce dépôt) :

```bash
flutter create --project-name swifty_companion --platforms ios,android .
```

- `--project-name` : nécessaire car `Swifty-Companion` n'est pas un nom de package Dart valide.
- `--platforms ios,android` : évite de générer les dossiers web et desktop.
- `.` : le dossier courant.

## Ce que `flutter create` génère

| Dossier / fichier | Rôle |
|-------------------|------|
| `lib/` | **ton code Dart**, c'est là que tu travailles. Point d'entrée : `lib/main.dart` |
| `pubspec.yaml` | configuration du projet et liste des dépendances (comme un `package.json`) |
| `android/`, `ios/` | les projets natifs qui enveloppent l'app. On y touche rarement |
| `test/` | les tests |
| `build/`, `.dart_tool/` | fichiers générés, déjà ignorés par git |

## Le SDK Dart

Le SDK Dart est **livré avec Flutter**, rien à installer à part. Il se trouve dans :

```
<dossier de flutter>/bin/cache/dart-sdk
```

Pour retrouver le dossier de Flutter : `which flutter`.
Ici : `/Users/raphaelperrot/development/flutter`.

Pour voir les versions :

```bash
flutter --version
```

Si l'IDE demande un chemin, donne-lui celui du **SDK Flutter** (Settings → Languages &
Frameworks → Flutter) : il trouvera Dart tout seul.

## Lancer l'app

```bash
flutter run          # lance sur l'appareil connecté
flutter devices      # liste les appareils disponibles
flutter doctor       # indique ce qui manque (simulateur, émulateur, Xcode...)
open -a Simulator    # ouvre le simulateur iOS sur le Mac
```

## Pendant que l'app tourne

| Touche | Action |
|--------|--------|
| `r` | **hot reload** : injecte le nouveau code, **garde l'état** (les variables). Instantané |
| `R` | **hot restart** : relance l'app de zéro, **remet les variables à leur valeur de départ**. 1 à 2 s |
| `p` | **debug paint** : dessine le cadre de chaque widget (très utile pour la mise en page) |
| `q` | quitter |

Dans l'IDE, sauvegarder déclenche le hot reload.

### Ce que le hot reload ne refait PAS

Le hot reload met à jour le code, mais **ne réexécute pas** :
- **`main()`** : les objets créés au démarrage (le service, le client, le `TokenManager`)
  restent ceux de l'ancienne version ;
- **`initState()`** des pages déjà affichées ;
- les valeurs de départ des variables déjà créées.

Après un changement dans `main()`, dans l'injection de dépendances ou dans un
`initState()` : **hot restart** (`R`), ou Stop puis Run.

Symptôme typique : on a modifié `main()`, on clique, et **rien ne se passe**, sans aucune
erreur.

### Quand le hot reload est refusé

Après un changement de **structure** (ajouter un constructeur `const`, transformer un
widget Stateless en Stateful...), Flutter peut refuser le hot reload :

```
Hot reload was rejected: ... Try performing a hot restart instead.
```

→ Fais un hot restart (`R`).

### Quand le hot restart échoue aussi

```
hot restart failed to complete: _flutter.runInView: (-32000) Could not run configuration in engine.
```

Ce n'est **pas ton code** : la trace ne mentionne que des outils Flutter (`flutter_tools`,
`vm_service`). La connexion de débogage entre le Mac et l'iPhone s'est cassée.

1. Arrête complètement : bouton **Stop** dans l'IDE, ou `q` dans le terminal.
2. Relance : **Run**, ou `flutter run`.
3. Si ça revient souvent : branche l'iPhone **avec un câble** (le sans-fil est moins stable).
4. Si ça persiste : `flutter clean`, puis `flutter pub get`, puis `flutter run`.

Astuce : pour les exercices, le **simulateur iOS** est souvent plus rapide et plus fiable.
Garde l'iPhone pour vérifier le rendu réel.

## Vérifier et formater le code

```bash
dart analyze lib     # liste les erreurs, avertissements et suggestions
dart format lib      # met le code en forme selon la convention officielle
```

Dans l'IDE : **Cmd+Option+L** pour formater le fichier ouvert. Active aussi
« Format code on save » (Settings → Languages & Frameworks → Flutter).
