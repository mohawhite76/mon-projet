import express from 'express';
import * as reviewController from '../controllers/reviewController.js';
import { authenticateToken } from '../middlewares/auth.js';
import { body } from 'express-validator';
import { validateRequest, idValidation } from '../utils/validators.js';

const router = express.Router();

router.post('/', authenticateToken, [
  body('tripId').isUUID(),
  body('reviewedUserId').isUUID(),
  body('rating').isInt({ min: 1, max: 5 }),
  body('comment').optional().trim().isLength({ max: 500 }),
  validateRequest
], reviewController.createReview);

router.get('/user/:userId', reviewController.getUserReviews);

router.get('/trip/:tripId', reviewController.getTripReviews);

router.delete('/:reviewId', authenticateToken, reviewController.deleteReview);

export default router;
