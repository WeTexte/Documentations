# le client ajoute un nouveau serveur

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
