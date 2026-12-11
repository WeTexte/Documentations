- `user`
- `server_category`
- `private_server`
- `public_server`
- `saved_private_server`
- `saved_public_server`

---

# 1. USER

## CREATE

```sql
INSERT INTO `user` (
    uuid,
    userName,
    pseudo,
    profilePicturePath,
    password
)
VALUES (
    UUID(),
    'mathis',
    'PD',
    'profile.png',
    '$2b$10$HASH'
);
```

## READ

Tous les utilisateurs :

```sql
SELECT * FROM `user`;
```

Un utilisateur par UUID :

```sql
SELECT *
FROM `user`
WHERE uuid = 'a2222222-2222-4222-8222-222222222222';
```

Rechercher par nom d'utilisateur :

```sql
SELECT *
FROM `user`
WHERE userName = 'mathis';
```

## UPDATE

Modifier un profil :

```sql
UPDATE `user`
SET
    pseudo = 'Mathis',
    profilePicturePath = 'new-profile.png'
WHERE uuid = 'a2222222-2222-4222-8222-222222222222';
```

Modifier un mot de passe :

```sql
UPDATE `user`
SET password = '$2b$10$NEW_HASH'
WHERE uuid = 'a2222222-2222-4222-8222-222222222222';
```

## DELETE

```sql
DELETE FROM `user`
WHERE uuid = 'a2222222-2222-4222-8222-222222222222';
```

La suppression entraîne automatiquement celle des associations dans `saved_private_server` et `saved_public_server`.

---

# 2. SERVER_CATEGORY

## CREATE

```sql
INSERT INTO server_category (name)
VALUES ('Gaming');
```

## READ

Toutes les catégories :

```sql
SELECT * FROM server_category;
```

Une catégorie :

```sql
SELECT *
FROM server_category
WHERE id = 1;
```

Catégories avec leurs serveurs publics :

```sql
SELECT
    sc.id,
    sc.name,
    COUNT(ps.id) AS total_servers
FROM server_category sc
LEFT JOIN public_server ps
    ON ps.serverCategoryId = sc.id
GROUP BY sc.id, sc.name;
```

## UPDATE

```sql
UPDATE server_category
SET name = 'Game Servers'
WHERE id = 1;
```

## DELETE

```sql
DELETE FROM server_category
WHERE id = 1;
```

Attention : avec `ON DELETE CASCADE`, supprimer une catégorie supprime également les serveurs publics qui lui sont associés.

---

# 3. PRIVATE_SERVER

## CREATE

```sql
INSERT INTO private_server (ip, port)
VALUES ('192.168.2.10', 25565);
```

## READ

Tous les serveurs privés :

```sql
SELECT * FROM private_server;
```

Un serveur par ID :

```sql
SELECT *
FROM private_server
WHERE id = 1;
```

Rechercher par IP et port :

```sql
SELECT *
FROM private_server
WHERE ip = '192.168.2.10'
AND port = 25565;
```

## UPDATE

```sql
UPDATE private_server
SET
    ip = '192.168.2.15',
    port = 25566
WHERE id = 1;
```

## DELETE

```sql
DELETE FROM private_server
WHERE id = 1;
```

La suppression supprime automatiquement les associations dans `saved_private_server`.

---

# 4. PUBLIC_SERVER

## CREATE

```sql
INSERT INTO public_server (
    name,
    ip,
    port,
    profilePicturePath,
    serverCategoryId
)
VALUES (
    'Minecraft Survival',
    '192.168.1.40',
    25565,
    'minecraft.png',
    4
);
```

## READ

Tous les serveurs publics :

```sql
SELECT * FROM public_server;
```

Un serveur par ID :

```sql
SELECT *
FROM public_server
WHERE id = 1;
```

Serveurs avec leur catégorie :

```sql
SELECT
    ps.id,
    ps.name,
    ps.ip,
    ps.port,
    ps.profilePicturePath,
    sc.id AS categoryId,
    sc.name AS categoryName
FROM public_server ps
INNER JOIN server_category sc
    ON sc.id = ps.serverCategoryId;
```

Serveurs d'une catégorie :

```sql
SELECT *
FROM public_server
WHERE serverCategoryId = 1;
```

## UPDATE

```sql
UPDATE public_server
SET
    name = 'Minecraft Survival 2',
    ip = '192.168.1.45',
    port = 25566,
    serverCategoryId = 4
WHERE id = 1;
```

## DELETE

```sql
DELETE FROM public_server
WHERE id = 1;
```

La suppression supprime automatiquement les associations dans `saved_public_server`.

---

# 5. SAVED_PRIVATE_SERVER

Cette table permet à un utilisateur de sauvegarder plusieurs serveurs privés.

## CREATE

Sauvegarder un serveur privé :

```sql
INSERT INTO saved_private_server (
    userId,
    privateServerId
)
VALUES (
    'a1111111-1111-4111-8111-111111111111',
    1
);
```

## READ

Toutes les associations :

```sql
SELECT * FROM saved_private_server;
```

Serveurs privés sauvegardés par un utilisateur :

```sql
SELECT
    ps.id,
    ps.ip,
    ps.port
FROM saved_private_server sps
INNER JOIN private_server ps
    ON ps.id = sps.privateServerId
WHERE sps.userId = 'a1111111-1111-4111-8111-111111111111';
```

Utilisateurs ayant sauvegardé un serveur :

```sql
SELECT
    u.uuid,
    u.userName,
    ps.ip,
    ps.port
FROM saved_private_server sps
INNER JOIN `user` u
    ON u.uuid = sps.userId
INNER JOIN private_server ps
    ON ps.id = sps.privateServerId
WHERE ps.id = 1;
```

## UPDATE

Modifier le serveur associé :

```sql
UPDATE saved_private_server
SET privateServerId = 2
WHERE userId = 'a1111111-1111-4111-8111-111111111111'
AND privateServerId = 1;
```

## DELETE

Retirer un serveur des favoris :

```sql
DELETE FROM saved_private_server
WHERE userId = 'a1111111-1111-4111-8111-111111111111'
AND privateServerId = 1;
```

---

# 6. SAVED_PUBLIC_SERVER

Cette table permet à un utilisateur de sauvegarder plusieurs serveurs publics.

## CREATE

```sql
INSERT INTO saved_public_server (
    userId,
    publicServerId
)
VALUES (
    'a1111111-1111-4111-8111-111111111111',
    1
);
```

## READ

Toutes les associations :

```sql
SELECT * FROM saved_public_server;
```

Serveurs publics sauvegardés par un utilisateur :

```sql
SELECT
    ps.id,
    ps.name,
    ps.ip,
    ps.port,
    ps.profilePicturePath
FROM saved_public_server sps
INNER JOIN public_server ps
    ON ps.id = sps.publicServerId
WHERE sps.userId = 'a1111111-1111-4111-8111-111111111111';
```

Utilisateurs ayant sauvegardé un serveur :

```sql
SELECT
    u.uuid,
    u.userName,
    ps.name AS server_name
FROM saved_public_server sps
INNER JOIN `user` u
    ON u.uuid = sps.userId
INNER JOIN public_server ps
    ON ps.id = sps.publicServerId
WHERE ps.id = 1;
```

## UPDATE

```sql
UPDATE saved_public_server
SET publicServerId = 2
WHERE userId = 'a1111111-1111-4111-8111-111111111111'
AND publicServerId = 1;
```

## DELETE

Retirer un serveur des favoris :

```sql
DELETE FROM saved_public_server
WHERE userId = 'a1111111-1111-4111-8111-111111111111'
AND publicServerId = 1;
```

---

