# 00 — Le sujet Swifty Companion

## En une phrase

Une application mobile qui **recherche un étudiant 42 par son login** et affiche son profil,
en récupérant les données via **l'API de l'intra 42**.

## Ce que l'app doit faire

1. **Vue 1 (recherche)** : un champ pour saisir un login et un bouton pour lancer la recherche.
2. **Vue 2 (profil)** : si le login existe, elle affiche :
   - la photo de profil ;
   - au moins 4 infos parmi login, email, mobile, niveau, localisation, wallet,
     points d'évaluation, etc. ;
   - les **skills**, avec leur niveau et leur pourcentage ;
   - les **projets terminés**, y compris ceux qui ont échoué.
3. **Retour** : on doit pouvoir revenir de la vue 2 à la vue 1.

## Les contraintes obligatoires

- **Gérer toutes les erreurs** : login introuvable, pas de réseau, etc. Jamais de crash ni d'écran vide.
- **Mise en page adaptative** : l'écran doit s'afficher correctement sur toutes les tailles d'écran.
- **OAuth2 de l'intra** : tu crées une application sur l'intra (Settings → API → Register a new app)
  pour obtenir un `client_id` et un `client_secret`, que tu échanges contre un **token**.
- **Un seul token réutilisé** : ne pas créer un token à chaque requête. On le stocke et
  on le réutilise tant qu'il est valide.
- **Secrets dans un `.env` ignoré par git.** Des identifiants poussés sur le dépôt =
  échec direct du projet. Ajoute `.env` au `.gitignore` **avant** le premier commit.
- **Dernière version de l'API 42** (la v2).

## Le bonus

Rafraîchir automatiquement le token quand il expire, sans que l'app cesse de fonctionner.
Il n'est évalué que si la partie obligatoire est **parfaite**.

## Les choix techniques

- Langage et framework libres ; on a choisi **Flutter** (Dart), qui couvre iOS et Android.
- Les bibliothèques sont autorisées, à condition de savoir **justifier chacune** en soutenance.
- L'évaluation est faite par des pairs : il faut comprendre et pouvoir expliquer tout son code,
  en particulier le flux OAuth2.

## La route vers le projet

1. Apprendre les bases de Flutter avec les exercices (en cours).
2. Créer l'application sur l'intra et le `.env`.
3. Obtenir et stocker le token.
4. Appeler `GET /v2/users/:login` (à vérifier dans la doc de l'API : la réponse contient
   normalement les skills dans `cursus_users` et les projets dans `projects_users`).
5. Construire la vue profil et la navigation entre les deux vues.
6. Gérer toutes les erreurs.
