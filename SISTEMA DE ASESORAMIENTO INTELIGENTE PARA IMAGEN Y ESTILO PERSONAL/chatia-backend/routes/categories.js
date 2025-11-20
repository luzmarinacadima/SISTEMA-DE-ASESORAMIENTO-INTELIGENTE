const express = require('express');
const router = express.Router();
const { pool } = require('../db');

// ===================== OBTENER TODAS LAS CATEGORÍAS =====================
router.get('/', async (req, res) => {
  try {
    const [rows] = await pool.query('SELECT * FROM categories');
    res.json(rows);
  } catch (err) {
    console.error(err);
    res.status(500).send('Server Error');
  }
});

// ===================== CREAR NUEVA CATEGORÍA =====================
router.post('/', async (req, res) => {
  const { name } = req.body;
  if (!name) return res.status(400).json({ msg: 'Missing category name' });

  try {
    const [result] = await pool.query('INSERT INTO categories (name) VALUES (?)', [name]);
    const newCategory = { id: result.insertId, name };
    res.json(newCategory);
  } catch (err) {
    console.error(err);
    res.status(500).send('Server Error');
  }
});

module.exports = router;
