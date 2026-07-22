'use strict';

const createApp = require('./app');
const config = require('./config');

const app = createApp();

const server = app.listen(config.port, () => {
  // eslint-disable-next-line no-console
  console.log(`[backend] écoute sur le port ${config.port} (env=${config.env})`);
});

// Arrêt propre (important pour les rolling deployments Kubernetes).
process.on('SIGTERM', () => {
  // eslint-disable-next-line no-console
  console.log('SIGTERM reçu, arrêt du serveur...');
  server.close(() => process.exit(0));
});

module.exports = server;
