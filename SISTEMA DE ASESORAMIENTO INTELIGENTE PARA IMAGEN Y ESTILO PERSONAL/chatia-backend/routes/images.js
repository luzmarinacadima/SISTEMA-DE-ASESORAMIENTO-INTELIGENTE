const express = require('express');
const router = express.Router();
const multer = require('multer');
const { pool } = require('../db');
const path = require('path');
const fs = require('fs');


// Configuración de multer
const storage = multer.diskStorage({
  destination: (req, file, cb) => {
    const uploadPath = 'uploads/';
    if (!fs.existsSync(uploadPath)) fs.mkdirSync(uploadPath);
    cb(null, uploadPath);
  },
  filename: (req, file, cb) => {
    cb(null, Date.now() + path.extname(file.originalname));
  },
});

const upload = multer({ storage });

// ===================== SUBIR IMAGEN =====================
router.post('/', upload.single('image'), async (req, res) => {
  const { user_id, category_id } = req.body;
  const file = req.file;

  if (!file) return res.status(400).json({ msg: 'No file uploaded' });
  if (!user_id || !category_id) return res.status(400).json({ msg: 'Missing user_id or category_id' });

  try {
    const [result] = await pool.query(
      'INSERT INTO images (user_id, category_id, filename) VALUES (?,?,?)',
      [user_id, category_id, file.filename]
    );

    const imageUrl = `${req.protocol}://${req.get('host')}/uploads/${file.filename}`;
    res.json({ id: result.insertId, user_id, category_id, filename: file.filename, url: imageUrl });
  } catch (err) {
    console.error(err.message);
    res.status(500).send('Server error');
  }
});

// ===================== OBTENER IMÁGENES =====================
router.get('/', async (req, res) => {
  const { user_id, category_id } = req.query;
  if (!user_id || !category_id) return res.status(400).json({ msg: 'Missing user_id or category_id' });

  try {
    const [rows] = await pool.query(
      'SELECT *, CONCAT(?, filename) AS url FROM images WHERE user_id = ? AND category_id = ? AND used = 0 ORDER BY created_at DESC',
      [`${req.protocol}://${req.get('host')}/uploads/`, user_id, category_id]
    );
    res.json(rows);
  } catch (err) {
    console.error(err.message);
    res.status(500).send('Server error');
  }
});

// ===================== ACTUALIZAR ESTADO (used) =====================
router.put('/use', async (req, res) => {
  const { id, used } = req.body; // esperado: { "id": 15, "used": 1 }

  if (!id) return res.status(400).json({ msg: 'Missing id' });
  if (used === undefined) return res.status(400).json({ msg: 'Missing used field (0 or 1)' });

  try {
    const [result] = await pool.query(
      'UPDATE images SET used = ? WHERE id = ?',
      [used, id]
    );

    if (result.affectedRows === 0) {
      return res.status(404).json({ msg: 'Image not found' });
    }

    res.json({ msg: `Image ${id} updated to used=${used}` });
  } catch (err) {
    console.error(err.message);
    res.status(500).send('Server error');
  }
});

// ===================== OBTENER HISTORIAL DE IMÁGENES USADAS =====================
router.get('/history/:user_id', async (req, res) => {
  const { user_id } = req.params;

  try {
    const [rows] = await pool.query(
      'SELECT *, CONCAT(?, filename) AS url FROM images WHERE user_id = ? AND used = 1 ORDER BY created_at DESC',
      [`${req.protocol}://${req.get('host')}/uploads/`, user_id]
    );

    res.json(rows);
  } catch (err) {
    console.error(err.message);
    res.status(500).send('Server error');
  }
});

// ===================== VER CONTENIDO DE URL =====================
router.post("/fetch-url", async (req, res) => {
  const { url } = req.body;
  if (!url) return res.status(400).json({ msg: "Missing url" });

  try {
    const result = await fetchUrlContent(url);
    res.json(result);
  } catch (err) {
    console.error(err.message);
    res.status(500).send("Server error");
  }
});

async function fetchUrlContent(url) {
  try {
    const response = await fetch(url);
    const contentType = response.headers.get("content-type");

    if (contentType?.startsWith("image/")) {
      const buffer = await response.arrayBuffer();
      const base64 = Buffer.from(buffer).toString("base64");
      return {
        type: "image",
        content: `data:${contentType};base64,${base64}`,
      };
    }

    const text = await response.text();
    return { type: "text", content: text };
  } catch (err) {
    return { type: "error", content: String(err) };
  }
}

module.exports = router;
