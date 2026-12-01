# 12 — OAuth2 et l'API 42

## Le problème à résoudre

L'API 42 ne répond pas à n'importe qui. Pour chaque requête, elle veut savoir **qui
demande** et **s'il en a le droit**. On ne va pas envoyer l'UID et le SECRET à chaque
requête (trop risqué) : on les échange **une fois** contre un **token**.

## Qu'est-ce qu'un token ?

Un **jeton d'accès temporaire**. Pense à un **bracelet de festival** :

| Festival | API 42 |
|----------|--------|
| tu montres ta pièce d'identité **une fois** à l'entrée | tu envoies UID + SECRET **une fois** |
| on te donne un bracelet | l'API te donne un **token** |
| tu montres le bracelet à chaque stand | tu envoies le token à **chaque requête** |
| le bracelet expire à la fin de la journée | le token expire (en général au bout de 2 h) |

Si quelqu'un vole le bracelet, il n'a accès que quelques heures, et il ne peut pas en
fabriquer d'autres. Si quelqu'un vole le SECRET, il peut créer des tokens à volonté :
c'est pour ça que le SECRET est si protégé.

## OAuth2 : le protocole

OAuth2 est le **standard** qui définit comment obtenir et utiliser ces tokens.
Il propose plusieurs façons de faire, appelées **flows**. Les deux utiles ici :

| Flow | Qui s'authentifie | Quand l'utiliser |
|------|-------------------|------------------|
| **Client credentials** | **l'application** elle-même (UID + SECRET) | l'app lit des données publiques, sans agir au nom de quelqu'un |
| **Authorization code** | **l'utilisateur**, qui se connecte sur l'intra dans un navigateur | l'app agit au nom de l'utilisateur connecté |

Pour Swifty Companion, on utilise le **client credentials** : on cherche n'importe quel
étudiant, pas besoin que l'utilisateur se connecte. La Redirect URI ne sert donc pas.

## Le client credentials flow, étape par étape

### 1. Obtenir le token

```
POST https://api.intra.42.fr/oauth/token

grant_type=client_credentials
client_id=<ton UID>
client_secret=<ton SECRET>
```

Réponse (JSON) :

```json
{
  "access_token": "abc123...",
  "token_type": "bearer",
  "expires_in": 7200,
  "scope": "public",
  "created_at": 1764500000
}
```

| Champ | Signification |
|-------|---------------|
| `access_token` | **le token**, à envoyer à chaque requête |
| `token_type` | `bearer` = « celui qui le porte y a droit » |
| `expires_in` | durée de validité **en secondes** (7200 s = 2 h) |
| `created_at` | date de création (timestamp Unix, en secondes) |

### 2. Utiliser le token

Chaque requête porte le token dans un **en-tête HTTP** :

```
GET https://api.intra.42.fr/v2/users/rperrot
Authorization: Bearer abc123...
```

### 3. Le réutiliser

Le sujet l'exige : **« Do not create a token for each query »**.

```
1re recherche  → pas de token → on en demande un → on le garde → requête
2e recherche   → token valide → on le réutilise   → requête
...
au bout de 2 h → token expiré → on en redemande un (c'est le bonus)
```

Pour savoir s'il est expiré : `created_at + expires_in` donne l'heure d'expiration.
On peut aussi interroger `GET https://api.intra.42.fr/oauth/token/info`.

### 4. Pourquoi il n'y a pas de `refresh_token`

Avec le client credentials flow, l'API ne renvoie **jamais** de `refresh_token`, et
c'est voulu par le standard (RFC 6749, section 4.4.3).

- Un refresh token sert dans l'**authorization code flow** : il évite de redemander son
  mot de passe à **l'utilisateur** quand l'access token expire.
- En client credentials, il n'y a **aucun utilisateur**. L'app possède déjà l'UID et le
  SECRET, qui lui permettent d'obtenir un token quand elle veut. Un refresh token ferait
  double emploi.

**« Rafraîchir le token » (le bonus) = redemander un token** avec le même
`POST /oauth/token`. Deux façons de savoir quand, à combiner :

| Approche | Principe |
|----------|----------|
| **préventive** | avant chaque requête, si `created_at + expires_in` est proche (moins d'une minute), redemander un token d'abord |
| **réactive** | si l'API répond **401**, redemander un token et **refaire la requête une fois** |

La réactive est indispensable même avec la préventive : un token peut être invalidé avant
la date prévue (révocation, par exemple).

> Question classique en soutenance : « Où est ton refresh token ? »
> Réponse : « En client credentials, il n'y en a pas, par conception. Mon app redemande un
> token avec ses identifiants quand le sien expire ou est refusé (401). »

### Ce qu'on a observé avec `curl`

- Tant qu'un token est valide, l'API **renvoie le même** quand on en redemande un
  (avec un `expires_in` plus petit que 7200, puisqu'il a déjà servi un moment).
- La réponse contient aussi `secret_valid_until` : la date d'expiration **du SECRET**
  lui-même. Après cette date, plus aucun token ne peut être créé : il faut régénérer
  le secret sur la page de l'application de l'intra, puis mettre à jour le `.env`.
- Le token est une donnée **temporaire** : on le garde **en mémoire** (une variable),
  jamais dans le `.env` ni dans un fichier. Le `.env` ne contient que la configuration
  remplie à la main (UID, SECRET).

## HTTP en bref

| Notion | Signification |
|--------|---------------|
| **méthode** | `GET` = lire, `POST` = envoyer / créer |
| **URL** | l'adresse de la ressource (`/v2/users/rperrot`) |
| **en-tête** (*header*) | une information en plus (`Authorization: Bearer ...`) |
| **corps** (*body*) | les données envoyées (avec `POST`) |
| **code de statut** | le résultat, voir ci-dessous |

| Code | Signification | Pour le projet |
|------|---------------|----------------|
| `200` | OK | afficher le profil |
| `401` | non autorisé : token absent, invalide ou **expiré** | redemander un token |
| `404` | introuvable | « login introuvable » |
| `429` | trop de requêtes | l'API limite le nombre de requêtes par seconde |
| `5xx` | erreur du serveur 42 | message « réessaie plus tard » |
| pas de réponse | pas de réseau | message « pas de connexion » |

Le sujet exige de **gérer toutes les erreurs** : chaque ligne de ce tableau doit donner
un message clair dans l'app, jamais un crash.

## Ce que contient `/v2/users/:login`

(À vérifier toi-même dans la réponse, c'est l'exercice 6.)

| Ce que demande le sujet | Où chercher dans le JSON |
|-------------------------|--------------------------|
| login, email, wallet, points d'évaluation, localisation | à la racine (`login`, `email`, `wallet`, `correction_point`, `location`) |
| photo de profil | `image` (plusieurs tailles) |
| niveau et skills | `cursus_users` (un élément par cursus, avec `level` et `skills`) |
| projets, réussis et échoués | `projects_users` (avec `status`, `final_mark`, `validated?`) |

## Sécurité : à savoir pour la soutenance

- Le `.env` est **ignoré par git** : le SECRET n'est jamais sur le dépôt. ✅ exigé par le sujet.
- Mais dans une app mobile, le `.env` est **embarqué dans l'app** pour qu'elle puisse le
  lire. Quelqu'un qui décortique l'app installée pourrait le retrouver. Dans une vraie
  app en production, on mettrait un petit serveur entre l'app et l'API, qui seul connaît
  le SECRET. Pour ce projet, le `.env` suffit, mais **savoir expliquer cette limite**
  montre que tu as compris.
- Ne colle jamais le SECRET **ni un token** dans un chat, un ticket ou une capture d'écran.
