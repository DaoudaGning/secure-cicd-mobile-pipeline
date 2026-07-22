'use strict';

const crypto = require('crypto');

// Store en mémoire pour la démo (à remplacer par une vraie base de données en prod).
const tasks = new Map();

function isValidTitle(title) {
  return typeof title === 'string' && title.trim().length > 0 && title.length <= 200;
}

const tasksController = {
  list(req, res) {
    return res.status(200).json(Array.from(tasks.values()));
  },

  create(req, res) {
    const { title } = req.body || {};

    if (!isValidTitle(title)) {
      return res.status(400).json({ error: 'Le champ "title" est requis (1 à 200 caractères).' });
    }

    const task = {
      id: crypto.randomUUID(),
      title: title.trim(),
      done: false,
      createdBy: req.user?.sub || 'anonymous',
      createdAt: new Date().toISOString(),
    };

    tasks.set(task.id, task);
    return res.status(201).json(task);
  },

  updateStatus(req, res) {
    const { id } = req.params;
    const { done } = req.body || {};
    const task = tasks.get(id);

    if (!task) {
      return res.status(404).json({ error: 'Tâche introuvable' });
    }
    if (typeof done !== 'boolean') {
      return res.status(400).json({ error: 'Le champ "done" doit être un booléen.' });
    }

    task.done = done;
    tasks.set(id, task);
    return res.status(200).json(task);
  },

  remove(req, res) {
    const { id } = req.params;
    if (!tasks.has(id)) {
      return res.status(404).json({ error: 'Tâche introuvable' });
    }
    tasks.delete(id);
    return res.status(204).send();
  },

  // Exposé pour les tests unitaires (réinitialisation de l'état).
  _reset() {
    tasks.clear();
  },
};

module.exports = tasksController;
