import test from 'node:test';
import assert from 'node:assert/strict';
import jwt from 'jsonwebtoken';
import { User } from '../src/models/User.js';
import { authenticate, requireAdmin } from '../src/middleware/authenticate.js';

function responseDouble() {
  return {
    statusCode: null,
    body: null,
    status(code) {
      this.statusCode = code;
      return this;
    },
    json(body) {
      this.body = body;
      return this;
    }
  };
}

test('rechaza una solicitud sin token', async () => {
  const res = responseDouble();
  await authenticate({ get: () => undefined }, res, () => assert.fail('no debe continuar'));
  assert.equal(res.statusCode, 401);
});

test('carga el rol vigente desde la cuenta al validar un token', async (t) => {
  const originalSecret = process.env.JWT_SECRET;
  const originalFindById = User.findById;
  const secret = 'clave-unicamente-para-pruebas-automatizadas';
  const currentUser = {
    id: '507f1f77bcf86cd799439011',
    nombre: 'Cliente de prueba',
    correo: 'cliente@example.test',
    rol: 'administrador',
    activo: true
  };
  t.after(() => {
    if (originalSecret === undefined) delete process.env.JWT_SECRET;
    else process.env.JWT_SECRET = originalSecret;
    User.findById = originalFindById;
  });

  process.env.JWT_SECRET = secret;
  User.findById = () => ({ select: () => Promise.resolve(currentUser) });
  const token = jwt.sign({ sub: currentUser.id }, secret, { expiresIn: '5m' });
  const req = { get: () => `Bearer ${token}` };
  const res = responseDouble();
  let continued = false;

  await authenticate(req, res, () => { continued = true; });

  assert.equal(continued, true);
  assert.equal(req.user, currentUser);
  assert.equal(res.statusCode, null);
});

test('solo permite continuar a una cuenta con rol administrador', () => {
  let adminContinued = false;
  const adminResponse = responseDouble();
  requireAdmin({ user: { rol: 'administrador' } }, adminResponse, () => { adminContinued = true; });
  assert.equal(adminContinued, true);
  assert.equal(adminResponse.statusCode, null);

  let clientContinued = false;
  const clientResponse = responseDouble();
  requireAdmin({ user: { rol: 'cliente' } }, clientResponse, () => { clientContinued = true; });
  assert.equal(clientContinued, false);
  assert.equal(clientResponse.statusCode, 403);
});
