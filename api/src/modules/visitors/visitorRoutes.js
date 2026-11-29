import { Router } from 'express';
import { authenticate } from '../../middleware/authenticate.js';
import { createVisitorRecord, getVisitorRecord, listVisitorRecords } from './visitorController.js';

const router = Router();
router.use(authenticate);
router.get('/', listVisitorRecords);
router.get('/:id', getVisitorRecord);
router.post('/', createVisitorRecord);
export default router;
