
-- =====================================================
-- RESET DATABASE
-- =====================================================

SET FOREIGN_KEY_CHECKS = 0;

DROP TABLE IF EXISTS saved_public_server;
DROP TABLE IF EXISTS saved_private_server;
DROP TABLE IF EXISTS public_server;
DROP TABLE IF EXISTS private_server;
DROP TABLE IF EXISTS server_category;
DROP TABLE IF EXISTS `user`;

SET FOREIGN_KEY_CHECKS = 1;

-- =====================================================
-- TABLE USER
-- =====================================================

CREATE TABLE `user` (
    id INT AUTO_INCREMENT NOT NULL,
    uuid CHAR(36) NOT NULL,
    userName VARCHAR(255) NOT NULL,
    pseudo VARCHAR(255),
    profilePicturePath VARCHAR(255),
    password VARCHAR(255) NOT NULL,

    PRIMARY KEY (id),
    UNIQUE (uuid),
    UNIQUE (userName)
);

-- =====================================================
-- TABLE SERVER CATEGORY
-- =====================================================

CREATE TABLE server_category (
    id INT AUTO_INCREMENT PRIMARY KEY,
    name VARCHAR(255) NOT NULL
);

-- =====================================================
-- TABLE PRIVATE SERVER
-- =====================================================

CREATE TABLE private_server (
    id INT AUTO_INCREMENT PRIMARY KEY,
    ip VARCHAR(45) NOT NULL,
    port INT NOT NULL
);

-- =====================================================
-- TABLE PUBLIC SERVER
-- =====================================================

CREATE TABLE public_server (
    id INT AUTO_INCREMENT PRIMARY KEY,
    name VARCHAR(255) NOT NULL,
    ip VARCHAR(45) NOT NULL,
    port INT NOT NULL,
    serverCategoryId INT NOT NULL,
    profilePicturePath VARCHAR(255),

    FOREIGN KEY (serverCategoryId)
        REFERENCES server_category(id)
        ON DELETE CASCADE
        ON UPDATE CASCADE
);

-- =====================================================
-- TABLE SAVED PRIVATE SERVER
-- =====================================================

CREATE TABLE saved_private_server (
    userId CHAR(36) NOT NULL,
    privateServerId INT NOT NULL,

    PRIMARY KEY (userId, privateServerId),

    FOREIGN KEY (userId)
        REFERENCES `user`(uuid)
        ON DELETE CASCADE,

    FOREIGN KEY (privateServerId)
        REFERENCES private_server(id)
        ON DELETE CASCADE
);

-- =====================================================
-- TABLE SAVED PUBLIC SERVER
-- =====================================================

CREATE TABLE saved_public_server (
    userId CHAR(36) NOT NULL,
    publicServerId INT NOT NULL,

    PRIMARY KEY (userId, publicServerId),

    FOREIGN KEY (userId)
        REFERENCES `user`(uuid)
        ON DELETE CASCADE,

    FOREIGN KEY (publicServerId)
        REFERENCES public_server(id)
        ON DELETE CASCADE
);

-- =====================================================
-- USERS (10)
-- =====================================================

INSERT INTO `user` VALUES
('a1111111-1111-4111-8111-111111111111', 'gabe', 'gabe newell', 'john.png', '$2b$10$PLACEHOLDER'),
('a2222222-2222-4222-8222-222222222222', 'mathis', 'PD', 'truc.png', '$2b$10$PLACEHOLDER'),
('a3333333-3333-4333-8333-333333333333', 'alex', 'AlexDev', 'alex.png', '$2b$10$PLACEHOLDER'),
('a4444444-4444-4444-8444-444444444444', 'thomas', 'Tom', 'tom.png', '$2b$10$PLACEHOLDER'),
('a5555555-5555-4555-8555-555555555555', 'lucas', 'Lulu', 'lucas.png', '$2b$10$PLACEHOLDER'),
('a6666666-6666-4666-8666-666666666666', 'sarah', 'Sarah', 'sarah.png', '$2b$10$PLACEHOLDER'),
('a7777777-7777-4777-8777-777777777777', 'maxime', 'Max', 'max.png', '$2b$10$PLACEHOLDER'),
('a8888888-8888-4888-8888-888888888888', 'julien', 'Juju', 'julien.png', '$2b$10$PLACEHOLDER'),
('a9999999-9999-4999-8999-999999999999', 'antoine', 'Anto', 'antoine.png', '$2b$10$PLACEHOLDER'),
('aaaaaaaa-aaaa-4aaa-8aaa-aaaaaaaaaaaa', 'emma', 'Emma', 'emma.png', '$2b$10$PLACEHOLDER');

-- =====================================================
-- SERVER CATEGORIES (8)
-- =====================================================

INSERT INTO server_category (id, name) VALUES
(1, 'Gaming'),
(2, 'Development'),
(3, 'Community'),
(4, 'Minecraft'),
(5, 'Web Hosting'),
(6, 'Database'),
(7, 'Voice Chat'),
(8, 'Media');

-- =====================================================
-- PRIVATE SERVERS (15)
-- =====================================================

INSERT INTO private_server (id, ip, port) VALUES
(1, '192.168.2.10', 25565),
(2, '192.168.2.20', 3000),
(3, '192.168.2.30', 8080),
(4, '192.168.2.40', 27015),
(5, '192.168.2.50', 3306),
(6, '192.168.2.60', 5432),
(7, '192.168.2.70', 22),
(8, '192.168.2.80', 443),
(9, '192.168.2.90', 25566),
(10, '192.168.2.100', 8081),
(11, '10.0.0.10', 3000),
(12, '10.0.0.20', 27016),
(13, '10.0.0.30', 9000),
(14, '10.0.0.40', 5000),
(15, '10.0.0.50', 6379);

