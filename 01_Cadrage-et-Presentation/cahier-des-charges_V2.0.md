# Cahier des Charges et Architecture Technique — WeText



<!-- A AJOUTER + USER ADMIN-->
<!-- faire en sorte que caque channel sois une table.-->

## 1. Présentation et Vision du Projet

### 1.1 Contexte et objectifs

Face à la centralisation des plateformes de communication propriétaires, WeText répond à un double enjeu de **souveraineté numérique** et de **simplicité d'administration** :

* **Cible :** Particuliers soucieux de la confidentialité de leurs échanges et petites ou moyennes entreprises (PME) souhaitant déployer un outil de communication interne maîtrisé.
* **Principe directeur :** Séparer la gestion de l'identité utilisateur de l'hébergement des discussions. Chaque communauté ou organisation héberge son propre serveur de messagerie et conserve l'entière propriété physique de ses salons et de ses messages.

### 1.2 Architecture conceptuelle en trois briques

Le système repose sur trois composants distincts :

1. **Le Client Web :** Application exécutée dans le navigateur de l'utilisateur, offrant l'interface de gestion de compte, de découverte des serveurs et de messagerie.
2. **Le Serveur Web :** Point d'entrée central assurant la distribution du Client Web, la gestion des comptes utilisateurs, l'authentification et l'hébergement de l'annuaire des serveurs publics.
3. **Le Serveur de messagerie (ou Nœud) :** Instance décentralisée auto-hébergée, pilotée par un administrateur via une interface local. Il héberge localement les salons, les autorisations d'accès, les utilisateurs du serveur et l'historique des messages.

### 1.3 Acteurs du système

