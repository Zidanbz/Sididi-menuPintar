const router = require('express').Router();

const asyncHandler = require('../public/javascripts/helper/asyncHandler');
const {
  loadCurrentUser,
  requireRole,
  verifyFirebaseToken,
} = require('../public/javascripts/middleware/auth.middleware');
const {
  createWeightLog,
  listWeightLogs,
} = require('../public/javascripts/service/healthLog.service');

router.use(verifyFirebaseToken, asyncHandler(loadCurrentUser), requireRole('responden'));
router.get('/', asyncHandler(listWeightLogs));
router.post('/', asyncHandler(createWeightLog));

module.exports = router;
