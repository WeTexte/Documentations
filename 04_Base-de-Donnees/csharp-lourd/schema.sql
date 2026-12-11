
-- =====================================================
-- SUPPRESSION DES TABLES
-- =====================================================

SET FOREIGN_KEY_CHECKS = 0;

DROP TABLE IF EXISTS channel_tag;
DROP TABLE IF EXISTS user_tag;
DROP TABLE IF EXISTS message;
DROP TABLE IF EXISTS `block`;
DROP TABLE IF EXISTS channel;
DROP TABLE IF EXISTS tag;

SET FOREIGN_KEY_CHECKS = 1;

-- =====================================================
-- CHANNEL
-- =====================================================

CREATE TABLE channel (
    id INT AUTO_INCREMENT PRIMARY KEY,
    name VARCHAR(255) NOT NULL
);

-- =====================================================
-- TAG
-- =====================================================

CREATE TABLE tag (
    id INT AUTO_INCREMENT PRIMARY KEY,
    name VARCHAR(255) NOT NULL UNIQUE
);

-- =====================================================
-- BLOCK
-- =====================================================

CREATE TABLE `block` (
    id INT AUTO_INCREMENT PRIMARY KEY,
    block_index INT NOT NULL,
    first_message_id INT NULL,
    last_message_id INT NULL,
    message_count INT NOT NULL DEFAULT 0,
    channel_id INT NOT NULL,

    CONSTRAINT fk_block_channel
        FOREIGN KEY (channel_id)
        REFERENCES channel(id)
        ON DELETE CASCADE
        ON UPDATE CASCADE
);

-- =====================================================
-- MESSAGE
-- =====================================================

CREATE TABLE message (
    id INT AUTO_INCREMENT PRIMARY KEY,
    content TEXT NOT NULL,
    creation_date DATETIME NOT NULL DEFAULT CURRENT_TIMESTAMP,
    uuid_owner CHAR(36) NOT NULL,
    block_id INT NOT NULL,

    CONSTRAINT fk_message_user
        FOREIGN KEY (uuid_owner)
        REFERENCES `user`(uuid)
        ON DELETE CASCADE
        ON UPDATE CASCADE,

    CONSTRAINT fk_message_block
        FOREIGN KEY (block_id)
        REFERENCES `block`(id)
        ON DELETE CASCADE
        ON UPDATE CASCADE
);

-- =====================================================
-- FOREIGN KEYS BLOCK -> MESSAGE
-- =====================================================

ALTER TABLE `block`
ADD CONSTRAINT fk_block_first_message
    FOREIGN KEY (first_message_id)
    REFERENCES message(id)
    ON DELETE SET NULL
    ON UPDATE CASCADE;

ALTER TABLE `block`
ADD CONSTRAINT fk_block_last_message
    FOREIGN KEY (last_message_id)
    REFERENCES message(id)
    ON DELETE SET NULL
    ON UPDATE CASCADE;

-- =====================================================
-- CHANNEL TAG
-- =====================================================

CREATE TABLE channel_tag (
    channel_id INT NOT NULL,
    tag_id INT NOT NULL,

    PRIMARY KEY (channel_id, tag_id),

    CONSTRAINT fk_channel_tag_channel
        FOREIGN KEY (channel_id)
        REFERENCES channel(id)
        ON DELETE CASCADE
        ON UPDATE CASCADE,

    CONSTRAINT fk_channel_tag_tag
        FOREIGN KEY (tag_id)
        REFERENCES tag(id)
        ON DELETE CASCADE
        ON UPDATE CASCADE
);

-- =====================================================
-- USER TAG
-- =====================================================

CREATE TABLE user_tag (
    user_uuid CHAR(36) NOT NULL,
    tag_id INT NOT NULL,

    PRIMARY KEY (user_uuid, tag_id),

    CONSTRAINT fk_user_tag_user
        FOREIGN KEY (user_uuid)
        REFERENCES `user`(uuid)
        ON DELETE CASCADE
        ON UPDATE CASCADE,

    CONSTRAINT fk_user_tag_tag
        FOREIGN KEY (tag_id)
        REFERENCES tag(id)
        ON DELETE CASCADE
        ON UPDATE CASCADE
);

-- =====================================================
-- INDEX
-- =====================================================

CREATE INDEX idx_message_block ON message(block_id);
CREATE INDEX idx_message_owner ON message(uuid_owner);
CREATE INDEX idx_block_channel ON `block`(channel_id);