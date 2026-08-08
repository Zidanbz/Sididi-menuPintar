const router = require('express').Router();

const asyncHandler = require('../public/javascripts/helper/asyncHandler');
const {
  loadCurrentUser,
  requireRole,
  verifyFirebaseToken,
} = require('../public/javascripts/middleware/auth.middleware');
const {
  createFood,
  deleteFood,
  listFoods,
  updateFood,
} = require('../public/javascripts/service/food.service');

router.get('/', asyncHandler(listFoods));
router.post(
  '/',
  verifyFirebaseToken,
  asyncHandler(loadCurrentUser),
  requireRole('admin'),
  asyncHandler(createFood),
);
router.put(
  '/:id',
  verifyFirebaseToken,
  asyncHandler(loadCurrentUser),
  requireRole('admin'),
  asyncHandler(updateFood),
);
router.delete(
  '/:id',
  verifyFirebaseToken,
  asyncHandler(loadCurrentUser),
  requireRole('admin'),
  asyncHandler(deleteFood),
);

module.exports = router;
