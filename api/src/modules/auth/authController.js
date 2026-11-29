import bcrypt from 'bcryptjs';
import jwt from 'jsonwebtoken';
import { User } from '../../models/User.js';
import { isValidStoredUser } from '../users/userData.js';

export async function login(req, res) {
  const correo = String(req.body?.correo ?? '').trim().toLowerCase();
  const contrasena = String(req.body?.contrasena ?? '');
  if (!correo || !contrasena) {
    return res.status(400).json({ mensaje: 'Escribe correo y contrasena.' });
  }

  const user = await User.findOne({ correo }).select('+passwordHash');
  const validHash = typeof user?.passwordHash === 'string'
    && /^\$2[aby]\$\d{2}\$[./A-Za-z0-9]{53}$/.test(user.passwordHash);
  if (!isValidStoredUser(user) || !validHash) {
    return res.status(401).json({ mensaje: 'Correo o contrasena incorrectos.' });
  }
  const passwordValida = user && await bcrypt.compare(contrasena, user.passwordHash);
  if (!passwordValida || !user.activo) {
    return res.status(401).json({ mensaje: 'Correo o contrasena incorrectos.' });
  }

  const token = jwt.sign({ sub: user.id }, process.env.JWT_SECRET, {
    expiresIn: process.env.JWT_EXPIRES_IN || '8h'
  });
  res.json({
    token,
    usuario: { id: user.id, nombre: user.nombre, correo: user.correo, rol: user.rol }
  });
}

export function currentUser(req, res) {
  res.json({ usuario: req.user });
}
 
