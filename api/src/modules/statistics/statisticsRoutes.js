import { Router } from 'express';
import { authenticate, requireAdmin } from '../../middleware/authenticate.js';
import { getStatistics } from './statisticsController.js';

const router = Router();
router.use(authenticate, requireAdmin);
router.get('/', getStatistics);
export default router;
