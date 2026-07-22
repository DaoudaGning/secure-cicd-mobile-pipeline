'use strict';

const { Router } = require('express');
const tasksController = require('../controllers/tasksController');
const { authenticate } = require('../middleware/auth');

const router = Router();

// Lecture publique (démo) ; écriture protégée par JWT.
router.get('/tasks', tasksController.list);
router.post('/tasks', authenticate, tasksController.create);
router.patch('/tasks/:id', authenticate, tasksController.updateStatus);
router.delete('/tasks/:id', authenticate, tasksController.remove);

module.exports = router;
