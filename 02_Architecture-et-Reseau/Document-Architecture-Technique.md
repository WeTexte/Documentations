# Document d'Architecture Technique — WeText

Ce document décrit l'architecture logicielle et les protocoles de communication du système **WeText**. Il s'articule en deux parties : une **vue d'ensemble accessible** présentant le fonctionnement global des échanges, suivie des **spécifications techniques détaillées** (formats cryptographiques, contrats d'API `HTTP POST`, flux temps réel `SSE` et gestion des erreurs).

---

## Partie 1 : Vue d'ensemble des communications

### 1.1 Le principe du découplage

L'architecture de **WeText** repose sur une séparation stricte entre **l'identité des utilisateurs** et **l'hébergement des discussions** :

* **Le Client Web (Vue.js)** est l'interface unique utilisée par l'utilisateur dans son navigateur.
* **Le Serveur Web (Node.js / Express)** joue le rôle de fournisseur d'identité (authentification) et d'annuaire central des serveurs.
* **Le Serveur de messagerie / Nœud (C# .NET)** est un serveur indépendant, auto-hébergé par un administrateur, qui gère les salons, les droits d'accès et les messages.

```mermaid
flowchart LR
    CW["Client Web<br/>(Navigateur / Vue.js)"]
    SW["Serveur Web<br/>(Node.js + MariaDB)"]
    SM["Serveur de messagerie<br/>(Nœud C# + SQLite)"]

    SW -.->|"1. Initialisation unique<br/>(Clé publique PEM + Annuaire optionnel)"| SM
    CW <-->|"2. Auth, Profil & Annuaire<br/>(HTTP POST + Cookie jwt)"| SW
    CW -->|"3. Actions & Historique<br/>(HTTP POST + Header Bearer)"| SM
    SM ==>|"4. Temps réel unidirectionnel<br/>(Flux SSE /event/)"| CW

```

### 1.2 Architecture globale et topologie des échanges

```mermaid
flowchart LR
    subgraph CLIENT["Poste utilisateur"]
        SPA["Client Web (SPA)<br/>Vue 3 + Vite 8<br/>(prod : distribué par le Serveur Web)"]
    end

    subgraph LXC_PROD["LXC Prod (172.16.112.254)"]
        API["Serveur Web<br/>Node.js 22 + Express 5<br/>port 8000"]
        DAEMON["Serveur de messagerie / Nœud<br/>C# / .NET 10<br/>port 7874<br/>socket Unix /tmp/wetext.sock"]
        TUI["TUI administrateur<br/>Terminal.Gui 2.6<br/>(console locale / SSH du Nœud)"]

        subgraph LOCAL["Persistance locale du Nœud"]
            SQLITE[("SQLite wetext.db<br/>journal WAL, FK activées<br/>dossier WETEXT_DATA_DIR")]
        end
    end

    subgraph LXC_DB["LXC DB (172.16.115.254)"]
        MARIADB[("MariaDB (production)<br/>port 3306")]
    end

    SPA -- "HTTP POST + Cookie jwt<br/>(auth, profil, annuaire)" --> API
    SPA -- "HTTP POST (Bearer) + flux SSE /event/?jwt=<br/>(salons, messages)" --> DAEMON
    API -- "SQL (Sequelize / dialecte mariadb)" --> MARIADB
    DAEMON -- "SQL (Microsoft.Data.Sqlite, fichier local)" --> SQLITE
    DAEMON -. "Uniquement à l'initialisation du Nœud :<br/>POST /api/v1/auth/public-key<br/>+ POST /api/v1/servers/register (optionnel)" .-> API
    TUI -- "flux UTF-8 ligne à ligne<br/>(socket Unix /tmp/wetext.sock)" --> DAEMON

```

#### Description du schéma

Ce diagramme présente l'ensemble des composants logiciels, leur hébergement en production sur l'infrastructure **Proxmox VE** du lycée et leurs canaux de communication :

* **Le poste utilisateur** exécute uniquement le **Client Web (SPA)** dans le navigateur.
* **Le conteneur `LXC Prod` (`172.16.112.254`)** héberge le **Serveur Web** (port `8000`) et une instance du **Serveur de messagerie** (port `7874`). L'interface d'administration **TUI** s'exécute localement sur cette machine et dialogue avec le démon C# via le socket Unix `/tmp/wetext.sock` (protocole texte UTF-8 ligne à ligne). Les données du Nœud sont persistées dans le fichier SQLite `wetext.db` (mode journal `WAL`, clés étrangères activées) situé dans le répertoire `WETEXT_DATA_DIR`.
* **Le conteneur `LXC DB` (`172.16.115.254`)** isole la base de données centrale **MariaDB** (port `3306`), interrogée exclusivement par le Serveur Web.

### 1.3 Les quatre grandes étapes de communication

1. **L'initialisation du Serveur de messagerie (une seule fois) :**
Lorsqu'un administrateur démarre un Nœud C# pour la première fois, celui-ci contacte le Serveur Web afin de récupérer une **clé publique**. Cette clé est enregistrée localement sur le serveur de messagerie. Si l'administrateur le souhaite, le Nœud s'enregistre également dans l'annuaire public du Serveur Web. Après cette étape, **le Serveur Web et le Serveur de messagerie ne communiquent plus jamais ensemble**.
2. **La connexion de l'utilisateur au Serveur Web :**
L'utilisateur s'inscrit ou se connecte depuis le Client Web. Le Serveur Web vérifie son mot de passe, génère un **jeton JWT signé** prouvant son identité, et le stocke dans un cookie nommé `jwt`. Il lui renvoie également la liste des serveurs publics et privés qu'il a enregistrés.
3. **Les actions de l'utilisateur sur un Serveur de messagerie :**
Lorsque l'utilisateur ouvre un serveur de messagerie, le Client Web lit le jeton `jwt` et le transmet dans chaque requête `HTTP POST` envoyée au Nœud. Grâce à la clé publique récupérée à l'étape 1, le Nœud vérifie mathématiquement que le jeton est authentique, sans avoir besoin d'interroger le Serveur Web.
4. **La réception des messages en direct (SSE) :**
Le Client Web ouvre un canal d'écoute permanent (**Server-Sent Events**). Dès qu'un événement survient sur le serveur (nouveau message, message modifié/supprimé, changement de salon ou d'utilisateur), le Nœud le pousse instantanément vers les clients connectés.

---

## Partie 2 : Spécifications techniques des communications

### 2.1 Gestion du JWT et des cookies

#### Architecture de transport du JWT (Mode hybride HTTP)

Les Nœuds de messagerie pouvant être auto-hébergés en HTTP brut (sans certificat TLS), les cookies cross-origin (`SameSite=None; Secure`) sont écartés au profit d'un transport explicite :

| Contexte de communication | Mécanisme de transport du jeton `jwt` |
| --- | --- |
| **Client Web ↔ Serveur Web** | Cookie standard `jwt=<token>; Path=/; SameSite=Lax` (sans drapeau `HttpOnly` afin d'être lisible par Vue.js). |
| **Client Web → Nœud (`HTTP POST`)** | En-tête HTTP : `Authorization: Bearer <token>` |
| **Client Web → Nœud (`SSE`)** | Paramètre d'URL à l'ouverture d'`EventSource` : `GET http://<ip>:<port>/event/?jwt=<token>` |

#### Cryptographie `RS256` et Payload du JWT

* **Algorithme de signature :** `RS256` (RSA avec SHA-256). Le Serveur Web détient la clé privée ; les Nœuds détiennent uniquement la clé publique au format **PEM (SPKI)** sauvegardée localement (`public_key.pem`).
* **Structure JSON exacte du Payload décodé :**

```json
{
  "uuid": "550e8400-e29b-41d4-a716-446655440000",
  "userName": "WeTextUser",
  "pseudo": "WeText",
  "profilePicturePath": "/uploads/avatars/550e8400.png",
  "exp": 1735689600
}

```

---

### 2.2 Format standardisé des erreurs

Toute requête échouée (sur le Serveur Web comme sur le Serveur de messagerie) retourne un code statut HTTP approprié accompagné d'un objet JSON uniforme :

```json
{
  "status": 403,
  "message": "Accès refusé : vous êtes banni de ce serveur."
}

```

| Code HTTP (`status`) | Signification applicative |
| --- | --- |
| `400` | Requête invalide (paramètres manquants, format d'image incorrect, `count` hors bornes). |
| `401` | Non authentifié (identifiants incorrects, jeton `jwt` absent, expiré ou signature `RS256` invalide). |
| `403` | Accès interdit (utilisateur banni `is_banned = true`, tag manquant pour le salon, tentative de modifier/supprimer le message d'un autre utilisateur). |
| `404` | Ressource introuvable (salon, message ou serveur inexistant). |
| `409` | Conflit (nom d'utilisateur `userName` déjà utilisé lors de l'inscription). |
| `500` | Erreur interne du serveur ou de la base de données. |

---

### 2.3 Contrats d'interface — Serveur Web (Node.js / Express)

Toutes les routes du Serveur Web utilisent exclusivement la méthode **`HTTP POST`**. Les routes protégées s'appuient sur le cookie `jwt` envoyé automatiquement par le navigateur.

*(Note : Les chemins d'URL ci-dessous formalisent en anglais les six points d'entrée fonctionnels du Serveur Web).*

#### 1. Inscription (`POST /api/v1/auth/register`)

Crée un nouveau compte utilisateur dans MariaDB avec hachage `bcrypt` du mot de passe.

* **Requête (`application/json`) :**

```json
{
  "userName": "WeTextUser",
  "pseudo": "WeText",
  "password": "MotDePasse"
}

```

* **Réponse (`201 Created`) :**

```json
{
  "uuid": "550e8400-e29b-41d4-a716-446655440000",
  "userName": "WeTextUser",
  "pseudo": "WeText",
  "profilePicturePath": "/uploads/avatars/default.png"
}

```

#### 2. Connexion (`POST /api/v1/auth/login`)

Authentifie l'utilisateur, dépose le cookie `jwt` (`Set-Cookie: jwt=...; Path=/; SameSite=Lax`) et retourne ses informations de profil.

* **Requête (`application/json`) :**

```json
{
  "userName": "WeTextUser",
  "password": "MotDePasse"
}

```

* **Réponse (`200 OK`) :**

```json
{
  "user": {
    "uuid": "550e8400-e29b-41d4-a716-446655440000",
    "userName": "WeTextUser",
    "pseudo": "WeText",
    "profilePicturePath": "/uploads/avatars/550e8400.png"
  }
}

```

#### 3. Modification du profil (`POST /api/v1/user/update-profile`)

Met à jour le pseudo, le mot de passe et/ou la photo de profil, puis réémet un cookie `jwt` actualisé.

* **Requête (`multipart/form-data`) :**
* `pseudo` *(string, optionnel)*
* `password` *(string, optionnel)*
* `profilePicture` *(file, optionnel)*


* **Réponse (`200 OK`) + `Set-Cookie: jwt=<nouveau_token>` :**

```json
{
  "uuid": "550e8400-e29b-41d4-a716-446655440000",
  "userName": "WeTextUser",
  "pseudo": "NewWeTextUser",
  "profilePicturePath": "/uploads/avatars/550e8400_v2.png"
}

```

#### 4. Récupération des serveurs (`POST /api/v1/servers/list`)

Retourne l'annuaire complet des serveurs publics (avec leur tag unique) ainsi que les serveurs publics et privés sauvegardés par l'utilisateur connecté.

* **Requête (`application/json`) :** `{}` *(authentifié via cookie `jwt`)*
* **Réponse (`200 OK`) :**

```json
{
  "publicServers": [
    {
      "id": 1,
      "name": "Serveur WeText",
      "description": "Le Serveur officiel de WeText",
      "ip": "172.16.198.254",
      "port": 7874,
      "profilePicturePath": "/uploads/servers/1.png",
      "category": {
        "id": 2,
        "name": "Community"
      }
    }
  ],
  "savedPublicServerIds": [1],
  "savedPrivateServers": [
    {
      "id": 14,
      "ip": "172.16.198.254",
      "port": 7874
    }
  ]
}

```

#### 5. Récupération de la clé publique (`POST /api/v1/auth/public-key`)

Endpoint public appelé une seule fois par un Serveur de messagerie lors de son premier démarrage.

* **Requête (`application/json`) :** `{}`
* **Réponse (`200 OK`) :**

```json
{
  "algorithm": "RS256",
  "publicKey": "-----BEGIN PUBLIC KEY-----\nMIIBIjANBgkqhkiG9w0BAQEFAAOCAQ8AMIIBCgKCAQEA...\n-----END PUBLIC KEY-----"
}

```

#### 6. Enregistrement d'un serveur public (`POST /api/v1/servers/register`)

Endpoint optionnel appelé par un Serveur de messagerie à son initialisation pour être référencé dans `PUBLIC_SERVER`.

* **Requête (`application/json`) :**

```json
{
  "name": "Serveur WeText",
  "description": "Le Serveur officiel de WeText",
  "ip": "172.16.198.254",
  "port": 7874,
  "profilePicturePath": "/uploads/servers/default.png",
  "categoryId": 3
}

```

* **Réponse (`201 Created`) :**

```json
{
  "id": 12,
  "name": "Serveur WeText",
  "categoryId": 3
}

```

---

### 2.4 Contrats d'interface — Serveur de messagerie / Nœud (C#)

Toutes les routes d'action du Nœud utilisent la méthode **`HTTP POST`** et exigent l'en-tête **`Authorization: Bearer <jwt>`**. À chaque requête, le Nœud vérifie la signature `RS256` via `public_key.pem`, la date d'expiration `exp`, et s'assure que `is_banned == false`.

#### 1. Chargement initial du serveur (`POST /api/v1/node/load`)

Point d'entrée appelé à l'ouverture d'un serveur dans le Client Web. Si l'utilisateur n'existe pas encore dans la base SQLite locale, le Nœud crée son entrée (`user_uuid`, `userName`, `pseudo`, `profilePicturePath`, `is_banned = false`) et notifie les autres clients via SSE (`update_user`). Retourne les infos du serveur, les membres, les salons autorisés par ses tags et les 50 derniers messages du salon par défaut.

* **Requête (`application/json`) :** `{}`
* **Réponse (`200 OK`) :**

```json
{
  "server": {
    "name": "Serveur WeText",
    "defaultChannelId": 1
  },
  "users": [
    {
      "user_uuid": "550e8400-e29b-41d4-a716-446655440000",
      "userName": "WeTextUser",
      "pseudo": "WeText",
      "profilePicturePath": "/uploads/avatars/550e8400.png"
    }
  ],
  "channels": [
    {
      "id": 1,
      "name": "General"
    },
    {
      "id": 2,
      "name": "Development"
    }
  ],
  "defaultChannelMessages": [
    {
      "id": 104,
      "channel_id": 1,
      "user_uuid": "550e8400-e29b-41d4-a716-446655440000",
      "content": "Sample message",
      "creation_date": "2026-12-04T11:30:00Z"
    }
  ]
}

```

#### 2. Récupération de l'historique des messages (`POST /api/v1/messages/history`)

Permet de charger les messages d'un salon par blocs (lors du changement de salon ou du défilement vers le haut).

* **Paramètres de requête (`application/json`) :**
* `channel_id` *(int, obligatoire)* : Identifiant du salon ciblé.
* `start` *(int | null, obligatoire)* : ID du message servant de curseur (`channel_message_id`). Si `null`, retourne les tout derniers messages envoyés. Si renseigné, retourne les messages antérieurs à cet ID.
* `count` *(int, obligatoire)* : Nombre de messages demandés (`min: 1`, `max: 100`, valeur nominale : `50`).



```json
{
  "channel_id": 1,
  "start": 104,
  "count": 50
}

```

* **Réponse (`200 OK`) :**

```json
{
  "channel_id": 1,
  "messages": [
    {
      "id": 103,
      "channel_id": 1,
      "user_uuid": "550e8400-e29b-41d4-a716-446655440000",
      "content": "Sample message",
      "creation_date": "2026-12-04T11:30:00Z"
    }
  ]
}

```

#### 3. Envoi d'un message (`POST /api/v1/messages/send`)

Valide que l'utilisateur possède le tag requis pour le salon, insère le message dans SQLite et déclenche un événement SSE `new_message`.

* **Requête (`application/json`) :**

```json
{
  "channel_id": 1,
  "content": "Sample message"
}

```

* **Réponse (`201 Created`) :**

```json
{
  "id": 105,
  "channel_id": 1,
  "user_uuid": "550e8400-e29b-41d4-a716-446655440000",
  "content": "Sample message",
  "creation_date": "2026-12-04T11:39:00Z"
}

```

#### 4. Modification d'un message (`POST /api/v1/messages/update`)

Met à jour le contenu d'un message uniquement si `message.user_uuid` correspond à l'`uuid` du JWT. Déclenche l'événement SSE `update_message`.

* **Requête (`application/json`) :**

```json
{
  "message_id": 105,
  "content": "Sample message 2"
}

```

* **Réponse (`200 OK`) :**

```json
{
  "id": 105,
  "channel_id": 1,
  "content": "Sample message 2"
}

```

#### 5. Suppression d'un message (`POST /api/v1/messages/delete`)

Supprime un message de la base SQLite uniquement si `message.user_uuid` correspond à l'`uuid` du JWT. Déclenche l'événement SSE `delete_message`.

* **Requête (`application/json`) :**

```json
{
  "message_id": 105
}

```

* **Réponse (`200 OK`) :**

```json
{
  "deleted": true,
  "message_id": 105,
  "channel_id": 1
}

```

---

### 2.5 Spécification du flux temps réel (SSE)

#### Connexion au flux

Le Client Web ouvre une connexion persistante via l'API native **`EventSource`** (qui effectue par spécification W3C une requête `HTTP GET`) sur la route `/event/` en passant le jeton en paramètre d'URL :

```javascript
const eventSource = new EventSource(`http://${server.ip}:${server.port}/event/?jwt=${jwtToken}`);
```

* **En-têtes de réponse du Nœud C# :**
* `Content-Type: text/event-stream`
* `Cache-Control: no-cache`
* `Connection: keep-alive`


* **Portée du flux :** Le flux est **global à l'instance**. Le Nœud filtre côté serveur et pousse uniquement les événements concernant les salons auxquels l'utilisateur a accès (via ses tags).

#### Catalogue des événements SSE poussés par le Nœud

```mermaid
sequenceDiagram
    participant CW as Client Web (EventSource)
    participant Node as Serveur de messagerie

    CW->>Node: GET /event/?jwt={token}
    Node-->>CW: 200 OK - text/event-stream

    Note over Node,CW: Flux unidirectionnel permanent
    Node--)CW: event: new_message
    Node--)CW: event: update_message
    Node--)CW: event: delete_message
    Node--)CW: event: update_channel - ajout / renommage / suppression
    Node--)CW: event: update_user - arrivée / départ / ban / tags
