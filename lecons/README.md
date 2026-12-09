# Leçons Flutter — Swifty Companion

Toutes les explications de nos échanges, rangées par thème.
Les exercices pratiques sont dans [`../EXERCICES.md`](../EXERCICES.md).

| # | Leçon | Tu y trouves |
|---|-------|--------------|
| 00 | [Le sujet](00-le-sujet.md) | ce que demande Swifty Companion, les contraintes, le bonus |
| 01 | [Installation et outils](01-installation-et-outils.md) | `flutter create`, SDK Dart, hot reload/restart, erreurs d'outils |
| 02 | [Les widgets et la structure](02-widgets-et-structure.md) | `MaterialApp`, `Scaffold`, `AppBar`, `Center`, `Text`, paramètres nommés |
| 03 | [Les conventions de code](03-conventions-de-code.md) | indentation, virgules finales, nommage, formateur |
| 04 | [La mise en page](04-mise-en-page.md) | `Column`, axes, `Center`, `Padding`, `SizedBox`, règle des contraintes |
| 05 | [Stateless, Stateful et State](05-stateless-stateful-state.md) | la paire widget/`State`, `extends`, `createState()`, ordre d'exécution |
| 06 | [setState et le rafraîchissement](06-setstate.md) | comment Flutter sait qu'il faut redessiner |
| 07 | [Les boutons](07-boutons.md) | les types de boutons, `onPressed`, fonctions anonymes |
| 08 | [L'affichage conditionnel](08-affichage-conditionnel.md) | ternaire, `if` dans les listes, `switch`, méthodes `_buildXxx()` |
| 09 | [Les controllers et le cycle de vie](09-controllers-et-cycle-de-vie.md) | `TextEditingController`, `initState()`, `dispose()`, `super`, `late` |
| 10 | [Lire et corriger les erreurs](10-erreurs-frequentes.md) | toutes les erreurs rencontrées et leur correction |
| 11 | [L'overflow et le défilement](11-overflow-et-defilement.md) | la bande rayée, lire les contraintes, `SingleChildScrollView` |
| 12 | [OAuth2 et l'API 42](12-oauth2-et-api-42.md) | token, client credentials flow, HTTP, codes d'erreur, sécurité |
| 13 | [Packages, async/await et HTTP en Dart](13-async-packages-http.md) | `pub add`, `Future`, `async`/`await`, `http`, JSON, `?` et `!`, organisation des fichiers |
| 14 | [Les exceptions](14-exceptions.md) | `throw`, `try`/`catch`/`finally`, `on`, qui lance et qui attrape, exceptions personnalisées |
| 15 | [L'architecture du service API](15-architecture-du-service.md) | `Api42Service` expliqué : réutilisation du token, nouvel essai sur 401, `_send`, `_checkStatus`, client injecté |
| 16 | [Les DTO et json_serializable](16-dto-et-json-serializable.md) | pas de getters en Dart, génération du JSON, structure réelle du profil 42, cursus, skills, projets |
