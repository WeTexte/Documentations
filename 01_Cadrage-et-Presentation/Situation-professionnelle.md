# Fiche de Situation Professionnelle

**Contexte du projet** : WeText est une plateforme de messagerie décentralisée permettant à des particuliers et PME de conserver la maîtrise physique de leurs échanges. L’architecture sépare l’identité centrale (Client Web) de l’hébergement des discussions (Serveur de messagerie), sans communication entre les deux serveurs après l’initialisation initiale du Nœud.

**Périmètre documenté** : Traitements côté Serveur Web liés à la gestion de compte et à la découverte/mémorisation des serveurs.

### Diagramme de cas d’utilisation

```mermaid
flowchart LR
    U["Utilisateur"]
    ADM["Administrateur"]

    subgraph SYS_WEB["Périmètre Client Web / Serveur Web"]
        UC_REG(["Créer un compte"])
        UC_LOG(["Se connecter"])
        UC_PROF(["Modifier son profil<br/>(pseudo, MDP, avatar)"])
        UC_DIR(["Consulter l'annuaire public"])
        UC_PRIV(["Ajouter un serveur privé"])
        UC_JOIN(["Rejoindre un serveur"])
        UC_LEAVE(["Quitter un serveur"])
        UC_VIEW(["Consulter un salon<br/>et ses messages"])
        UC_SEND(["Envoyer un message"])
        UC_EDIT(["Modifier / Supprimer<br/>son message"])

        UC_REG -.->|"&lt;&lt;include&gt;&gt;"| UC_LOG
        UC_PROF -.->|"&lt;&lt;include&gt;&gt;"| UC_LOG
        UC_JOIN -.->|"&lt;&lt;include&gt;&gt;"| UC_LOG
        UC_DIR -.->|"&lt;&lt;extend&gt;&gt;"| UC_JOIN
        UC_PRIV -.->|"&lt;&lt;extend&gt;&gt;"| UC_JOIN
        UC_LEAVE -.->|"&lt;&lt;extend&gt;&gt;"| UC_JOIN
        UC_VIEW -.->|"&lt;&lt;include&gt;&gt;"| UC_JOIN
        UC_SEND -.->|"&lt;&lt;extend&gt;&gt;"| UC_VIEW
        UC_EDIT -.->|"&lt;&lt;extend&gt;&gt;"| UC_VIEW
    end

    subgraph SYS_NODE["Périmètre Serveur de messagerie (TUI)"]
        UC_INIT(["Initialiser et déclarer<br/>le serveur"])
        UC_CONF(["Configurer le serveur<br/>(nom, icône)"])
        UC_CHAN(["Gérer les salons<br/>(créer, renommer, supprimer)"])
        UC_TAG(["Gérer les tags d'accès<br/>(salons & utilisateurs)"])
        UC_MOD(["Modérer le serveur"])
        UC_KICK(["Exclure un utilisateur"])
        UC_BAN(["Bannir un utilisateur"])
        UC_DELM(["Supprimer un message"])
        UC_LOGS(["Superviser les logs<br/>en direct"])

        UC_KICK -->|Généralisation| UC_MOD
        UC_BAN -->|Généralisation| UC_MOD
        UC_DELM -->|Généralisation| UC_MOD
        UC_TAG -.->|"&lt;&lt;extend&gt;&gt;"| UC_CHAN
    end

    U --- UC_REG
    U --- UC_LOG
    U --- UC_PROF
    U --- UC_JOIN

    ADM --- UC_INIT
    ADM --- UC_CONF
    ADM --- UC_CHAN
    ADM --- UC_MOD
    ADM --- UC_LOGS

```


## Traitement 1: crée un compte.

### 1. Objectif du traitement

Permettre aux utilisateurs de créer un compte sur le Serveur Web afin de disposer d’une identité globale unique utilisable ensuite pour s’authentifier et accéder aux serveurs de messagerie.

