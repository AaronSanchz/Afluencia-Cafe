import jwt from 'jsonwebtoken';
import { User } from '../models/User.js';
import { isValidStoredUser } from '../modules/users/userData.js';

/** Valida el token y vuelve a leer rol/estado para que los cambios sean inmediatos. */
export async function authenticate(req, res, next) {
  try {
    const header = req.get('authorization') ?? '';
    const token = header.startsWith('Bearer ') ? header.slice(7) : null;
    if (!token) return res.status(401).json({ mensaje: 'Inicia sesion para continuar.' });

    const decoded = jwt.verify(token, process.env.JWT_SECRET);
    const user = await User.findById(decoded.sub).select('nombre correo rol activo');
    if (!isValidStoredUser(user) || !user.activo) {
      return res.status(401).json({ mensaje: 'La cuenta no esta disponible.' });
    }
    req.user = user;
    next();
  } catch (error) {
    res.status(401).json({ mensaje: 'La sesion vencio o no es valida.' });
  }
}

/** Restringe la ruta al administrador autenticado en el servidor. */
export function requireAdmin(req, res, next) {
  if (req.user?.rol !== 'administrador') {
    return res.status(403).json({ mensaje: 'Esta accion requiere permisos de administrador.' });
  }
  next();
}
