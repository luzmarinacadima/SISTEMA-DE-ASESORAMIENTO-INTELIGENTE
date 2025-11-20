CREATE DATABASE db_chatia;

USE db_chatia;

-- Tabla de usuarios
CREATE TABLE users (
    id INT AUTO_INCREMENT PRIMARY KEY,
    name VARCHAR(255) NOT NULL,
    email VARCHAR(255) UNIQUE NOT NULL,
    password VARCHAR(255),
    created_at TIMESTAMP DEFAULT CURRENT_TIMESTAMP
);

-- Tabla de categorías
CREATE TABLE categories (
    id INT AUTO_INCREMENT PRIMARY KEY,
    name VARCHAR(50) NOT NULL
);

-- Insertar categorías básicas
INSERT INTO categories (name) VALUES ('Closet'), ('Peinados'),('Chat');

-- Tabla de imágenes
CREATE TABLE images (
    id INT AUTO_INCREMENT PRIMARY KEY,
    user_id INT NOT NULL,
    category_id INT NOT NULL,
    filename VARCHAR(255) NOT NULL,
    used TINYINT(1) DEFAULT 0, -- 0 = no usada, 1 = ya usada
    created_at TIMESTAMP DEFAULT CURRENT_TIMESTAMP,
    FOREIGN KEY (user_id) REFERENCES users(id) ON DELETE CASCADE,
    FOREIGN KEY (category_id) REFERENCES categories(id) ON DELETE CASCADE
);


-- Tabla de historial de chat (entre usuario y la IA)
CREATE TABLE chat_history (
    id INT AUTO_INCREMENT PRIMARY KEY,
    user_id INT NOT NULL,              -- el usuario que chatea
    sender ENUM('user', 'ai') NOT NULL, -- quién envía el mensaje
    message TEXT,
    image VARCHAR(255),       -- si hay imagen en el mensaje
    created_at TIMESTAMP DEFAULT CURRENT_TIMESTAMP,
    FOREIGN KEY (user_id) REFERENCES users(id) ON DELETE CASCADE
);
