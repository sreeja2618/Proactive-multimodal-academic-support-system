import { Router } from 'express';
import { getEvents, addEvent, deleteEvent, updateEvent } from '../controllers/eventsController';
import { requireAuth } from '../middleware/authMiddleware';
import { requireRole } from '../middleware/roleMiddleware';

const router = Router();

router.get('/', requireAuth, getEvents);
router.post('/', requireAuth, requireRole(['admin', 'faculty']), addEvent);
router.put('/:id', requireAuth, requireRole(['admin', 'faculty']), updateEvent);
router.delete('/:id', requireAuth, requireRole(['admin', 'faculty']), deleteEvent);

export default router;
