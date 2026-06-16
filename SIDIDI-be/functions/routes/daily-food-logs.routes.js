const router = require('express').Router();

const asyncHandler = require('../public/javascripts/helper/asyncHandler');
const {
  loadCurrentUser,
  requireRole,
  verifyFirebaseToken,
} = require('../public/javascripts/middleware/auth.middleware');
const {
  createLog,
  deleteLog,
  detectPhoto,
  listLogs,
  updateLog,
} = require('../public/javascripts/service/dailyFoodLog.service');

router.use(verifyFirebaseToken, asyncHandler(loadCurrentUser), requireRole('responden'));
router.get('/', asyncHandler(listLogs));
router.post('/detect-photo', asyncHandler(detectPhoto));
router.post('/', asyncHandler(createLog));
router.put('/:id', asyncHandler(updateLog));
router.delete('/:id', asyncHandler(deleteLog));

module.exports = router;