```

1. **`new_message`** — Déclenché lors de la réception d'un nouveau message dans un salon autorisé :

```text
event: new_message
data: {"id":105,"channel_id":1,"user_uuid":"550e8400-e29b-41d4-a716-446655440000","content":"Sample message","creation_date":"2026-12-04T11:39:00Z"}
```

2. **`update_message`** — Déclenché lorsqu'un utilisateur modifie son message :

```text
event: update_message
data: {"id":105,"channel_id":1,"content":"Sample message 2"}

```

3. **`delete_message`** — Déclenché lorsqu'un utilisateur ou l'administrateur TUI supprime un message :

```text
event: delete_message
data: {"id":105,"channel_id":1}

```

4. **`update_channel`** — Déclenché lors de la création, du renommage, de la suppression d'un salon ou d'un changement de droits (tags) :

```text
event: update_channel
data: {"action":"created","channel":{"id":3,"name":"NewChannel"}}
```

*(Valeurs de `action` : `"created"`, `"updated"`, `"deleted"`).*

5. **`update_user`** — Déclenché lors de l'arrivée d'un nouveau membre, de la mise à jour de son profil/tags, d'une exclusion ou d'un bannissement :

```text
event: update_user
data: {"action":"banned","user":{"user_uuid":"550e8400-e29b-41d4-a716-446655440000","userName":"WeTextUser","pseudo":"WeText","profilePicturePath":"/uploads/avatars/550e8400.png"}}
```

*(Valeurs de `action` : `"joined"`, `"updated"`, `"kicked"`, `"banned"`).*