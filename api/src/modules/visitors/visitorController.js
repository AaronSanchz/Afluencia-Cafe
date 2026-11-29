import { VisitorRecord } from '../../models/VisitorRecord.js';
import { findValidVisitorRecords, isValidStoredRecord } from './visitorData.js';

export async function createVisitorRecord(req, res) {
  if (req.user.rol !== 'cliente') {
    return res.status(403).json({ mensaje: 'Solo una cuenta cliente puede capturar registros.' });
  }
  const { fecha, hora, personas } = req.body ?? {};
  const parsedDate = typeof fecha === 'string' && /^\d{4}-\d{2}-\d{2}$/.test(fecha)
    ? new Date(`${fecha}T12:00:00Z`)
    : null;
  const dateIsValid = parsedDate != null && !Number.isNaN(parsedDate.getTime())
    && parsedDate.toISOString().slice(0, 10) === fecha;
  if (!dateIsValid || !Number.isInteger(hora) || hora < 0 || hora > 23
      || !Number.isInteger(personas) || personas < 0 || personas > 500) {
    return res.status(400).json({ mensaje: 'Revisa fecha, hora (0 a 23) y personas (0 a 500).' });
  }

  const record = await VisitorRecord.create({
    usuarioId: req.user.id,
    fecha,
    hora,
    personas,
    origen: 'captura'
  });
  res.status(201).json({ registro: record });
}

export async function listVisitorRecords(req, res) {
  const page = Math.max(1, Number.parseInt(req.query.page ?? '1', 10) || 1);
  const limit = Math.min(100, Math.max(1, Number.parseInt(req.query.limit ?? '50', 10) || 50));
  // El administrador consulta todos; cada cliente queda limitado a sus propios registros.
  const filter = req.user.rol === 'administrador' ? {} : { usuarioId: req.user.id };
  const validRecords = await findValidVisitorRecords({
    filter,
    populateUser: true,
    sort: { fecha: -1, hora: -1 }
  });
  const total = validRecords.length;
  const start = (page - 1) * limit;
  res.json({
    registros: validRecords.slice(start, start + limit),
    pagina: page,
    totalPaginas: Math.ceil(total / limit),
    total
  });
}

export async function getVisitorRecord(req, res) {
  if (!/^[a-f\d]{24}$/i.test(req.params.id)) {
    return res.status(400).json({ mensaje: 'El identificador del registro no es valido.' });
  }
  const record = await VisitorRecord.findById(req.params.id).populate('usuarioId', 'nombre correo').lean();
  if (!record) return res.status(404).json({ mensaje: 'No se encontro el registro.' });
  if (req.user.rol !== 'administrador'
      && record.usuarioId?._id?.toString() !== req.user.id) {
    // Se responde igual que si no existiera para no revelar datos de otra cuenta.
    return res.status(404).json({ mensaje: 'No se encontro el registro.' });
  }
  if (!isValidStoredRecord(record)) {
    return res.status(422).json({ mensaje: 'El registro existe, pero sus datos guardados no son validos.' });
  }
  res.json({ registro: record });
}
