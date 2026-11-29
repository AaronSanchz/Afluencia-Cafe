import mongoose from 'mongoose';
import { VisitorRecord } from '../../models/VisitorRecord.js';

/** Revalida cada documento porque una insercion directa en MongoDB evita Mongoose. */
export function isValidStoredRecord(record) {
  if (!record || typeof record !== 'object') return false;
  const populatedUser = record.usuarioId && typeof record.usuarioId === 'object'
    ? record.usuarioId
    : null;
  const rawUserId = populatedUser
    ? record.usuarioId._id
    : record.usuarioId;
  const date = typeof record.fecha === 'string' && /^\d{4}-\d{2}-\d{2}$/.test(record.fecha)
    ? new Date(`${record.fecha}T12:00:00Z`)
    : null;

  const ownerIsValid = !populatedUser || (
    typeof populatedUser.nombre === 'string'
    && populatedUser.nombre.trim().length >= 2
    && typeof populatedUser.correo === 'string'
    && /^\S+@\S+\.\S+$/.test(populatedUser.correo)
  );
  return ownerIsValid
    && mongoose.isValidObjectId(rawUserId)
    && date != null
    && !Number.isNaN(date.getTime())
    && date.toISOString().slice(0, 10) === record.fecha
    && Number.isInteger(record.hora)
    && record.hora >= 0
    && record.hora <= 23
    && Number.isInteger(record.personas)
    && record.personas >= 0
    && record.personas <= 500
    && ['captura', 'demostracion'].includes(record.origen);
}

/** Devuelve solo registros validos y, si se pide, incorpora datos publicos del autor. */
export async function findValidVisitorRecords({ filter = {}, populateUser = true, sort = null } = {}) {
  let query = VisitorRecord.find(filter).lean();
  if (populateUser) query = query.populate('usuarioId', 'nombre correo');
  if (sort) query = query.sort(sort);
  const documents = await query;
  return documents.filter(isValidStoredRecord);
}
