import 'dotenv/config';
import bcrypt from 'bcryptjs';
import mongoose from 'mongoose';
import { connectDatabase } from '../src/config/database.js';
import { User } from '../src/models/User.js';
import { VisitorRecord } from '../src/models/VisitorRecord.js';

// La semilla solo debe ejecutarse en bases de datos escolares/de prueba.
if (process.env.NODE_ENV === 'production' || process.env.ALLOW_DEMO_SEED !== 'true') {
  throw new Error('Semilla bloqueada: define ALLOW_DEMO_SEED=true fuera de produccion.');
}

const demoUsers = [
  { nombre: 'Administradora de demostracion', correo: 'admin@afluenciacafe.local', variable: 'DEMO_ADMIN_PASSWORD', rol: 'administrador' },
  { nombre: 'Cliente de demostracion', correo: 'cliente@afluenciacafe.local', variable: 'DEMO_CLIENT_PASSWORD', rol: 'cliente' }
];
for (const { variable } of demoUsers) {
  const password = process.env[variable] ?? '';
  if (password.length < 16 || Buffer.byteLength(password, 'utf8') > 72) {
    throw new Error(`Configura ${variable} con al menos 16 caracteres y un máximo de 72 bytes.`);
  }
}
if (process.env.DEMO_ADMIN_PASSWORD === process.env.DEMO_CLIENT_PASSWORD) {
  throw new Error('Las cuentas de demostración deben tener contraseñas diferentes.');
}

await connectDatabase();
const userIds = {};
for (const demo of demoUsers) {
  const passwordHash = await bcrypt.hash(process.env[demo.variable], 12);
  const user = await User.findOneAndUpdate(
    { correo: demo.correo },
    { $set: { nombre: demo.nombre, passwordHash, rol: demo.rol, activo: true } },
    { upsert: true, new: true, runValidators: true }
  );
  userIds[demo.rol] = user._id;
}

await VisitorRecord.deleteMany({ origen: 'demostracion' });
const records = [];
const today = new Date();
today.setUTCHours(12, 0, 0, 0);
for (let dayOffset = 60; dayOffset >= 1; dayOffset -= 1) {
  const day = new Date(today);
  day.setUTCDate(day.getUTCDate() - dayOffset);
  const date = day.toISOString().slice(0, 10);
  const weekday = day.getUTCDay();
  for (let hour = 7; hour <= 21; hour += 1) {
    const morning = Math.max(0, 8 - Math.abs(hour - 9) * 2);
    const lunch = Math.max(0, 12 - Math.abs(hour - 14) * 3);
    const evening = Math.max(0, 7 - Math.abs(hour - 18) * 2);
    const weekend = weekday === 0 || weekday === 6 ? 5 : 0;
    const variation = ((dayOffset * 7 + hour * 13) % 7) - 3;
    records.push({
      usuarioId: userIds.cliente,
      fecha: date,
      hora,
      personas: Math.max(0, 3 + morning + lunch + evening + weekend + variation),
      origen: 'demostracion'
    });
  }
}
// Conserva cualquier conteo manual ya guardado en el mismo periodo y evita duplicados.
const firstSeedDate = records[0].fecha;
const lastSeedDate = records[records.length - 1].fecha;
const manualRecords = await VisitorRecord.find({
  origen: 'captura',
  fecha: { $gte: firstSeedDate, $lte: lastSeedDate }
}).select('fecha hora').lean();
const manualSlots = new Set(manualRecords.map((record) => `${record.fecha}|${record.hora}`));
const safeDemoRecords = records.filter((record) => !manualSlots.has(`${record.fecha}|${record.hora}`));
await VisitorRecord.insertMany(safeDemoRecords);
console.log(`Cuentas de prueba y ${safeDemoRecords.length} registros sinteticos creados.`);
console.log(`${manualSlots.size} conteos manuales existentes se conservaron.`);
await mongoose.disconnect();
