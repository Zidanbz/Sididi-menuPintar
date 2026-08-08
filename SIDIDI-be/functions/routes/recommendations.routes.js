const router = require('express').Router();

const asyncHandler = require('../public/javascripts/helper/asyncHandler');
const {
  loadCurrentUser,
  requireRole,
  verifyFirebaseToken,
} = require('../public/javascripts/middleware/auth.middleware');
const service = require('../public/javascripts/service/recommendation.service');

const admin = [verifyFirebaseToken, asyncHandler(loadCurrentUser), requireRole('admin')];

router.get('/', asyncHandler(service.listRecommendations));
router.post('/', ...admin, asyncHandler(service.createRecommendation));
router.put('/:id', ...admin, asyncHandler(service.updateRecommendation));
router.delete('/:id', ...admin, asyncHandler(service.deleteRecommendation));

module.exports = router;
