'use strict';

const { Router } = require('express');

const router = Router();

/**
 * Endpoint de santé utilisé par :
 *  - le HEALTHCHECK Docker
 *  - les probes readiness/liveness Kubernetes
 *  - les tests DAST/synthétiques du pipeline (étape 8.1)
 */
router.get('/health', (req, res) => {
  res.status(200).json({
    status: 'ok',
    uptime: process.uptime(),
    timestamp: new Date().toISOString(),
  });
});

module.exports = router;
