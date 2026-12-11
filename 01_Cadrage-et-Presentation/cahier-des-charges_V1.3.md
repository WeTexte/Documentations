# Cahier des charges — WeText

## 1. Présentation du projet

- **Objectif** : Fournir une messagerie auto-hébergée garantissant la souveraineté des données.
- **Cible** : Particuliers soucieux de leur vie privée ou PME cherchant une solution interne simple.
- **Acteur** :
  - Utilisateur : Interagit avec le serveur de messagerie depuis le client web.
  - Administrateur : Gère le serveur via l'application lourde.

**WeText :** est une application de messagerie décentralisée permettant aux utilisateurs de communiquer au sein de serveurs indépendants :

 - **L'application légère :** fournit l'interface web destinée aux utilisateurs. Elle assure également la gestion des comptes, l'authentification et la mise à disposition d'un annuaire de serveurs.

- **Les applications lourdes :** correspondent aux serveurs de messagerie communautaires. Elles hébergent et gèrent les salons de discussion, les utilisateurs ainsi que les messages échangés.
Une fois connecté à un serveur depuis son navigateur web sur PC, l'utilisateur peut rejoindre différents salons, communiquer avec les autres membres et envoyer ou recevoir des messages en temps réel.
Ainsi, WeText permet à chacun de rejoindre ou d'héberger son propre espace de discussion tout en conservant le contrôle de ses données.

---

## 2. Périmètre du projet

Le projet se concentre sur une solution de messagerie textuelle auto-hébergée.

- **l'application web destinée aux utilisateurs :** elle permet de créer un compte, de se connecter, de rechercher des serveurs, de rejoindre des communautés et de communiquer dans différents salons de discussion.

- **Une application lourde destinée aux administrateurs :** elle permet d'héberger et de gérer un serveur de messagerie. L'administrateur peut configurer son instance, créer des salons, gérer les utilisateurs et leurs permissions, ainsi que modérer les conversations.

- **Inclus :**
  - Création de compte et authentification sécurisée.
  - Annuaire centralisé des serveurs publics et mémorisation des serveurs rejoints.
  - Messagerie textuelle instantanée par salons via un client web.
  - Administration, gestion des salons et modération locale via une application lourde en mode texte (TUI).
- **Exclus :**
  - Appels vocaux et vidéo.
  - Transfert de fichiers et pièces jointes (en dehors de l'image de profil).
  - Application mobile native (utilisation via navigateur web).

---

## 3. Architecture globale du système

- **Client Web** : Interface utilisateur dans le navigateur permettant aux utilisateurs d'interagir, de rejoindre des serveurs et de discuter en direct.
- **Serveur application légère** : Point d'entrée pour la gestion des comptes utilisateurs, l'authentification et la liste des serveurs d'hébergement disponibles.
- **Application lourde** : Instance locale administrable hébergeant les salons de discussion, les messages et la modération des utilisateurs.
<!--TODO mettre schéma d'architecture ici -->
![Schéma d'architecture](assets/diagramme-architecture.png)

---

## 4. Spécifications fonctionnelles

- ### Côté Client Web (Utilisateur)

  - **Compte et profil :**
    - Inscription et connexion.
    - Modification du profil (pseudo, mot de passe, photo de profil).
  - **Navigation et serveurs :**
    - Consultation des serveurs public disponibles.
    - Connexion ou ajout d'un serveur via IP/port.
  - **Messagerie :**
    - Envoi et réception de messages.
    - Modification et suppression de ses propres messages.

- ### Côté Serveur application légère

  - Gestion des utilisateurs.
  - Gestion de la **base de données globale**.

- ### Côté Application lourde

  - **Configuration :** Personnalisation de l'instance (nom, visuel, paramètres réseau).
  - **Gestion des salons :** Création, modification et suppression de salons de discussion.    - - **Administration et modération :**
    - Gestion des rôles et des permissions (tags).
    - Exclusion (kick) et bannissement d'utilisateurs.
    - Modération des messages (suppression globale).
  - **Supervision et sécurité :**
    - Vérification locale des jetons JWT.
    - Console et flux de logs en direct.
<!--TODO mettre la carte des fonctionnalités ici -->
![Carte des fonctionnalités](assets/carte-fonctionnalites.png)

---

## 5. Spécifications techniques et contraintes

- **Client Web** : HTML, CSS, JavaScript.
- **Serveur application légère** : Node.js avec Express.js. Base de données relationnelle MariaDB pour stocker les comptes et l'annuaire des serveurs.
- **Serveur lourd** (Instance) : C# avec interface en mode texte (TUI via le terminal). Base de données orientée documents MongoDB pour la gestions locale des messages et des salons.
- **Communication** : API REST pour l'authentification / l'annuaire, et protocole HTTP stream pour les flux de messages instantanés.

## 6. Diagrammes de Cas d'Utilisation (UML)

### le client ajoute un nouveau serveur

```mermaid
sequenceDiagram
    actor U as Utilisateur
    participant Le as WeText Léger (Serveur)
    participant Lo as WeText Lourd (Application/Serveur)

    U->>Le: getServeursPublics()
    Le-->>U: listeServeursPublics
    
    U->>Le: rejoindreServeur(idServeur)
    Le-->>U: coordonneesServeur(ip, port)
    
    U->>Lo: getInfosServeur()
    Lo-->>U: {serverName, channels, users}
```

### Connection de l'utilisateur

```mermaid
sequenceDiagram
    actor U as Utilisateur
    participant Le as Serveur application légère

    U->>Le: seConnecter(identifiant, motDePasse)
    alt Succès de l'authentification
        Le-->>U: tokenJWT
    else Échec de l'authentification
        Le-->>U: erreurAuthentification
    end
```

### Modifier la photo de profil de l'utilisateur

```mermaid
sequenceDiagram
    autonumber
    actor U as Utilisateur
    participant Le as Serveur application légère

    U->>Le: modifierPhotoProfil(fichierImage)
    Le->>Le: validerFichier(fichierImage)
    alt Fichier invalide (format, taille max)
        Le-->>U: erreurFichierInvalide
    else Fichier valide
        Le-->>U: confirmationModification
    end
```

## 7. Schémas des Bases de Données

### Application légère

- user: stocke le compte global de l'utilisateur
- public_server : répertorie les serveurs publics accessibles à tous dans l'annuaire.
- private_server : enregistre les adresses de serveurs privés configurés manuellement.
- server_category : catégorie pour trier les serveur publique.

![MCD application légère](assets/mcd-app-legere.png)

### Application Lourde

- user : référence les membres connus ou autorisés localement sur l'instance.
- channel : représente les salons textuels de discussion hébergés sur le serveur.
- tag : stocke les permissions attribuables aux utilisateurs ou aux salons.
- block : regroupe les messages par paquets indexés afin d'optimiser le chargement de l'historique.
- message : contient le texte rédigé, la date d'envoi et l'auteur du message.

![MCD application lourde](assets/app-lourd.png)
