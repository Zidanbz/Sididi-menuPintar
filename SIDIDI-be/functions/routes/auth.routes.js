const router = require('express').Router();

const asyncHandler = require('../public/javascripts/helper/asyncHandler');
const { verifyFirebaseToken } = require('../public/javascripts/middleware/auth.middleware');
const {
  getCurrentUser,
  loginCurrentUser,
  registerCurrentUser,
} = require('../public/javascripts/service/auth.service');

router.post('/register', verifyFirebaseToken, asyncHandler(registerCurrentUser));
router.post('/login', verifyFirebaseToken, asyncHandler(loginCurrentUser));
router.get('/me', verifyFirebaseToken, asyncHandler(getCurrentUser));

module.exports = router;
