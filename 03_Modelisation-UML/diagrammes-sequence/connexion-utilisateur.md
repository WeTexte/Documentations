# Connection de l'utilisateur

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
