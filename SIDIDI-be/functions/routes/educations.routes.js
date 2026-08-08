const router = require('express').Router();

const asyncHandler = require('../public/javascripts/helper/asyncHandler');
const {
  loadCurrentUser,
  requireRole,
  verifyFirebaseToken,
} = require('../public/javascripts/middleware/auth.middleware');
const service = require('../public/javascripts/service/education.service');

const admin = [verifyFirebaseToken, asyncHandler(loadCurrentUser), requireRole('admin')];

router.get('/', asyncHandler(service.listEducations));
router.get('/:id', asyncHandler(service.getEducation));
router.post('/', ...admin, asyncHandler(service.createEducation));
router.put('/:id', ...admin, asyncHandler(service.updateEducation));
router.delete('/:id', ...admin, asyncHandler(service.deleteEducation));

module.exports = router;
