import { Router } from 'express';
import {
  getNotifications,
  readNotification,
  readAllNotifications,
} from '../controllers/notification.controller';

const router = Router();

router.get('/', getNotifications);
router.put('/read-all', readAllNotifications);
router.put('/:id/read', readNotification);

export default router;
