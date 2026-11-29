import { Router } from 'express';
import { authenticate } from '../../middleware/authenticate.js';
import { createPrediction } from './predictionController.js';

const router = Router();
router.use(authenticate);
router.post('/', createPrediction);
export default router;