### 2. Schéma UML du traitement

```mermaid
sequenceDiagram
    autonumber
    actor U as Utilisateur
    participant CW as Client Web
    participant SW as Serveur Web
    participant DB as Base de donnée

    U->>CW: Saisit userName, pseudo et mot de passe
    CW->>SW: POST /api/v1/auth/register {userName, pseudo, password}
    SW->>SW: Valide la présence et le format des champs

    alt Données invalides ou manquantes
        SW-->>CW: 400 Bad Request {status: 400, message}
        CW-->>U: Affiche l'erreur de validation
    else Données valides
        SW->>DB: SELECT userName existant (unicité)
        DB-->>SW: Résultat de la recherche

        alt userName déjà utilisé
            SW-->>CW: 409 Conflict {status: 409, message}
            CW-->>U: Indique que l'identifiant est indisponible
        else userName disponible
            SW->>SW: Génère uuid et hache le mot de passe (bcrypt)
            SW->>DB: INSERT nouvel utilisateur (avatar par défaut)
            DB-->>SW: Confirmation d'insertion
            SW-->>CW: 201 Created {uuid, userName, pseudo, profilePicturePath}
            CW-->>U: Confirme la création (redirection vers la connexion)
        end
    end
```
 
### 3. Tables impactées

![BDD](<Capture d’écran 2026-12-18 à 13.26.59.png>)

### 4. Requêtes SQL effectuées

```sql
-- 1. Vérifier l'unicité de l'identifiant de connexion (gestion de l'erreur 409)
SELECT uuid
FROM `USER`
WHERE userName = :userName
LIMIT 1;

-- 2. Insérer le nouveau compte (le mot de passe est préalablement haché)
INSERT INTO `USER` (uuid, userName, pseudo, password, profilePicturePath)
VALUES (:uuid, :userName, :pseudo, :passwordHash, '/uploads/avatars/default.png');
```

## Traitement 2: lister les serveur.

### 1. Objectif du traitement

Permettre à un utilisateur authentifié de récupérer l’annuaire des serveurs publics ainsi que les identifiants des serveurs publics et les coordonnées des serveurs privés sauvegardés sur son compte.

### 2. Schéma UML du traitement

```mermaid
sequenceDiagram
    autonumber
    actor U as Utilisateur
    participant CW as Client Web
    participant SW as Serveur Web
    participant DB as Base de donnée

    U->>CW: Ouvre l'application / l'annuaire des serveurs
    CW->>SW: POST /api/v1/servers/list {} (Cookie: jwt)
    SW->>SW: Vérifie signature RS256 et expiration (exp) du JWT

    alt Jeton absent, invalide ou expiré
        SW-->>CW: 401 Unauthorized {status: 401, message}
        CW-->>U: Redirige vers l'écran de connexion
    else Jeton valide (extrait uuid)
        SW->>DB: SELECT serveurs publics JOIN catégories
        DB-->>SW: Liste publicServers
        SW->>DB: SELECT IDs des serveurs publics sauvegardés (uuid)
        DB-->>SW: Liste savedPublicServerIds
        SW->>DB: SELECT serveurs privés sauvegardés (uuid)
        DB-->>SW: Liste savedPrivateServers
        SW-->>CW: 200 OK {publicServers, savedPublicServerIds, savedPrivateServers}
        CW-->>U: Affiche l'annuaire filtrable et les serveurs sauvegardés
    end
```

### 3. Tables impactées

![BDD](<Capture d’écran 2026-12-18 à 13.27.14.png>)

### 4. Requêtes SQL effectuées