* **Utilisateur :** Interagit exclusivement avec le système depuis son navigateur web via le Client Web (création de compte, gestion de profil, navigation dans l'annuaire, connexion à des serveurs publics ou privés, échanges textuels).
* **Administrateur d'instance :** Déploie, configure et modère son propre Serveur de messagerie uniquement depuis une interface local du Nœud. Il n'existe pas de rôle d'administrateur global modérant les serveurs tiers à distance.

---

## 2. Périmètre du Projet

### 2.1 Fonctionnalités incluses (Périmètre actuel)

* **Gestion des identités et authentification (Serveur Web) :**
* Inscription, connexion et modification du profil utilisateur (pseudo, mot de passe chiffré, photo de profil).
* Émission de jeton d'authentification transmis et conservé via **cookie**.


* **Découverte et mémorisation des serveurs :**
* Consultation de l'annuaire des serveurs publics référencés, filtrables par un tag unique issu d'une liste prédéterminée.
* Ajout manuel d'un serveur privé (via adresse IP et port) et sauvegarde des serveurs rejoints pour les retrouver à chaque connexion.


* **Messagerie textuelle instantanée (Client Web ↔ Serveur de messagerie) :**
* Affichage de la liste des membres enregistrés sur le serveur de messagerie.
* Chargement des **50 derniers messages** à l'ouverture d'un salon, complété par un chargement paginé de l'historique par lots (ex. 50 messages par 50).
* Réception en temps réel des nouveaux messages via un flux STREAM.
* Envoi, modification et suppression de ses propres messages uniquement.


* **Administration et modération locale (Serveur de messagerie TUI) :**
* Initialisation du Nœud (récupération automatique de la clé publique JWT auprès du Serveur Web et déclaration optionnelle dans l'annuaire public).
* Personnalisation de l'instance (nom, description du serveur, paramètres réseau).
* Gestion des salons (création, renommage, suppression) et contrôle d'accès par **tags**.
* Modération locale (attribution de tags aux utilisateurs, exclusion temporaire, bannissement persistant, suppression globale de messages) et supervision via console de logs en direct.



### 2.2 Fonctionnalités exclues (Hors périmètre actuel)

* **Multimédia et fichiers :** Appels vocaux, visioconférence et transfert de pièces jointes dans les salons (seul l'envoi d'une image de profil est pris en charge).
* **Client mobile natif :** L'accès s'effectue uniquement via un navigateur web.
* **Indicateurs de présence avancés :** Affichage du statut en ligne/hors-ligne en temps réel et des indicateurs de frappe (« en train d'écrire »).
* **Recherche et cache local persistant :** Moteur de recherche dans les conversations et stockage local des messages côté navigateur (tout rechargement de page déclenche une nouvelle récupération des 50 derniers messages auprès du Nœud).
* **Chiffrement applicatif :** Chiffrement de bout en bout (E2EE) ou chiffrement au repos des bases de données (la sécurité des flux repose sur le protocole HTTPS).
* **Administration avancée :** Modération globale sur l'annuaire central, création dynamique de catégories publiques, génération de liens d'invitation et interface d'administration web. <!-- A AJOUTER + USER ADMIN-->

### 2.3 Matrice de répartition des responsabilités

| Domaine fonctionnel | Client Web | Serveur Web | Serveur de messagerie (Nœud) |
| --- | --- | --- | --- |
| **Compte & Profil** | Saisie et affichage | Stockage MariaDB, hachage `bcrypt`, émission JWT | Lecture des informations du JWT |
| **Annuaire & Serveurs** | Consultation et ajout IP/Port | Indexation des serveurs publics et favoris privés | Déclaration optionnelle à l'initialisation |
| **Salons & Messages** | Affichage, envoi, édition et suppression (ses messages) | *Aucune intervention* | Stockage SQLite, diffusion SSE, contrôle d'accès |
| **Administration & Modération** | *Aucune interface d'administration* | *Aucune modération globale* | Gestion TUI complète (salons, tags, kick, ban, logs) |

---

## 3. Architecture Technique et Déploiement

### 3.1 Stack technologique et protocoles

| Composant | Technologies et outils | Rôle technique |
| --- | --- | --- |
| **Client Web** | Vue.js, HTML5, CSS3, JavaScript | Application monopage (SPA) réactive exécutée côté navigateur. |
| **Serveur Web** | Node.js, Express.js, Sequelize, MariaDB, jsonwebtoken, bcrypt, Vitest, Jest, Docker | API d'authentification, signature JWT asymétrique, gestion de l'annuaire et distribution de la SPA. |
| **Serveur de messagerie** | C# (.NET), Interface TUI, SQLite | Démon autonome de messagerie, vérification locale des JWT, gestion des salons et flux temps réel. |
| **Protocoles réseau** | HTTPS, HTTP POST, SSE (Server-Sent Events), Cookies | Toutes les requêtes applicatives transitent en `HTTP POST` ; seul le push de nouveaux messages utilise `SSE`. |

### 3.2 Architecture logicielle et flux de communication

```mermaid
flowchart LR
    subgraph CW["Client Web (Navigateur)"]
        SPA["Application Monopage<br/>(Vue.js)"]
    end

    subgraph SW["Serveur Web (Central)"]
        API["API & Auth<br/>(Node.js / Express.js / Sequelize)"]
        MDB[("Base Centrale<br/>(MariaDB)")]
        API <-->|"SQL"| MDB
    end

    subgraph SM["Serveur de messagerie (Nœud auto-hébergé)"]
        DAEMON["Démon & Console TUI<br/>(C# .NET)"]
        SDB[("Base Locale<br/>(SQLite)")]
        DAEMON <-->|"SQL"| SDB
    end

    SPA -->|"1. HTTP POST (Auth, Profil, Annuaire)<br/>Cookies JWT"| API
    API -.->|"2. Clé publique JWT + Déclaration optionnelle<br/>(Uniquement à l'initialisation)"| DAEMON
    SPA -->|"3. HTTP POST (Messages, Historique, Salons)<br/>Cookies JWT"| DAEMON
    DAEMON ==>|"4. Flux SSE (Nouveaux messages en direct)"| SPA

```

#### Description et lecture du schéma

Ce diagramme illustre l'architecture logicielle logique de WeText et le découplage entre l'authentification centrale et l'hébergement des discussions :

1. **Échanges Client Web ↔ Serveur Web (`HTTP POST` / HTTPS) :** Le Client Web communique avec le Serveur Web pour l'inscription, la connexion, la mise à jour du profil et la récupération des listes de serveurs (publics et privés). Lors de la connexion, le Serveur Web génère un **JWT signé avec sa clé privée** et le dépose dans un **cookie**.
2. **Initialisation du Serveur de messagerie (`HTTP POST` / HTTPS) :** Lors de son premier démarrage, le Nœud C# interroge le Serveur Web afin de récupérer la **clé publique** permettant de vérifier l'authenticité des futurs JWT. De manière optionnelle, il transmet également ses coordonnées (nom, description, tag, IP, port) pour être référencé dans l'annuaire public. Une fois cette étape terminée, **aucune communication n'a plus lieu entre le Serveur Web et le Serveur de messagerie**.
3. **Échanges Client Web ↔ Serveur de messagerie (`HTTP POST` & `SSE`) :**
* Toutes les actions de l'utilisateur (rejoindre un serveur, charger les 50 derniers messages, demander un lot d'historique, envoyer/modifier/supprimer un message) s'effectuent via des requêtes `HTTP POST` embarquant automatiquement le cookie JWT. Le Nœud vérifie localement la signature du jeton grâce à sa clé publique.
* Dès qu'un nouveau message est validé et enregistré en base SQLite, le Serveur de messagerie le pousse instantanément vers les clients connectés via un flux unidirectionnel **Server-Sent Events (SSE)**.



---

### 3.3 Architecture de déploiement (Production et Développement)

```mermaid
flowchart TB
    CLIENT["Poste Utilisateur<br/>Navigateur Web (Client Web)"]

    subgraph INFRA["Infrastructure d'hébergement (Proxmox VE)"]
        subgraph LXC_PROD["LXC - Prod (172.16.112.254)"]
            PROD_WEB["Conteneur Serveur Web<br/>Node.js / Express / Vue.js<br/>Port : 8080"]
            PROD_MSG["Conteneur Serveur de messagerie<br/>Démon C# TUI + SQLite<br/>Port : 8081"]
        end

        subgraph LXC_DB["LXC - DB (172.16.115.254)"]
            PROD_MDB[("MariaDB (Production)<br/>Port : 3306")]
        end

        subgraph LXC_DEV["LXC - Dev (172.16.198.254)"]
            DEV_WEB["Docker : Serveur Web<br/>Port : 8080"]
            DEV_MSG["Docker : Serveur de messagerie<br/>Port : 8081"]
            DEV_DB[("Docker : MariaDB (Jeu de test)<br/>Port : 3306")]
            DEV_WEB <--> DEV_DB
        end
    end

    CLIENT -->|"HTTPS / POST (8080)"| PROD_WEB
    CLIENT <-->|"HTTPS / POST & SSE (8081)"| PROD_MSG
    PROD_WEB <-->|"SQL (3306)"| PROD_MDB

```

#### Description et lecture du schéma

Ce schéma distingue l'environnement de **production** de l'environnement de **développement** :

* **Environnement de Production :** Les services applicatifs sont isolés de la base de données centrale. Le conteneur `LXC - Prod (172.16.112.254)` exécute le **Serveur Web** (port `8080`) et une instance du **Serveur de messagerie** (port `8081`, embarquant son propre fichier SQLite). Le Serveur Web interroge la base **MariaDB** hébergée sur un conteneur dédié `LXC - DB (172.16.115.254)` via le port `3306`.
* **Environnement de Développement :** Le conteneur `LXC - Dev (172.16.198.254)` regroupe l'ensemble de la stack sous **Docker** (Serveur Web sur `8080`, Serveur de messagerie sur `8081` et base de données pré-remplie avec un jeu de données de test) afin de faciliter les tests d'intégration (Vitest / Jest) sans impacter la production.

---

## 4. Spécifications Fonctionnelles et Modélisation UML

### 4.1 Carte des fonctionnalités

![carte des fonctionnalites](assets/carte-fonctionnalites.png)

#### Description et lecture du schéma

Cette carte heuristique répartit l'intégralité du périmètre fonctionnel de WeText selon les deux interfaces d'interaction :

* **Côté Client Web :** L'utilisateur dispose de trois groupes de fonctionnalités centrés sur son identité (gestion de compte), son réseau de communautés (annuaire public, serveurs privés) et sa participation aux discussions (gestion stricte de ses propres messages).
* **Côté Serveur de messagerie :** L'administrateur pilote son instance en ligne de commande autour de trois axes : l'identité réseau du nœud (déclaration publique, nom, icône), la structuration des espaces de discussion (salons et tags d'accès) et la modération/supervision (sanctions utilisateurs, suppression de messages litigieux, suivi des logs).

---

### 4.2 Diagramme des cas d'utilisation UML

```mermaid
flowchart LR
    U["👤 Utilisateur"]
    ADM["👤 Administrateur"]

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

#### Description et lecture du schéma

Ce diagramme formalise les interactions entre les deux acteurs et les sous-systèmes selon la notation UML :

* **Relations d'inclusion (`<<include>>`) :** Elles matérialisent les prérequis obligatoires. L'utilisateur doit impérativement *se connecter* avant de pouvoir *modifier son profil* ou *rejoindre un serveur*. De même, *consulter un salon* nécessite d'avoir préalablement *rejoint le serveur*.
* **Relations d'extension (`<<extend>>`) :** Elles représentent les actions optionnelles greffées sur un cas de base. Une fois connecté à un serveur, l'utilisateur peut *consulter un salon*, puis éventuellement *envoyer un message* ou *modifier/supprimer ses propres messages*. Côté administrateur, l'association d'un *tag d'accès* étend la gestion des salons.
* **Généralisation :** Les actions *exclure un utilisateur*, *bannir un utilisateur* et *supprimer un message* spécialisent le cas d'utilisation général *modérer le serveur*.

---

### 4.3 Règles de gestion métier

1. **Identifiants uniques :** Toutes les entités persistantes (utilisateurs, serveurs, salons, tags, messages) sont identifiées exclusivement par des **UUID** (aucun identifiant auto-incrémenté n'est exposé).
2. **Structure du jeton JWT :** Le jeton généré par le Serveur Web contient les revendications suivantes : `uuid`, `userName`, `pseudo`, `profilePicturePath` et `exp` (date d'expiration). Stocké sous forme de cookie, il est automatiquement joint aux requêtes par le navigateur.
3. **Contrôle d'accès aux salons par Tags :** Un tag ne porte aucune permission d'administration ; il agit uniquement comme un filtre de visibilité et d'écriture. Un utilisateur ne peut voir et poster dans un salon protégé que s'il possède au moins un tag commun avec ce salon.
4. **Pagination de l'historique :** À l'ouverture d'un salon, le Client Web récupère les 50 messages les plus récents. L'utilisateur peut ensuite déclencher le chargement des messages plus anciens par tranches de 50. Aucun historique n'est conservé en cache local après rafraîchissement de la page.
5. **Bannissement local :** Lorsqu'un administrateur bannit un utilisateur (`is_banned = true` dans la base SQLite du Nœud), toute requête `HTTP POST` ou tentative d'ouverture de flux `SSE` émanant de cet `uuid` est immédiatement rejetée par le Serveur de messagerie, sans affecter son compte sur le Serveur Web ni sur d'autres serveurs de messagerie.

---

## 5. Modélisation des Données (MCD / MLD)

### 5.1 Base de données centrale — Serveur Web (MariaDB)

![mcd-app-legere-export.png](assets/mcd-app-legere-export.png)

#### Description et lecture du schéma

Ce modèle entité-association représente la base relationnelle **MariaDB** administrée via **Sequelize** sur le Serveur Web :

* **`USER` :** Stocke les comptes globaux. `userName` sert d'identifiant de connexion unique, `pseudo` correspond au nom affiché, `password` conserve l'empreinte chiffrée via `bcrypt` et `profilePicturePath` pointe vers l'avatar hébergé sur le Serveur Web.
* **`PUBLIC_SERVER` :** Répertorie les instances déclarées publiquement lors de leur initialisation (nom, description, IP, port et icône).
* **`SERVER_CATEGORY` :** Contient la liste prédéterminée des tags thématiques. Chaque serveur public est rattaché à **un seul tag** (`1,1`), tandis qu'un tag peut qualifier zéro ou plusieurs serveurs (`0,n`).
* **`PRIVATE_SERVER` :** Mémorise uniquement l'adresse `ip` et le `port` des serveurs non référencés rejoints manuellement par un utilisateur.
* **Associations `SAVED_PUBLIC_SERVER` et `SAVED_PRIVATE_SERVER` :** Tables de jointure (`0,n` des deux côtés) permettant de restituer à chaque utilisateur la liste complète de ses serveurs enregistrés dès sa connexion.

---

### 5.2 Base de données locale — Serveur de messagerie (SQLite)

![mcd-app-lourd-export.png](assets/mcd-app-lourd-export.png)

#### Description et lecture du schéma

Ce modèle décrit la base embarquée **SQLite** propre à chaque instance du Serveur de messagerie :

* **`USER` :** Référence localement les utilisateurs ayant rejoint le Nœud. L'identifiant `user_uuid` correspond à l'`uuid` issu du JWT. Les colonnes `userName`, `pseudo` et `profilePicturePath` sont enregistrées localement pour afficher l'auteur de chaque message dans l'historique sans solliciter le Serveur Web. Le booléen `is_banned` gère le statut de bannissement sur l'instance.
* **`CHANNEL` :** Représente les salons textuels créés par l'administrateur.
* **`TAG` :** Définit les étiquettes d'accès configurées sur le serveur. Les relations `USER_TAG` et `CHANNEL_TAG` (`0,n` — `0,n`) déterminent quels utilisateurs peuvent accéder à quels salons.
* **`MESSAGE` :** Stocke chaque message publié (contenu textuel, date de création `creation_date`, référence vers l'auteur `user_uuid` et le salon `channel_id`). Conformément au périmètre défini, aucun indicateur de modification n'est conservé en base.

---

## 6. Cinématique et Flux Critiques (Diagrammes de Séquence)

### 6.1 Initialisation d'un Serveur de messagerie

```mermaid
sequenceDiagram
    autonumber
    actor Admin as Administrateur
    participant Node as Serveur de messagerie
    participant Web as Serveur Web

    Admin->>Node: Démarrage initial de l'instance
    Node->>Web: HTTP POST /api/auth/public-key
    Web-->>Node: Clé publique RS256
    Node->>Node: Sauvegarde locale de la clé publique

    opt Déclaration dans l'annuaire public
        Admin->>Node: Renseigne nom, description, tag, IP, port
        Node->>Web: HTTP POST /api/servers/register {name, description, tag, ip, port}
        Web-->>Node: Confirmation d'indexation
    end

```

#### Description du flux

Lors du premier lancement d'un Serveur de messagerie, l'application récupère la clé publique cryptographique auprès du Serveur Web afin de pouvoir valider de façon autonome les futurs jetons JWT. Si l'administrateur choisit de rendre son serveur public, le Serveur de messagerie envoie ses métadonnées au Serveur Web pour apparaître dans l'annuaire.

---

### 6.2 Authentification de l'utilisateur

```mermaid
sequenceDiagram
    autonumber
    actor U as Utilisateur
    participant CW as Client Web
    participant SW as Serveur Web

    U->>CW: Saisit userName et mot de passe
    CW->>SW: HTTP POST /api/auth/login {userName, password}
    SW->>SW: Vérifie le hash (bcrypt) en MariaDB

    alt Identifiants valides
        SW->>SW: Génère le JWT signé avec la clé privée
        SW-->>CW: 200 OK + Set-Cookie (JWT) + listes serveurs sauvegardés
        CW-->>U: Affiche l'interface principale et ses serveurs
    else Identifiants invalides
        SW-->>CW: 401 Unauthorized (erreur d'authentification)
        CW-->>U: Affiche un message d'erreur
    end

```

#### Description du flux

Le Client Web transmet les identifiants en `HTTP POST`. Après vérification de l'empreinte `bcrypt` en base MariaDB, le Serveur Web signe un jeton JWT avec sa clé privée, le place dans un cookie et renvoie simultanément les serveurs publics et privés sauvegardés par l'utilisateur.

---

### 6.3 Modification de la photo de profil utilisateur

```mermaid
sequenceDiagram
    autonumber
    actor U as Utilisateur
    participant CW as Client Web
    participant SW as Serveur Web

    U->>CW: Sélectionne une nouvelle image de profil
    CW->>SW: HTTP POST /api/user/profile-picture (Cookie JWT + fichier)
    SW->>SW: Vérifie le JWT et valide le fichier (format, poids)

    alt Fichier valide
        SW->>SW: Enregistre l'image et met à jour profilePicturePath (MariaDB)
        SW->>SW: Régénère le JWT mis à jour
        SW-->>CW: 200 OK + Set-Cookie (nouveau JWT) + nouveau chemin
        CW-->>U: Met à jour l'avatar dans l'interface
    else Fichier invalide
        SW-->>CW: 400 Bad Request (format ou taille non conforme)
        CW-->>U: Affiche l'erreur de validation
    end

```

#### Description du flux

L'utilisateur téléverse une nouvelle image via une requête `HTTP POST` authentifiée par cookie. Le Serveur Web contrôle le format et la taille du fichier, met à jour le champ `profilePicturePath` dans MariaDB et réémet un cookie JWT contenant le nouveau chemin d'avatar.

---

### 6.4 Connexion à un Serveur de messagerie et chargement des salons

```mermaid
sequenceDiagram
    autonumber
    actor U as Utilisateur
    participant CW as Client Web
    participant Node as Serveur de messagerie

    U->>CW: Sélectionne un serveur (public ou privé)
    CW->>Node: HTTP POST /api/server/connect (Cookie JWT)
    Node->>Node: Vérifie signature JWT (clé publique) et is_banned

    alt Utilisateur autorisé (non banni)
        Node->>Node: Crée/met à jour le profil local (SQLite) et vérifie les Tags
        Node-->>CW: 200 OK {infosServeur, membres, salonsAutorisés, 50 derniers messages}
        CW->>Node: Ouverture du flux SSE (/api/stream)
        Node-->>CW: Flux SSE actif
        CW-->>U: Affiche les salons, les membres et les 50 derniers messages
    else Jeton invalide ou utilisateur banni
        Node-->>CW: 403 Forbidden
        CW-->>U: Refuse l'accès au serveur
    end

```

#### Description du flux

Lorsque l'utilisateur ouvre un serveur, le navigateur transmet automatiquement le cookie JWT. Le Serveur de messagerie valide la signature, vérifie que `is_banned` vaut `false`, synchronise les informations d'affichage de l'utilisateur dans sa base SQLite, filtre les salons selon ses tags et lui retourne les 50 derniers messages tout en ouvrant le canal d'écoute `SSE`.

---

### 6.5 Envoi et diffusion d'un message en temps réel (SSE)

```mermaid
sequenceDiagram
    autonumber
    actor U1 as Utilisateur A
    participant CW1 as Client Web A
    participant Node as Serveur de messagerie
    participant CW2 as Client Web B

    U1->>CW1: Rédige et valide un message
    CW1->>Node: HTTP POST /api/messages/send {channel_id, content} (Cookie JWT)
    Node->>Node: Vérifie JWT, statut non banni et tag du salon

    alt Autorisé
        Node->>Node: Insère le message dans SQLite
        Node-->>CW1: 201 Created (confirmation d'envoi)
        Node--)CW1: Événement SSE : nouveau_message
        Node--)CW2: Événement SSE : nouveau_message
        CW2-->>CW2: Affiche instantanément le message dans le salon
    else Non autorisé
        Node-->>CW1: 403 Forbidden
    end

```

#### Description du flux

L'envoi d'un message s'effectue via une requête `HTTP POST` classique. Après contrôle des droits d'accès au salon et enregistrement en base SQLite, le Serveur de messagerie diffuse le nouveau message à l'ensemble des clients abonnés via leur flux **SSE** respectif.

---

### 6.6 Modération locale par l'administrateur

```mermaid
sequenceDiagram
    autonumber
    actor Admin as Administrateur
    participant Node as Serveur de messagerie
    participant CW as Client Web

    Admin->>Node: Exécute commande : ban [user_uuid]
    Node->>Node: Met à jour SQLite (SET is_banned = true)
    Node->>Node: Ferme le flux SSE actif de l'utilisateur
    Node--)CW: Interruption du flux SSE (403 / déconnexion)
    Node->>Node: Écrit l'action dans le flux de logs
    Node-->>Admin: Confirmation du bannissement dans la console

```

#### Description du flux

Depuis l'interface terminal du Serveur de messagerie, l'administrateur déclenche un bannissement. Le Serveur de messagerie met immédiatement à jour le drapeau `is_banned` dans SQLite, coupe la connexion `SSE` active de l'utilisateur concerné, journalise l'opération dans les logs en direct et bloque toute future requête `HTTP POST` provenant de cet identifiant.