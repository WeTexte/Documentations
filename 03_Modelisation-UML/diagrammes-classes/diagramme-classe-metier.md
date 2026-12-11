# Diagramme de classe métier — WeText

## 1. Résumé des entités et ambiguïtés levées

### Entités retenues

**Scope « application légère » (comptes globaux et annuaire) :**

| Entité | Rôle métier |
|---|---|
| `UtilisateurGlobal` | Compte global : inscription, authentification, profil |
| `ServeurMessagerie` (abstrait) | Serveur de messagerie générique (IP, port) |
| `ServeurPublic` | Serveur répertorié dans l'annuaire central |
| `ServeurPrive` | Serveur ajouté manuellement par IP/port |
| `CategorieServeur` | Catégorie de tri de l'annuaire |
| `AnnuaireServeurs` | Annuaire centralisé des serveurs publics |

**Scope « application lourde » (instance communautaire) :**

| Entité | Rôle métier |
|---|---|
| `ServeurCommunautaire` | Instance hébergée (nom, visuel, paramètres réseau, modération) |
| `MembreServeur` | Membre local de l'instance (référence au compte global + statut) |
| `Salon` | Salon textuel de discussion |
| `Tag` | Permission (rôle) attribuable aux membres ou aux salons |
| `BlocMessage` | Paquet de messages indexé (optimisation de l'historique) |
| `Message` | Message textuel (contenu, date, auteur) |
| `StatutMembre` | Énumération : `Actif`, `Exclu`, `Banni` |

### Ambiguïtés levées

| Point dans les fichiers | Décision de modélisation |
|---|---|
| Deux tables `user` distinctes (légère + lourde) | Deux entités : `UtilisateurGlobal` et `MembreServeur`, reliées par le uuid global (1—1) |
| Un « serveur » à la fois répertorié (légère) et en fonctionnement (lourde) | `ServeurMessagerie` (référentiel) d'un côté, `ServeurCommunautaire` (instance) de l'autre, liés par la dépendance `annonce` |
| Tables `saved_public_server` / `saved_private_server` | Pas de classe dédiée : association `aRejoint` utilisateur ↔ serveur (mémorisation des serveurs rejoints) |
| Tables `channel_tag` / `user_tag` | Associations n-n simples avec `Tag` (pas de classe d'association, aucune donnée d'affinage) |
| Acteur « Administrateur » du cahier des charges | Pas de classe distincte : rôle matérialisé par le tag `admin` (cf. seeder) |
| `CRUD/léger.md` vide | Le modèle léger est reconstruit depuis `tout.sql`, le MCD et le cahier des charges |
| Seeder lourd incohérent (entiers à la place de UUIDs, FK fantômes) | Le schéma SQL est la source de vérité ; le seeder n'a pas servi de référence de typage |

---

## 2. Diagramme Mermaid

```mermaid
classDiagram
    %% =====================================================
    %% WeText - Modele du domaine (diagramme de classe metier)
    %% =====================================================

    %% -----------------------------------------------------
    %% Scope : application legere (comptes globaux et annuaire)
    %% -----------------------------------------------------

    class UtilisateurGlobal {
        + uuid: String
        + nomUtilisateur: String
        + pseudo: String
        + cheminPhotoProfil: String
        - motDePasseHash: String
        + sInscrire(nomUtilisateur: String, motDePasse: String): void
        + seConnecter(nomUtilisateur: String, motDePasse: String): String
        + modifierPseudo(nouveauPseudo: String): void
        + modifierMotDePasse(nouveauMotDePasse: String): void
        + modifierPhotoProfil(fichierImage: String): void
        + rejoindreServeur(s: ServeurMessagerie): void
        + quitterServeur(s: ServeurMessagerie): void
    }

    class AnnuaireServeurs {
        + listerServeursPublics(): List
        + rechercherParCategorie(nomCategorie: String): List
        + enregistrerServeur(s: ServeurPublic): void
    }

    class ServeurMessagerie {
        <<abstract>>
        # ip: String
        # port: Integer
        + obtenirCoordonnees(): String
    }

    class ServeurPublic {
        + nom: String
    }

    class ServeurPrive

    class CategorieServeur {
        + nom: String
    }

    %% -----------------------------------------------------
    %% Scope : application lourde (instance communautaire)
    %% -----------------------------------------------------

    class ServeurCommunautaire {
        + nom: String
        + cheminVisuel: String
        + ip: String
        + port: Integer
        + configurerInstance(nom: String, port: Integer): void
        + creerSalon(nom: String): Salon
        + supprimerSalon(salon: Salon): void
        + exclureMembre(membre: MembreServeur): void
        + bannirMembre(membre: MembreServeur): void
        + supprimerMessageGlobalement(message: Message): void
        + verifierJeton(jeton: String): Boolean
    }

    class MembreServeur {
        + uuidGlobal: String
        + statut: StatutMembre
        + changerStatut(nouveauStatut: StatutMembre): void
        + peutAccederAuSalon(salon: Salon): Boolean
    }

    class Salon {
        + nom: String
        + renommer(nouveauNom: String): void
    }

    class Tag {
        + nom: String
    }

    class BlocMessage {
        + index: Integer
        + nombreMessages: Integer
        + premierMessageId: Integer
        + dernierMessageId: Integer
    }

    class Message {
        + contenu: String
        + dateEnvoi: DateTime
        + modifierContenu(nouveauContenu: String): void
        + supprimer(): void
    }

    class StatutMembre {
        <<enumeration>>
        Actif
        Exclu
        Banni
    }

    %% -----------------------------------------------------
    %% Heritages
    %% -----------------------------------------------------
    ServeurPublic <|-- ServeurMessagerie
    ServeurPrive <|-- ServeurMessagerie

    %% -----------------------------------------------------
    %% Annuaire et comptes
    %% -----------------------------------------------------
    AnnuaireServeurs "1" o-- "0..*" ServeurPublic : "liste"
    CategorieServeur "1" -- "0..*" ServeurPublic : "categorise"
    UtilisateurGlobal "1..*" -- "0..*" ServeurMessagerie : "aRejoint"

    %% -----------------------------------------------------
    %% Instance communautaire
    %% -----------------------------------------------------
    ServeurCommunautaire "1" *-- "0..*" Salon : "heberge"
    ServeurCommunautaire "1" *-- "0..*" Tag : "definit"
    ServeurCommunautaire "1" o-- "0..*" MembreServeur : "admet"
    MembreServeur "1..*" -- "0..*" Tag : "possede"
    Salon "1..*" -- "0..*" Tag : "estRestreintPar"
    Salon "1" *-- "0..*" BlocMessage : "contient"
    BlocMessage "1" *-- "1..*" Message : "regroupe"
    MembreServeur "1" -- "0..*" Message : "publie"

    %% -----------------------------------------------------
    %% Dependances et liaisons inter-scope
    %% -----------------------------------------------------
    BlocMessage ..> Message : "borne"
    MembreServeur "1" -- "1" UtilisateurGlobal : "represente"
    ServeurMessagerie ..> ServeurCommunautaire : "annonce"
```

## 3. Explication des choix métier

### Cardinalités clés

- **`UtilisateurGlobal "1..*" — "0..*" ServeurMessagerie` (`aRejoint`)** : les tables `saved_*` ont une clé primaire composée `(userId, serverId)` → un serveur mémorisé est toujours rattaché à au moins un utilisateur, tandis qu'un utilisateur peut mémoriser 0..n serveurs (publics et privés confondus).
- **`CategorieServeur "1" — "0..*" ServeurPublic`** : la FK `serverCategoryId` est `NOT NULL` → chaque serveur public a exactement une catégorie ; une catégorie peut ne contenir aucun serveur.
- **`BlocMessage "1" — "1..*" Message`** : `block_id` est `NOT NULL` → chaque message appartient à un unique bloc ; un bloc naît avec son premier message (jamais vide une fois créé).
- **`MembreServeur "1..*" — "0..*" Tag` et `Salon "1..*" — "0..*" Tag`** : relations n-n matérialisées par `user_tag` / `channel_tag` ; un tag existant est porté par au moins un destinataire, mais un membre ou un salon peut n'en avoir aucun.
- **`MembreServeur "1" — "1" UtilisateurGlobal`** : un membre local référence toujours exactement un compte global (uuid partagé, vérification locale du JWT).

### Compositions et agrégations

- **Compositions** `ServeurCommunautaire *-- Salon`, `*-- Tag`, `Salon *-- BlocMessage`, `BlocMessage *-- Message` : reflètent la chaîne `ON DELETE CASCADE` du schéma — détruire une instance détruit ses salons, ses blocs, ses messages et ses tags (base locale, périmètre fermé).
- **Agrégation** `ServeurCommunautaire o-- MembreServeur` : le membre a une existence propre (compte global, peut rejoindre/quitter) ; seul l'enregistrement local disparaît avec l'instance.
- **Agrégation** `AnnuaireServeurs o-- ServeurPublic` : l'annuaire organise des fiches de présentation ; les instances en elles-mêmes vivent indépendamment (serveur retiré de l'annuaire ≠ instance détruite).

### Hypothèses (documentation incomplète)

- **`StatutMembre` + attribut `statut`** : aucune colonne dédiée dans le schéma SQL, mais les règles de gestion du cahier des charges (kick / bannissement) exigent un état membre ; le tag `admin` du seeder confirme que les rôles transitent par les tags.
- **Méthodes de modération** (`exclureMembre`, `bannirMembre`, `supprimerMessageGlobalement`, `verifierJeton`) : issues du cahier des charges §4 et de la carte fonctionnelle ; les schémas SQL ne décrivent que le stockage.
- **`peutAccederAuSalon()`** : règle implicite du modèle — un salon restreint par des tags n'est accessible qu'aux membres portant ces tags.
- **`AnnuaireServeurs`** : matérialisé en classe métier pour porter la fonction « annuaire centralisé des serveurs publics » de l'application légère (sinon le diagramme ne rendait pas compte de ce périmètre).
- **`ServeurMessagerie` abstrait** : factorise `ip`/`port` partagés par `public_server` et `private_server` (le diagramme de séquence `rejoindreServeur(idServeur) → coordonneesServeur(ip, port)` confirme un concept serveur unique vu côté client).
