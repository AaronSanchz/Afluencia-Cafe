import mongoose from 'mongoose';

/** Abre la conexion con Atlas y evita iniciar una API que no puede guardar datos. */
export async function connectDatabase() {
  const uri = process.env.MONGODB_URI;
  if (!uri) throw new Error('Falta configurar MONGODB_URI en el archivo .env.');

  mongoose.set('strictQuery', true);
  await mongoose.connect(uri, { serverSelectionTimeoutMS: 10000 });
  console.log('MongoDB Atlas conectado.');
}
