import { trainAndPredict } from './linearRegression.js';
import { findValidVisitorRecords } from '../visitors/visitorData.js';

function validateTarget(body) {
  const fecha = body?.fecha;
  const hora = body?.hora;
  const parsedDate = typeof fecha === 'string' && /^\d{4}-\d{2}-\d{2}$/.test(fecha)
    ? new Date(`${fecha}T12:00:00Z`)
    : null;
  const dateValid = parsedDate != null && !Number.isNaN(parsedDate.getTime())
    && parsedDate.toISOString().slice(0, 10) === fecha;
  return dateValid && Number.isInteger(hora) && hora >= 0 && hora <= 23;
}

export async function createPrediction(req, res) {
  if (!validateTarget(req.body)) {
    return res.status(400).json({ mensaje: 'Indica una fecha valida y una hora entre 0 y 23.' });
  }

  // La cafeteria conserva un conteo total por hora, sin sumar duplicados entre empleados.
  const grouped = await findValidVisitorRecords({
    populateUser: true,
    sort: { fecha: 1, hora: 1 }
  });
  const result = trainAndPredict(grouped, { fecha: req.body.fecha, hora: req.body.hora });
  if (!result.ready) {
    return res.status(422).json({
      codigo: 'DATOS_INSUFICIENTES',
      mensaje: `Registra al menos ${result.minimum} conteos por hora; por ahora hay ${result.available}.`,
      minimo: result.minimum,
      disponibles: result.available
    });
  }

  res.json({
    prediccion: {
      fecha: req.body.fecha,
      hora: req.body.hora,
      personasEstimadas: result.forecast,
      unidad: 'personas en una hora',
      variables: result.variables,
      metricas: result.metrics,
      nota: result.note
    }
  });
}
