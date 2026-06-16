const router = require('express').Router();

const asyncHandler = require('../public/javascripts/helper/asyncHandler');
const {
  loadCurrentUser,
  requireRole,
  verifyFirebaseToken,
} = require('../public/javascripts/middleware/auth.middleware');
const {
  completeBaseline,
  updateProfile,
} = require('../public/javascripts/service/user.service');
const { homeSummary } = require('../public/javascripts/service/homeSummary.service');

router.put('/me/baseline', verifyFirebaseToken, asyncHandler(completeBaseline));
router.put('/me/profile', verifyFirebaseToken, asyncHandler(updateProfile));
router.get(
  '/me/home-summary',
  verifyFirebaseToken,
  asyncHandler(loadCurrentUser),
  requireRole('responden'),
  asyncHandler(homeSummary),
);

module.exports = router;
