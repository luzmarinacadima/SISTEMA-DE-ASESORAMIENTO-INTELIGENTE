const express = require('express');
const router = express.Router();
const { pool } = require('../db');

// Crear usuario
router.post('/', async (req, res) => {
  const { name, email, password } = req.body;
  try {
    const [result] = await pool.query(
      'INSERT INTO users (name, email, password) VALUES (?,?,?)',
      [name, email, password]
    );
    res.json({ id: result.insertId, name, email });
  } catch (err) {
    console.error(err.message);
    res.status(500).send('Server error');
  }
});

// Obtener usuarios
router.get('/', async (req, res) => {
  try {
    const [rows] = await pool.query('SELECT * FROM users');
    res.json(rows);
  } catch (err) {
    console.error(err.message);
    res.status(500).send('Server error');
  }
});

// Login
router.post('/login', async (req, res) => {
  const { email, password } = req.body;

  try {
    const [rows] = await pool.query(
      'SELECT * FROM users WHERE email = ? AND password = ?',
      [email, password]
    );

    if (rows.length === 0) {
      return res.status(401).json({ message: 'Email o contraseña incorrecta' });
    }

    const user = rows[0];
    res.json({ id: user.id, name: user.name, email: user.email });
  } catch (err) {
    console.error(err);
    res.status(500).json({ message: 'Error en el servidor' });
  }
});

module.exports = router;
