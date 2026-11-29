import bcrypt from 'bcryptjs';
import { User } from '../../models/User.js';
import { isValidStoredUser } from './userData.js';

export async function listUsers(req, res) {
  const users = await User.find().select('nombre correo rol activo createdAt').sort({ nombre: 1 }).lean();
  res.json({ usuarios: users.filter(isValidStoredUser) });
}

export async function createClient(req, res) {
  const nombre = String(req.body?.nombre ?? '').trim();
  const correo = String(req.body?.correo ?? '').trim().toLowerCase();
  const contrasena = String(req.body?.contrasena ?? '');
  if (nombre.length < 2 || !/^\S+@\S+\.\S+$/.test(correo) || contrasena.length < 8) {
    return res.status(400).json({ mensaje: 'Usa un nombre, correo valido y contrasena de al menos 8 caracteres.' });
  }

  const user = await User.create({
    nombre,
    correo,
    passwordHash: await bcrypt.hash(contrasena, 12),
    rol: 'cliente'
  });
  res.status(201).json({ usuario: { id: user.id, nombre: user.nombre, correo: user.correo, rol: user.rol } });
}

export async function promoteClient(req, res) {
  const user = await User.findById(req.params.id);
  if (!user) return res.status(404).json({ mensaje: 'No se encontro la cuenta.' });
  if (!isValidStoredUser(user)) {
    return res.status(422).json({ mensaje: 'La cuenta existe, pero sus datos guardados no son validos.' });
  }
  if (user.rol === 'administrador') {
    return res.json({ mensaje: 'La cuenta ya tiene permisos de administrador.', rol: user.rol });
  }
  user.rol = 'administrador';
  await user.save();
  res.json({ mensaje: 'El cambio de rol quedo guardado.', usuario: { id: user.id, nombre: user.nombre, rol: user.rol } });
}
