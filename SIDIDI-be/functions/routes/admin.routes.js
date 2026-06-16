const router = require('express').Router();

const asyncHandler = require('../public/javascripts/helper/asyncHandler');
const {
  loadCurrentUser,
  requireRole,
  verifyFirebaseToken,
} = require('../public/javascripts/middleware/auth.middleware');
const {
  dashboardSummary,
  listRespondents,
  respondentDetail,
  updateUserAccess,
} = require('../public/javascripts/service/admin.service');
const analytics = require('../public/javascripts/service/analytics.service');
const { createUploadUrl } = require('../public/javascripts/service/upload.service');

router.use(verifyFirebaseToken, asyncHandler(loadCurrentUser), requireRole('admin'));
router.get('/dashboard-summary', asyncHandler(dashboardSummary));
router.get('/respondents', asyncHandler(listRespondents));
router.get('/respondents/:uid', asyncHandler(respondentDetail));
router.patch('/users/:uid/access', asyncHandler(updateUserAccess));
router.get('/statistics', asyncHandler(analytics.statistics));
router.post('/compliance/recalculate', asyncHandler(analytics.compliance));
router.get('/activities', asyncHandler(analytics.activityLogs));
router.get('/export', asyncHandler(analytics.exportResearch));
router.post('/uploads/signed-url', asyncHandler(createUploadUrl));

module.exports = router;
