'use strict';

const express = require('express');
const helmet = require('helmet');
const cors = require('cors');
const rateLimit = require('express-rate-limit');

const config = require('./config');
const healthRoutes = require('./routes/health');
const taskRoutes = require('./routes/tasks');

function createApp() {
  const app = express();

  // --- Sécurité applicative (chapitre 6.4 : politique de sécurité) ---
  app.disable('x-powered-by');
  app.use(helmet());
  app.use(cors({ origin: process.env.ALLOWED_ORIGIN || '*' }));
  app.use(express.json({ limit: '10kb' })); // limite la taille du payload (anti-DoS)
  app.use(
    rateLimit({
      windowMs: config.rateLimit.windowMs,
      max: config.rateLimit.max,
      standardHeaders: true,
      legacyHeaders: false,
    })
  );

  app.use('/api', healthRoutes);
  app.use('/api', taskRoutes);

  // 404 par défaut
  app.use((req, res) => res.status(404).json({ error: 'Route introuvable' }));

  // Gestionnaire d'erreurs global : ne jamais exposer la stack en prod.
  // eslint-disable-next-line no-unused-vars
  app.use((err, req, res, next) => {
    const isProd = config.env === 'production';
    res.status(err.status || 500).json({
      error: isProd ? 'Erreur interne du serveur' : err.message,
    });
  });

  return app;
}

module.exports = createApp;
