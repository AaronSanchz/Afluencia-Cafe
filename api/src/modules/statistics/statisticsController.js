import { findValidVisitorRecords } from '../visitors/visitorData.js';

export async function getStatistics(req, res) {
  // Se valida en la API antes de calcular sumas o devolver una tabla al móvil.
  const records = await findValidVisitorRecords({
    populateUser: true,
    sort: { fecha: -1, hora: -1 }
  });
  const personasPorHora = new Map();
  for (const record of records) {
    const current = personasPorHora.get(record.hora) ?? { hora: record.hora, personas: 0, registros: 0 };
    current.personas += record.personas;
    current.registros += 1;
    personasPorHora.set(record.hora, current);
  }
  const summary = {
    registros: records.length,
    personas: records.reduce((sum, record) => sum + record.personas, 0),
    registrosDemostracion: records.filter((record) => record.origen === 'demostracion').length,
    registrosCapturados: records.filter((record) => record.origen === 'captura').length
  };
  const porHora = [...personasPorHora.values()].sort((a, b) => a.hora - b.hora);
  const recientes = records.slice(0, 20);

  res.json({
    resumen: summary,
    porHora,
    registrosRecientes: recientes
  });
}
