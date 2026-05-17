import { Router } from 'express';
import { getTables, updateTableStatus } from '../controllers/table.controller';

const router = Router();

router.get('/', getTables);
router.put('/:id/status', updateTableStatus);

export default router;
