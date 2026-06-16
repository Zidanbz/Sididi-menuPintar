const { successResponse } = require('../DTO/response/apiResponse');
const dailyFoodLogRepo = require('../repo/dailyFoodLog.repo');
const healthLogRepo = require('../repo/healthLog.repo');
const masterDataRepo = require('../repo/masterData.repo');

async function homeSummary(req, res) {
  const date = String(req.query.date || new Date().toISOString().slice(0, 10));
  const [logs, pressures, weights, recommendations, educations] = await Promise.all([
    dailyFoodLogRepo.listByUser(req.auth.uid, date),
    healthLogRepo.listByUser('blood_pressures', req.auth.uid, 'measuredAt', 1),
    healthLogRepo.listByUser('weight_logs', req.auth.uid, 'measuredAt', 1),
    masterDataRepo.list('recommendations', 'isActive'),
    masterDataRepo.list('educations', 'isPublished'),
  ]);
  const totals = logs.reduce(
    (result, log) => ({
      caloriesKcal: result.caloriesKcal + Number(log.totals?.caloriesKcal || 0),
      sodiumMg: result.sodiumMg + Number(log.totals?.sodiumMg || 0),
      sugarGram: result.sugarGram + Number(log.totals?.sugarGram || 0),
    }),
    { caloriesKcal: 0, sodiumMg: 0, sugarGram: 0 },
  );
  return successResponse(res, 'Berhasil mengambil ringkasan beranda', {
    date,
    totals,
    foodLogs: logs,
    latestBloodPressure: pressures[0] || null,
    latestWeight: weights[0] || null,
    recommendations: recommendations.slice(0, 5),
    educations: educations.slice(0, 5),
  });
}

module.exports = { homeSummary };
