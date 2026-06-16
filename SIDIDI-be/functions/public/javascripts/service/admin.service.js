const { getFirestore } = require('../config/firebase');
const { errorResponse, successResponse } = require('../DTO/response/apiResponse');
const healthLogRepo = require('../repo/healthLog.repo');
const dailyFoodLogRepo = require('../repo/dailyFoodLog.repo');
const researchRepo = require('../repo/research.repo');
const userRepo = require('../repo/user.repo');
const { isPlainObject } = require('../helper/validation');

async function dashboardSummary(req, res) {
  const db = getFirestore();
  const [respondents, foodLogs, bloodPressures] = await Promise.all([
    userRepo.listRespondents(),
    db.collection('daily_food_logs').get(),
    db.collection('blood_pressures').get(),
  ]);

  const activeRespondents = respondents.filter((user) => user.isActive);
  const pressureValues = bloodPressures.docs.map((document) => document.data());
  const average = (field) => {
    if (pressureValues.length === 0) return null;
    return Math.round(
      pressureValues.reduce((total, value) => total + Number(value[field] || 0), 0) /
        pressureValues.length,
    );
  };

  return successResponse(res, 'Berhasil mengambil ringkasan admin', {
    summary: {
      totalRespondents: respondents.length,
      activeRespondents: activeRespondents.length,
      totalFoodLogs: foodLogs.size,
      totalBloodPressureLogs: bloodPressures.size,
      averageSystolic: average('systolic'),
      averageDiastolic: average('diastolic'),
    },
  });
}

async function listRespondents(req, res) {
  let respondents = await userRepo.listRespondents();
  const search = String(req.query.search || '').trim().toLowerCase();
  if (search) {
    respondents = respondents.filter(
      (user) =>
        user.fullName.toLowerCase().includes(search) ||
        user.email.toLowerCase().includes(search),
    );
  }
  if (req.query.status === 'active') {
    respondents = respondents.filter((user) => user.isActive);
  } else if (req.query.status === 'inactive') {
    respondents = respondents.filter((user) => !user.isActive);
  }
  const requestedPage = Number.parseInt(req.query.page, 10);
  const requestedLimit = Number.parseInt(req.query.limit, 10);
  const page = Number.isFinite(requestedPage) && requestedPage > 0 ? requestedPage : 1;
  const limit =
    Number.isFinite(requestedLimit) && requestedLimit > 0
      ? Math.min(requestedLimit, 100)
      : 25;
  const total = respondents.length;
  respondents = respondents.slice((page - 1) * limit, page * limit);
  return successResponse(res, 'Berhasil mengambil daftar responden', {
    respondents,
    pagination: { page, limit, total, totalPages: Math.ceil(total / limit) },
  });
}

async function respondentDetail(req, res) {
  const respondent = await userRepo.findByUid(req.params.uid);
  if (!respondent || respondent.role !== 'responden') {
    return errorResponse(res, 'Responden tidak ditemukan', 404);
  }

  const [bloodPressures, weightLogs, foodLogs, complianceScores] = await Promise.all([
    healthLogRepo.listByUser('blood_pressures', respondent.uid, 'measuredAt'),
    healthLogRepo.listByUser('weight_logs', respondent.uid, 'measuredAt'),
    dailyFoodLogRepo.listByUser(respondent.uid),
    researchRepo.listCollection('compliance_scores'),
  ]);
  return successResponse(res, 'Berhasil mengambil detail responden', {
    respondent,
    bloodPressures,
    weightLogs,
    foodLogs,
    complianceScores: complianceScores.filter((score) => score.userId === respondent.uid),
  });
}

async function updateUserAccess(req, res) {
  const user = await userRepo.findByUid(req.params.uid);
  if (!user) return errorResponse(res, 'User tidak ditemukan', 404);

  const body = isPlainObject(req.body) ? req.body : {};
  const fields = {};
  if (body.role !== undefined) {
    if (!['admin', 'responden'].includes(body.role)) {
      return errorResponse(res, 'Role user tidak valid', 400);
    }
    fields.role = body.role;
  }
  if (body.isActive !== undefined) {
    if (typeof body.isActive !== 'boolean') {
      return errorResponse(res, 'Status aktif wajib berupa boolean', 400);
    }
    fields.isActive = body.isActive;
  }
  if (Object.keys(fields).length === 0) {
    return errorResponse(res, 'Role atau status aktif wajib dikirim', 400);
  }
  if (req.params.uid === req.auth.uid && fields.isActive === false) {
    return errorResponse(res, 'Admin tidak dapat menonaktifkan akun sendiri', 400);
  }

  const updatedUser = await userRepo.updateAdminFields(req.params.uid, fields);
  return successResponse(res, 'Akses user berhasil diperbarui', { user: updatedUser });
}

module.exports = {
  dashboardSummary,
  listRespondents,
  respondentDetail,
  updateUserAccess,
};