-- =====================================================
-- PUBLIC SERVERS (20)
-- =====================================================

INSERT INTO public_server (id, name, ip, port) VALUES
(1, 'Steam Server', '192.168.1.10', 25565),
(2, 'Dev Server', '192.168.1.20', 3000),
(3, 'Community Server', '192.168.1.30', 8080),
(4, 'Minecraft Survival', '192.168.1.40', 25565),
(5, 'Minecraft Creative', '192.168.1.41', 25566),
(6, 'Web Production', '192.168.1.50', 443),
(7, 'Web Development', '192.168.1.51', 8080),
(8, 'MySQL Database', '192.168.1.60', 3306),
(9, 'PostgreSQL Database', '192.168.1.61', 5432),
(10, 'Discord Bot', '192.168.1.70', 3001),
(11, 'TeamSpeak Server', '192.168.1.71', 9987),
(12, 'Gaming Arena', '192.168.1.80', 27015),
(13, 'Rust Server', '192.168.1.81', 28015),
(14, 'Counter Strike Server', '192.168.1.82', 27016),
(15, 'Media Server', '192.168.1.90', 8096),
(16, 'Streaming Server', '192.168.1.91', 1935),
(17, 'Node API', '192.168.1.100', 4000),
(18, 'React Development', '192.168.1.101', 5173),
(19, 'Community Discord', '192.168.1.110', 3002),
(20, 'Minecraft Modded', '192.168.1.120', 25567);

-- =====================================================
-- SAVED PRIVATE SERVERS
-- =====================================================

INSERT INTO saved_private_server (userId, privateServerId) VALUES
('a1111111-1111-4111-8111-111111111111', 1),
('a1111111-1111-4111-8111-111111111111', 2),
('a1111111-1111-4111-8111-111111111111', 3),
('a2222222-2222-4222-8222-222222222222', 2),
('a2222222-2222-4222-8222-222222222222', 4),
('a3333333-3333-4333-8333-333333333333', 3),
('a3333333-3333-4333-8333-333333333333', 5),
('a3333333-3333-4333-8333-333333333333', 6),
('a4444444-4444-4444-8444-444444444444', 7),
('a4444444-4444-4444-8444-444444444444', 8),
('a5555555-5555-4555-8555-555555555555', 1),
('a5555555-5555-4555-8555-555555555555', 9),
('a6666666-6666-4666-8666-666666666666', 10),
('a6666666-6666-4666-8666-666666666666', 11),
('a7777777-7777-4777-8777-777777777777', 12),
('a7777777-7777-4777-8777-777777777777', 13),
('a8888888-8888-4888-8888-888888888888', 14),
('a9999999-9999-4999-8999-999999999999', 15),
('aaaaaaaa-aaaa-4aaa-8aaa-aaaaaaaaaaaa', 3),
('aaaaaaaa-aaaa-4aaa-8aaa-aaaaaaaaaaaa', 8);

-- =====================================================
-- SAVED PUBLIC SERVERS
-- =====================================================

INSERT INTO saved_public_server (userId, publicServerId) VALUES
-- Gabe
('a1111111-1111-4111-8111-111111111111', 1),
('a1111111-1111-4111-8111-111111111111', 4),
('a1111111-1111-4111-8111-111111111111', 5),
('a1111111-1111-4111-8111-111111111111', 12),

-- Mathis
('a2222222-2222-4222-8222-222222222222', 2),
('a2222222-2222-4222-8222-222222222222', 7),
('a2222222-2222-4222-8222-222222222222', 17),
('a2222222-2222-4222-8222-222222222222', 18),

-- Alex
('a3333333-3333-4333-8333-333333333333', 3),
('a3333333-3333-4333-8333-333333333333', 10),
('a3333333-3333-4333-8333-333333333333', 19),

-- Thomas
('a4444444-4444-4444-8444-444444444444', 8),
('a4444444-4444-4444-8444-444444444444', 9),
('a4444444-4444-4444-8444-444444444444', 6),

-- Lucas
('a5555555-5555-4555-8555-555555555555', 12),
('a5555555-5555-4555-8555-555555555555', 13),
('a5555555-5555-4555-8555-555555555555', 14),

-- Sarah
('a6666666-6666-4666-8666-666666666666', 15),
('a6666666-6666-4666-8666-666666666666', 16),
('a6666666-6666-4666-8666-666666666666', 3),

-- Maxime
('a7777777-7777-4777-8777-777777777777', 4),
('a7777777-7777-4777-8777-777777777777', 5),
('a7777777-7777-4777-8777-777777777777', 20),

-- Julien
('a8888888-8888-4888-8888-888888888888', 1),
('a8888888-8888-4888-8888-888888888888', 2),
('a8888888-8888-4888-8888-888888888888', 17),

-- Antoine
('a9999999-9999-4999-8999-999999999999', 11),
('a9999999-9999-4999-8999-999999999999', 10),

-- Emma
('aaaaaaaa-aaaa-4aaa-8aaa-aaaaaaaaaaaa', 3),
('aaaaaaaa-aaaa-4aaa-8aaa-aaaaaaaaaaaa', 15),
('aaaaaaaa-aaaa-4aaa-8aaa-aaaaaaaaaaaa', 19);

-- =====================================================
-- FIN
-- =====================================================
