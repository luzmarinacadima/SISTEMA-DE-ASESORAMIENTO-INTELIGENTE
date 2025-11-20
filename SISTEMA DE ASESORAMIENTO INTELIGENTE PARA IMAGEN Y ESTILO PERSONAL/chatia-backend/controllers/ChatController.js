const { pool } = require('../db');

// ===================== GUARDAR MENSAJE (TEXTO O IMAGEN) =====================
exports.saveMessage = async (req, res) => {
  const { user_id, text, sender, image } = req.body;

  if (!user_id || !sender) {
    return res.status(400).json({ message: "Faltan datos obligatorios: user_id o sender" });
  }

  try {
    console.log("💾 Guardando mensaje:", { user_id, text, sender, image });

    await pool.query(
      "INSERT INTO chat_history (user_id, message, image, sender) VALUES (?, ?, ?, ?)",
      [user_id, text || null, image || null, sender]
    );

    res.status(200).json({ message: "Mensaje guardado correctamente" });
  } catch (err) {
    console.error("❌ Error al guardar mensaje:", err);
    res.status(500).json({ message: "Error al guardar mensaje" });
  }
};

// ===================== OBTENER HISTORIAL DE MENSAJES =====================
exports.getMessages = async (req, res) => {
  const { user_id } = req.params;

  if (!user_id) {
    return res.status(400).json({ message: "Falta el parámetro user_id" });
  }

  try {
    const [rows] = await pool.query(
      "SELECT id, user_id, message AS text, image, sender, created_at FROM chat_history WHERE user_id = ? ORDER BY created_at ASC",
      [user_id]
    );

    res.status(200).json(rows);
  } catch (err) {
    console.error("❌ Error al obtener mensajes:", err);
    res.status(500).json({ message: "Error al obtener mensajes" });
  }
};
