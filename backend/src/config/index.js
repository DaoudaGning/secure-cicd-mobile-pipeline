'use strict';

require('dotenv').config();

/**
 * Configuration centralisée.
 * Les secrets (JWT_SECRET, etc.) ne doivent JAMAIS être committés :
 * ils sont injectés en CI/CD via Jenkins Credentials / Vault,
 * et en exécution via variables d'environnement ou Docker secrets.
 */
const config = {
  env: process.env.NODE_ENV || 'development',
  port: parseInt(process.env.PORT || '3000', 10),
  jwtSecret: process.env.JWT_SECRET || null,
  rateLimit: {
    windowMs: 15 * 60 * 1000,
    max: parseInt(process.env.RATE_LIMIT_MAX || '100', 10),
  },
};

if (config.env === 'production' && !config.jwtSecret) {
  // Fail-fast : on ne démarre jamais en prod sans secret correctement injecté.
  throw new Error('JWT_SECRET manquant : vérifier la configuration des secrets (Vault/Jenkins).');
}

module.exports = config;
