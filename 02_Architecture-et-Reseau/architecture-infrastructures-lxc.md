# Schéma d'Architecture LXC

Voici la représentation de votre schéma papier convertie au format Mermaid, suivie du détail des composants.

## Diagramme Mermaid

```mermaid
flowchart TB
    %% Conteneur LXC-Dev
    subgraph LXC_Dev ["LXC - Dev (172.16.198.254)"]
        direction TB
        Dev_Legere["<b>APP_légère : 8080</b><br/>+ Node.js<br/>+ express.js<br/>+ vue.js<br/>+ docker"]
        Dev_Lourde["<b>APP_lourde : 8081</b><br/>+ mongoDB<br/>+ docker<br/>+ daemon"]
    end

    %% Conteneur LXC-Prod
    subgraph LXC_Prod ["LXC - Prod (172.16.112.254)"]
        direction TB
        Prod_Legere["<b>APP_légère : 8080</b>"]
        Prod_Lourde["<b>APP_lourde : 8081</b>"]
    end

    %% Conteneur LXC-DB
    subgraph LXC_DB ["LXC - DB (172.16.115.254)"]
        direction TB
        DB_Legere["<b>DB_légère : 3306</b><br/>user + DB = Veetext"]
    end

    %% Client Web
    subgraph Client_Web ["Client - WEB"]
        Navigateur["Navigateur Web"]
    end

    %% Flux et Connexions
    Prod_Legere <-->|"SQL"| DB_Legere
    Prod_Legere -->|"HTTP"| Navigateur
    Navigateur -->|"HTTP"| Prod_Lourde
    Prod_Lourde -->|"STREAM"| Navigateur
```

---

## Détail des Composants

### 1. LXC - Dev (`172.16.198.254`)
* **`APP_légère : 8080`**
  * Node.js
  * Express.js
  * Vue.js
  * Docker
* **`APP_lourde : 8081`**
  * MongoDB
  * Docker
  * Daemon

### 2. LXC - Prod (`172.16.112.254`)
* **`APP_légère : 8080`**
* **`APP_lourde : 8081`**

### 3. LXC - DB (`172.16.115.254`)
* **`DB_légère : 3306`**
  * `user + DB = Veetext`

### 4. Client - WEB
* **Navigateur Web**

---

## Flux de communication
* **SQL (Bidirectionnel) :** Entre `LXC - Prod (APP_légère : 8080)` et `LXC - DB (DB_légère : 3306)`.
* **HTTP :** De `LXC - Prod (APP_légère : 8080)` vers `Client - WEB`.
* **HTTP :** De `Client - WEB` vers `LXC - Prod (APP_lourde : 8081)`.
* **STREAM :** De `LXC - Prod (APP_lourde : 8081)` vers `Client - WEB`.