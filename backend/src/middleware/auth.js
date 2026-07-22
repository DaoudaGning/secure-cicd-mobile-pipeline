'use strict';

const jwt = require('jsonwebtoken');
const config = require('../config');

/**
 * Middleware d'authentification par token JWT (Authorization: Bearer <token>).
 * Illustre le contrôle d'accès (IAM applicatif) mentionné dans le chapitre 6.1.
 */
function authenticate(req, res, next) {
  const header = req.headers.authorization || '';
  const [scheme, token] = header.split(' ');

  if (scheme !== 'Bearer' || !token) {
    return res.status(401).json({ error: 'Authentification requise' });
  }

  try {
    req.user = jwt.verify(token, config.jwtSecret);
    return next();
  } catch (err) {
    return res.status(401).json({ error: 'Token invalide ou expiré' });
  }
}

module.exports = { authenticate };
