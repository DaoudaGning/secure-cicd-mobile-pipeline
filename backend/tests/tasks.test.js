'use strict';

process.env.JWT_SECRET = 'test-secret-not-for-production';

const request = require('supertest');
const jwt = require('jsonwebtoken');
const createApp = require('../src/app');
const tasksController = require('../src/controllers/tasksController');

const app = createApp();
const validToken = jwt.sign({ sub: 'user-test' }, process.env.JWT_SECRET, { expiresIn: '1h' });

beforeEach(() => {
  tasksController._reset();
});

describe('GET /api/health', () => {
  it('retourne un statut 200 et status ok', async () => {
    const res = await request(app).get('/api/health');
    expect(res.status).toBe(200);
    expect(res.body.status).toBe('ok');
  });
});

describe('POST /api/tasks', () => {
  it('rejette une requête sans authentification (401)', async () => {
    const res = await request(app).post('/api/tasks').send({ title: 'Test' });
    expect(res.status).toBe(401);
  });

  it('rejette un titre vide (400)', async () => {
    const res = await request(app)
      .post('/api/tasks')
      .set('Authorization', `Bearer ${validToken}`)
      .send({ title: '' });
    expect(res.status).toBe(400);
  });

  it('crée une tâche avec un token valide (201)', async () => {
    const res = await request(app)
      .post('/api/tasks')
      .set('Authorization', `Bearer ${validToken}`)
      .send({ title: 'Écrire le mémoire' });
    expect(res.status).toBe(201);
    expect(res.body).toMatchObject({ title: 'Écrire le mémoire', done: false });
  });
});

describe('GET /api/tasks', () => {
  it('liste les tâches créées', async () => {
    await request(app)
      .post('/api/tasks')
      .set('Authorization', `Bearer ${validToken}`)
      .send({ title: 'Tâche 1' });

    const res = await request(app).get('/api/tasks');
    expect(res.status).toBe(200);
    expect(res.body).toHaveLength(1);
  });
});

describe('PATCH /api/tasks/:id', () => {
  it('retourne 404 pour un id inconnu', async () => {
    const res = await request(app)
      .patch('/api/tasks/does-not-exist')
      .set('Authorization', `Bearer ${validToken}`)
      .send({ done: true });
    expect(res.status).toBe(404);
  });

  it('met à jour le statut done', async () => {
    const created = await request(app)
      .post('/api/tasks')
      .set('Authorization', `Bearer ${validToken}`)
      .send({ title: 'Tâche à terminer' });

    const res = await request(app)
      .patch(`/api/tasks/${created.body.id}`)
      .set('Authorization', `Bearer ${validToken}`)
      .send({ done: true });

    expect(res.status).toBe(200);
    expect(res.body.done).toBe(true);
  });
});

describe('DELETE /api/tasks/:id', () => {
  it('supprime une tâche existante', async () => {
    const created = await request(app)
      .post('/api/tasks')
      .set('Authorization', `Bearer ${validToken}`)
      .send({ title: 'À supprimer' });

    const res = await request(app)
      .delete(`/api/tasks/${created.body.id}`)
      .set('Authorization', `Bearer ${validToken}`);

    expect(res.status).toBe(204);
  });
});

describe('Sécurité - injection basique', () => {
  it("n'exécute pas de payload malveillant, le traite comme chaîne", async () => {
    const res = await request(app)
      .post('/api/tasks')
      .set('Authorization', `Bearer ${validToken}`)
      .send({ title: '<script>alert(1)</script>' });
    expect(res.status).toBe(201);
    expect(res.body.title).toBe('<script>alert(1)</script>');
  });
});
