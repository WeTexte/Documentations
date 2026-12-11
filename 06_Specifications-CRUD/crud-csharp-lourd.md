- `channel`
- `tag`
- `block`
- `message`
- `channel_tag`
- `user_tag`

---

# 1. CHANNEL

## CREATE – Créer un channel

```sql
INSERT INTO channel (name)
VALUES ('name');
```

## READ – Lire les channels

Récupérer tous les channels :

```sql
SELECT *
FROM channel;
```

Récupérer un channel par son ID :

```sql
SELECT *
FROM channel
WHERE id = 1;
```

## UPDATE – Modifier un channel

```sql
UPDATE channel
SET name = 'name'
WHERE id = 1;
```

## DELETE – Supprimer un channel

```sql
DELETE FROM channel
WHERE id = 1;
```

---

# 2. TAG

## CREATE – Créer un tag

```sql
INSERT INTO tag (name)
VALUES ('name');
```

## READ – Lire les tags

Récupérer tous les tags :

```sql
SELECT *
FROM tag;
```

Récupérer un tag par son ID :

```sql
SELECT *
FROM tag
WHERE id = 1;
```

## UPDATE – Modifier un tag

```sql
UPDATE tag
SET name = 'name'
WHERE id = @id;
```

## DELETE – Supprimer un tag

```sql
DELETE FROM tag
WHERE id = @id;
```

---

# 4. MESSAGE

## CREATE – Créer un message

```sql
INSERT INTO message (
    content,
    uuid_owner,
    block_id
)
VALUES (
    'Content',
    'UUID',
    1
);
```

## READ – Lire les messages

Récupérer un message par son ID :

```sql
SELECT *
FROM message
WHERE id = @id;
```

Récupérer les dernier message :

_@start = id de départ, si y'en a pas on par du dernier id._

```sql
SELECT *
FROM message
WHERE channel_id = @channelId
AND (@start IS NULL OR channel_message_id < @start)
ORDER BY channel_message_id DESC
LIMIT @max;
```

## UPDATE – Modifier un message

```sql
UPDATE message
SET content = 'Content'
WHERE id = 1;
```

## DELETE – Supprimer un message

```sql
DELETE FROM message
WHERE id = 1;
```

---

# 5. CHANNEL_TAG

Cette table gère la relation plusieurs-à-plusieurs entre les channels et les tags.

## CREATE – Associer un tag à un channel

```sql
INSERT INTO channel_tag (
    channel_id,
    tag_id
)
VALUES (1, 1);
```

## READ – Lire les associations

Récupérer toutes les associations :

```sql
SELECT *
FROM channel_tag;
```

Récupérer tous les tags d'un channel :

```sql
SELECT
    t.id,
    t.name
FROM channel_tag ct
INNER JOIN tag t ON t.id = ct.tag_id
WHERE ct.channel_id = 1;
```

Récupérer tous les channels associés à un tag :

```sql
SELECT
    c.id,
    c.name
FROM channel_tag ct
INNER JOIN channel c ON c.id = ct.channel_id
WHERE ct.tag_id = 1;
```

## UPDATE – Modifier une association

La table utilise une clé primaire composée (`channel_id`, `tag_id`).

Il est possible de modifier directement le tag associé :

```sql
UPDATE channel_tag
SET tag_id = 2
WHERE channel_id = 1
AND tag_id = 1;
```

## DELETE – Supprimer une association

```sql
DELETE FROM channel_tag
WHERE channel_id = 1
AND tag_id = 1;
```

---

# 6. USER_TAG

Cette table gère la relation plusieurs-à-plusieurs entre les utilisateurs et les tags.

## CREATE – Associer un tag à un utilisateur

```sql
INSERT INTO user_tag (
    user_uuid,
    tag_id
)
VALUES (
    'UUID',
    1
);
```

## READ – Lire les associations

Récupérer toutes les associations :

```sql
SELECT *
FROM user_tag;
```

Récupérer tous les tags d'un utilisateur :

```sql
SELECT
    t.id,
    t.name
FROM user_tag ut
INNER JOIN tag t ON t.id = ut.tag_id
WHERE ut.user_uuid = 'UUID';
```

Récupérer tous les utilisateurs associés à un tag :

```sql
SELECT
    u.uuid,
    t.name AS tag_name
FROM user_tag ut
INNER JOIN `user` u ON u.uuid = ut.user_uuid
INNER JOIN tag t ON t.id = ut.tag_id
WHERE ut.tag_id = 1;
```

## UPDATE – Modifier une association

```sql
UPDATE user_tag
SET tag_id = 2
WHERE user_uuid = 'UUID'
AND tag_id = 1;
```

## DELETE – Supprimer une association

```sql
DELETE FROM user_tag
WHERE user_uuid = 'UUID'
AND tag_id = 1;
```

---

# User

## CREATE - crée un nouvel utilisateur.
```sql
INSERT INTO user (user_uuid, userName, pseudo, profilePicturePath)
VALUES ('UUID', 'UserName', 'Pseudo', 'Path');
```

## READ

récupere tout les utilisateur

```sql
SELECT user_uuid, userName, pseudo, profilePicturePath, is_banned
FROM user;
```

récupere un user par sont id.

```sql
SELECT user_uuid, userName, pseudo, profilePicturePath, is_banned
FROM user
WHERE user_uuid = @userUuid;
```

Récupérer un utilisateur par son userName :
```sql
SELECT
    user_uuid,
    userName,
    pseudo,
    profilePicturePath,
    is_banned
FROM user
WHERE userName = @userName;
```

## UPDATE – Modifier un utilisateur

Modifier le profil d'un utilisateur :
```sql
UPDATE user
SET
    userName = @userName,
    pseudo = @pseudo,
    profilePicturePath = @profilePicturePath
WHERE user_uuid = @userUuid;
```

Bannir ou débannir un utilisateur :
```sql
UPDATE user
SET is_banned = @isBanned
WHERE user_uuid = @userUuid;
```

DELETE – Supprimer un utilisateur
```sql
DELETE FROM user
WHERE user_uuid = @userUuid;
```

