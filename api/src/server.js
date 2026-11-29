import 'dotenv/config';
import { createApp } from './app.js';
import { connectDatabase } from './config/database.js';

const port = Number(process.env.PORT || 10000);
if (!process.env.JWT_SECRET || process.env.JWT_SECRET.length < 32) {
  throw new Error('JWT_SECRET debe configurarse con al menos 32 caracteres.');
}

await connectDatabase();
createApp().listen(port, '0.0.0.0', () => {
  console.log(`Afluencia Cafe API escuchando en el puerto ${port}.`);
});
