```mermaid
flowchart LR
    %% Client
    subgraph cl["Client"]
        web_page["Navigateur client"]
    end

    %% Oracle serveur
    subgraph le["Oracle serveur"]
        serv_le["Application légère"]
        bdd_le[("MariaDB")]
    end

    %% Fenelon
    subgraph lo["Fenelon"]
        serv_lo["Application lourde"]
        bdd_lo[("MariaDB")]
    end

    %% Liaisons
    serv_le -->|HTTP| web_page
    serv_lo -->|stream| web_page
    web_page -->|HTTP POST| serv_lo


    serv_le -->|SQL| bdd_le
    serv_lo -->|SQL| bdd_lo

    %% Alignement
    serv_le ~~~ bdd_le