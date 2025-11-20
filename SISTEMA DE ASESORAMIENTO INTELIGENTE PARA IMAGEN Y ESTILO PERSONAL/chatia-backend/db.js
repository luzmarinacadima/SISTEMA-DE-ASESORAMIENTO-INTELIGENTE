const mysql = require('mysql2/promise');

const pool = mysql.createPool({
  host: process.env.DB_HOST,
  port: process.env.DB_PORT,
  user: process.env.DB_USER,
  password: process.env.DB_PASSWORD,
  database: process.env.DB_NAME,
  waitForConnections: true,
  connectionLimit: 10,
  queueLimit: 0,
});

async function initDB() {
  try {
    // Conexión temporal para crear la DB si es necesario
    const tempConn = await mysql.createConnection({
      host: process.env.DB_HOST,
      port: process.env.DB_PORT,
      user: process.env.DB_USER,
      password: process.env.DB_PASSWORD,
      multipleStatements: true,
    });

    console.log('Conectado a MySQL para inicializar DB!');

    // Seleccionar la base de datos
    await tempConn.query(`USE \`${process.env.DB_NAME}\`;`);

    // Crear tablas
    await tempConn.execute(`
      CREATE TABLE IF NOT EXISTS users (
        id INT AUTO_INCREMENT PRIMARY KEY,
        name VARCHAR(255) NOT NULL,
        email VARCHAR(255) UNIQUE NOT NULL,
        password VARCHAR(255),
        created_at TIMESTAMP DEFAULT CURRENT_TIMESTAMP
      );
    `);

    await tempConn.execute(`
      CREATE TABLE IF NOT EXISTS categories (
        id INT AUTO_INCREMENT PRIMARY KEY,
        name VARCHAR(50) NOT NULL
      );
    `);

    const categories = ['Closet', 'Peinados', 'Chat'];
    for (const name of categories) {
      await tempConn.execute(
        'INSERT IGNORE INTO categories (name) VALUES (?)',
        [name]
      );
    }

    await tempConn.execute(`
      CREATE TABLE IF NOT EXISTS images (
        id INT AUTO_INCREMENT PRIMARY KEY,
        user_id INT NOT NULL,
        category_id INT NOT NULL,
        filename VARCHAR(255) NOT NULL,
        used TINYINT(1) DEFAULT 0,
        created_at TIMESTAMP DEFAULT CURRENT_TIMESTAMP,
        FOREIGN KEY (user_id) REFERENCES users(id) ON DELETE CASCADE,
        FOREIGN KEY (category_id) REFERENCES categories(id) ON DELETE CASCADE
      );
    `);

    await tempConn.execute(`
      CREATE TABLE IF NOT EXISTS chat_history (
        id INT AUTO_INCREMENT PRIMARY KEY,
        user_id INT NOT NULL,
        sender ENUM('user','ai') NOT NULL,
        message TEXT,
        image VARCHAR(255),
        created_at TIMESTAMP DEFAULT CURRENT_TIMESTAMP,
        FOREIGN KEY (user_id) REFERENCES users(id) ON DELETE CASCADE
      );
    `);

    // Insertar usuario inicial
    await tempConn.execute(
      'INSERT IGNORE INTO users (name, email, password) VALUES (?, ?, ?)',
      ['karen', 'karen@gmail.com', '123456']
    );

    await tempConn.end();
    console.log('Tablas creadas y usuario inicial insertado.');
  } catch (err) {
    console.error('Error inicializando la DB:', err);
  }
}

module.exports = { pool, initDB };
