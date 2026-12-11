-- channel
INSERT INTO channel (id, name) VALUES
(1, 'Général'),
(2, 'log'),


-- tag
INSERT INTO tag (id, name) VALUES
(1, 'admin'),


-- message
INSERT INTO message (id, content, creation_date, uuid_owner, block_id) VALUES
(1, 'Bienvenue sur le serveur !', NOW(), 1, 1),
(2, 'Salut tout le monde !', NOW(), 2, 1),
(3, 'Comment allez-vous ?', NOW(), 1, 2),
(4, 'Bienvenue dans le channel Gaming', NOW(), 2, 3),
(5, 'On joue à quoi ?', NOW(), 1, 3);

-- channel tag
INSERT INTO channel_tag (channel_id, tag_id) VALUES
(1, 1),


-- user tag
INSERT INTO user_tag (user_uuid, tag_id) VALUES
(2, 1),


-- block
INSERT INTO `block` (id, block_index, first_message_id, last_message_id, message_count, channel_id) VALUES
(1, 1, NULL, NULL, 2, 1),
(2, 2, NULL, NULL, 1, 1),
(3, 1, NULL, NULL, 2, 2);

UPDATE `block` SET first_message_id = 1, last_message_id = 2 WHERE id = 1;
UPDATE `block` SET first_message_id = 3, last_message_id = 3 WHERE id = 2;
UPDATE `block` SET first_message_id = 4, last_message_id = 5 WHERE id = 3;