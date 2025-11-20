const express = require('express');
const cors = require('cors');
require('dotenv').config();

const { initDB } = require('./db'); // importar initDB para crear tablas y usuario inicial

const app = express();

// ✅ Configuración correcta de CORS
const allowedOrigins = [
  'http://localhost:8080',     // para desarrollo local
  'http://142.93.19.137'     // para acceder directamente por IP
];

app.use(cors({
  origin: function (origin, callback) {
    // Permite solicitudes sin "Origin" (como Postman)
    if (!origin) return callback(null, true);
    if (allowedOrigins.includes(origin)) {
      return callback(null, true);
    } else {
      return callback(new Error('No autorizado por CORS'));
    }
  },
  credentials: true, 
}));

app.use(express.json());
app.use('/uploads', express.static('uploads'));

// Inicializar la base de datos al arrancar el servidor
initDB();

// Rutas
app.use('/categories', require('./routes/categories'));
app.use('/images', require('./routes/images'));
app.use('/api/chat', require('./routes/ChatRoutes'));
app.use('/users', require('./routes/users')); // login, signup, etc.

// Inicializar servidor
const PORT = process.env.PORT || 3000;
app.listen(PORT, '0.0.0.0', () => {
  console.log(`✅ Servidor corriendo en http://0.0.0.0:${PORT}`);
});
