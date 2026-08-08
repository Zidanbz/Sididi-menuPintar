const router = require('express').Router();

const asyncHandler = require('../public/javascripts/helper/asyncHandler');
const {
  loadCurrentUser,
  requireRole,
  verifyFirebaseToken,
} = require('../public/javascripts/middleware/auth.middleware');
const {
  createBloodPressure,
  listBloodPressures,
} = require('../public/javascripts/service/healthLog.service');

router.use(verifyFirebaseToken, asyncHandler(loadCurrentUser), requireRole('responden'));
router.get('/', asyncHandler(listBloodPressures));
router.post('/', asyncHandler(createBloodPressure));

module.exports = router;
