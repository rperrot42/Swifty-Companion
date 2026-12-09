# 16 — Les DTO (modèles) et `json_serializable`

## Pourquoi pas de getters en Dart

En Java, on écrit des getters parce qu'un champ public peut être modifié par n'importe qui,
et parce que passer plus tard de `user.login` à `user.getLogin()` casse tous les appels.

En Dart, aucun de ces deux problèmes :

1. **Un champ `final` ne peut pas être modifié** : public en lecture, impossible à écrire.
2. **Chaque champ a déjà un getter implicite.** `user.login` appelle ce getter. Si un jour
   il faut de la logique, on écrit un vrai getter, et **aucun appel ne change** :
   ```dart
   String get login => _login.toLowerCase();
   ```

> En Dart, **un champ `final` public, c'est le getter.** Pas de `getLogin()`.

On n'écrit de getter que pour une valeur **calculée** :

```dart
int get wholeLevel => level.floor();
```

L'équivalent de Lombok au sens large (`equals`, `hashCode`, `toString`, `copyWith`) est le
package `freezed`. Pour des DTO en lecture seule, `json_serializable` suffit.

## Pourquoi générer le code JSON

Flutter n'a pas de réflexion (`dart:mirrors` est désactivé) : pas de Jackson possible.
L'écosystème Dart **génère** le code de conversion à la compilation, à partir d'annotations.

### Installation

```bash
flutter pub add json_annotation dev:json_serializable dev:build_runner
```

| Package | Rôle | Section |
|---------|------|---------|
| `json_annotation` | les annotations (`@JsonSerializable`, `@JsonKey`) | `dependencies` |
| `json_serializable` | le générateur | `dev_dependencies` |
| `build_runner` | l'outil qui lance les générateurs | `dev_dependencies` |

`dev:` = outil de développement, jamais embarqué dans l'app (comme le scope `provided` de Maven).

### Un modèle

```dart
import 'package:json_annotation/json_annotation.dart';

part 'skill_dto.dart';                      // le fichier qui sera généré

@JsonSerializable(
  fieldRename: FieldRename.snake,             // finalMark ↔ final_mark, automatiquement
  createToJson: false,                        // on ne fait que lire le JSON
  checked: true,                              // erreurs claires (voir plus bas)
)
class SkillDto {
  const SkillDto({required this.name, required this.level});

  final String name;
  final double level;                         // 7 ou 7.42 dans le JSON : converti en double

  factory SkillDto.fromJson(Map<String, dynamic> json) => _$SkillDtoFromJson(json);
}
```

### Générer

```bash
dart run build_runner build   # une fois
dart run build_runner watch   # en continu, à chaque sauvegarde
```

Les fichiers `.g.dart` sont **commités** : le correcteur pourra lancer l'app sans `build_runner`.

### Les annotations utiles

| Besoin | Écriture |
|--------|----------|
| un nom JSON impossible à deviner (`"validated?"`) | `@JsonKey(name: 'validated?') final bool? validated;` |
| un champ qui peut être absent ou `null` | le type avec `?` : `final String? location;` |
| une liste d'objets | `final List<SkillDto> skills;` (le générateur appelle `SkillDto.fromJson` pour chacun) |
| un objet imbriqué | `final ProjectDto project;` (idem) |

> ⚠️ Un champ **non nullable** qui arrive à `null` fait échouer toute la conversion.
> Au moindre doute, mettre `?`.

## La structure réelle du JSON de `/v2/users/:login`

(Observée sur un vrai profil : noms et types, sans les valeurs.)

### La racine

| Champ JSON | Type | Remarque |
|------------|------|----------|
| `login`, `email`, `displayname` | `String` | |
| `phone` | `String` | peut être masqué (« hidden ») selon les réglages de confidentialité |
| `location` | **`null`** si l'étudiant n'est pas connecté sur un poste | → `String?` |
| `wallet`, `correction_point` | `int` | |
| `image` | objet | `link` + `versions` (`large`, `medium`, `small`, `micro`) |
| `cursus_users` | **liste** | un élément **par cursus** |
| `projects_users` | **liste** | tous les projets, tous cursus confondus |
| `staff?`, `alumni?`, `active?` | `bool` | noms avec `?` → `@JsonKey` |

`image.link` et ses versions peuvent être `null` pour un compte sans photo : prévoir `?` et
une image de remplacement.

> ⚠️ **Les photos exigent le token** (constaté le 09/12/2026) : une requête sur
> `cdn.intra.42.fr` **sans** en-tête `Authorization: Bearer <token>` renvoie **403**, pour
> toutes les tailles et tous les étudiants. Avec le token : 200. `Image.network(url)` seul
> ne suffit donc pas : il faut télécharger l'image avec le token (via le service, puis
> `Image.memory`), ou passer les en-têtes à `Image.network(url, headers: ...)`.
>
> Dans Chrome, l'erreur apparaît comme `statusCode: 0` (blocage CORS du navigateur) :
> toujours tester sur un vrai appareil ou un simulateur.

### `cursus_users` : choisir le bon cursus

Un étudiant a souvent **deux** cursus :

| `cursus.slug` | `cursus.kind` | |
|---------------|---------------|---|
| `c-piscine` | `piscine` | la piscine |
| `42cursus` | `main` | le cursus principal |

Chaque élément contient `level` (`double`) et **ses propres** `skills`. Il faut donc choisir
**un** cursus à afficher : le cursus `main` s'il existe, sinon le dernier (cas d'un
étudiant qui n'a fait que la piscine).

Un skill : `{ id: int, name: String, level: double }`.

### `projects_users` : réussis, échoués, en cours

| Champ | Type | Signification |
|-------|------|---------------|
| `project.name` | `String` | le nom du projet (dans un objet imbriqué) |
| `status` | `String` | `finished`, `in_progress`, `searching_a_group`, `waiting_for_correction`… |
| `validated?` | `bool?` | `true` réussi, `false` échoué, **`null`** pas encore noté |
| `final_mark` | `int?` | `null` tant que le projet n'est pas noté |
| `cursus_ids` | `List<int>` | à quel(s) cursus appartient le projet |
| `project.parent_id` | `int?` | non `null` pour un **sous-projet** (une partie d'un projet plus grand) |

Le sujet demande les projets **terminés**, réussis **et** échoués :
- terminé = `status == 'finished'` ;
- réussi ou échoué = `validated?` (`true` / `false`).

Ce sont deux champs différents : un projet `in_progress` a `validated? == null`.

## Les valeurs calculées : des getters dans les DTO

```dart
// skill_dto.dart
int get wholeLevel => level.floor();                // 7.42 → 7
int get percentage => ...;                          // 7.42 → 42  (à écrire)

// UserDto
CursusUserDto? get mainCursus => ...;               // le cursus 'main', sinon le dernier
List<ProjectUserDto> get finishedProjects => ...;   // status == 'finished'
```

Ces getters **ne sont pas dans le JSON** : `json_serializable` les ignore (il ne lit que les
paramètres du constructeur).

## Les erreurs de conversion

Avec `checked: true`, un JSON invalide fait lancer une `CheckedFromJsonException` (du package
`json_annotation`), qui indique **le champ en cause**. C'est une `Exception`, pas une `Error` :
le service peut l'attraper et la traduire en exception métier :

```dart
try {
  return UserDto.fromJson(json);
} on CheckedFromJsonException catch (e) {
  throw InvalidResponseException.invalidFields([e.key ?? 'unknown']);
}
```

Ainsi, la page ne voit **que** des `Api42Exception`, comme pour le réseau.
