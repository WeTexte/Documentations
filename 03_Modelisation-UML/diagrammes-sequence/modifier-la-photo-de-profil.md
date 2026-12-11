# Modifier la photo de profil de l'utilisateur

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
