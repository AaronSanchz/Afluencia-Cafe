import { Router } from 'express';
import { authenticate, requireAdmin } from '../../middleware/authenticate.js';
import { createClient, listUsers, promoteClient } from './userController.js';

const router = Router();
router.use(authenticate, requireAdmin);
router.get('/', listUsers);
router.post('/', createClient);
router.patch('/:id/promote', promoteClient);
export default router;
