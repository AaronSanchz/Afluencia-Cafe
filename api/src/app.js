import express from 'express';
import cors from 'cors';
import helmet from 'helmet';
import authRoutes from './modules/auth/authRoutes.js';
import userRoutes from './modules/users/userRoutes.js';
import visitorRoutes from './modules/visitors/visitorRoutes.js';
import predictionRoutes from './modules/predictions/predictionRoutes.js';
import statisticsRoutes from './modules/statistics/statisticsRoutes.js';
import { handleError, notFound } from './middleware/errors.js';

export function createApp() {
  const app = express();
  const configuredOrigins = (process.env.CORS_ORIGIN || '*').split(',').map((value) => value.trim());
  app.disable('x-powered-by');
  app.use(helmet());
  app.use(cors({ origin: configuredOrigins.includes('*') ? true : configuredOrigins }));
  app.use(express.json({ limit: '20kb' }));

  app.get('/api/health', (req, res) => res.json({ estado: 'disponible', servicio: 'Afluencia Cafe API' }));
  app.use('/api/auth', authRoutes);
  app.use('/api/usuarios', userRoutes);
  app.use('/api/registros', visitorRoutes);
  app.use('/api/predicciones', predictionRoutes);
  app.use('/api/estadisticas', statisticsRoutes);
  app.use(notFound);
  app.use(handleError);
  return app;
}