```sql
-- 1. Récupérer l'annuaire complet des serveurs publics avec leur catégorie
SELECT
    ps.id,
    ps.name,
    ps.description,
    ps.ip,
    ps.port,
    ps.profilePicturePath,
    sc.id AS category_id,
    sc.name AS category_name
FROM PUBLIC_SERVER AS ps
INNER JOIN SERVER_CATEGORY AS sc
    ON ps.categoryId = sc.id;

-- 2. Récupérer les identifiants des serveurs publics sauvegardés par l'utilisateur connecté
SELECT
    sps.publicServerId
FROM SAVED_PUBLIC_SERVER AS sps
WHERE sps.userUuid = :userUuid;

-- 3. Récupérer les serveurs privés sauvegardés par l'utilisateur connecté
SELECT
    pr.id,
    pr.ip,
    pr.port
FROM PRIVATE_SERVER AS pr
INNER JOIN SAVED_PRIVATE_SERVER AS spr
    ON pr.id = spr.privateServerId
WHERE spr.userUuid = :userUuid;
```

## Traitement 3: ajouter un serveur privée.

### 1. Objectif du traitement

Permettre à un utilisateur authentifié d’enregistrer manuellement un serveur de messagerie non référencé dans l’annuaire public à partir de son couple, et de l’associer à son compte afin de le retrouver lors de ses connexions ultérieures.

### 2. Schéma UML du traitement

```mermaid
sequenceDiagram
    autonumber
    actor U as Utilisateur
    participant CW as Client Web
    participant SW as Serveur Web
    participant DB as Base de donnée

    U->>CW: Saisit l'adresse IP et le port du serveur privé
    CW->>SW: POST /api/v1/servers/private/add* {ip, port} (Cookie: jwt)
    Note over CW,SW: *Route proposée (absente du DAT actuel)
    SW->>SW: Vérifie signature RS256 et expiration (exp) du JWT

    alt Jeton absent, invalide ou expiré
        SW-->>CW: 401 Unauthorized {status: 401, message}
        CW-->>U: Redirige vers l'écran de connexion
    else Jeton valide (extrait uuid)
        SW->>SW: Valide le format de ip et port (1 à 65535)

        alt Paramètres invalides
            SW-->>CW: 400 Bad Request {status: 400, message}
            CW-->>U: Affiche l'erreur de saisie
        else Paramètres valides
            SW->>DB: Début transaction + SELECT (ip, port) dans PRIVATE_SERVER
            alt Serveur privé inexistant
                SW->>DB: INSERT (ip, port) dans PRIVATE_SERVER
            end
            SW->>DB: Vérifie l'association dans SAVED_PRIVATE_SERVER
            alt Déjà sauvegardé par cet utilisateur
                SW->>DB: Fin transaction (aucune duplication)
                SW-->>CW: 409 Conflict {status: 409, message}
                CW-->>U: Informe que le serveur est déjà présent
            else Nouvelle association
                SW->>DB: INSERT (userUuid, privateServerId) dans SAVED_PRIVATE_SERVER
                SW->>DB: COMMIT
                SW-->>CW: 201 Created {id, ip, port}
                CW-->>U: Ajoute le serveur privé à la liste de l'utilisateur
            end
        end
    end
```

### 3. Tables impactées

![BDD](<Capture d’écran 2026-12-18 à 13.50.44.png>)

### 4. Requêtes SQL effectuées

```sql
-- 1. Vérifier si le couple (ip, port) existe déjà (éviter les doublons en base)
SELECT id, ip, port
FROM PRIVATE_SERVER
WHERE ip = :ip AND port = :port
LIMIT 1;

-- 2. Si absent, créer l'entrée dans PRIVATE_SERVER
INSERT INTO PRIVATE_SERVER (ip, port)
VALUES (:ip, :port);

-- 3. Vérifier si l'utilisateur a déjà sauvegardé ce serveur
SELECT 1
FROM SAVED_PRIVATE_SERVER
WHERE userUuid = :userUuid AND privateServerId = :privateServerId
LIMIT 1;

-- 4. Créer l'association utilisateur <-> serveur privé
INSERT INTO SAVED_PRIVATE_SERVER (userUuid, privateServerId)
VALUES (:userUuid, :privateServerId);
```
