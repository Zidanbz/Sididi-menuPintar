const { successResponse, errorResponse } = require('../DTO/response/apiResponse');
const { daysInclusive, inRange, parseRange } = require('../helper/dateRange');
const { paginate } = require('../helper/pagination');
const researchRepo = require('../repo/research.repo');
const userRepo = require('../repo/user.repo');

function average(values) {
  if (values.length === 0) return null;
  return Math.round(values.reduce((sum, value) => sum + value, 0) / values.length);
}

function scoreFor(user, logs, pressures, weights, range) {
  const foodDays = new Set(
    logs
      .filter((log) => log.userId === user.uid)
      .filter((log) => inRange(log.logDate, range.startDate, range.endDate))
      .map((log) => log.logDate),
  ).size;
  const expectedDays = daysInclusive(range.startDate, range.endDate);
  const bloodPressureUpdated = pressures.some(
    (item) =>
      item.userId === user.uid &&
      inRange(item.measuredDate, range.startDate, range.endDate),
  );
  const weightUpdated = weights.some(
    (item) =>
      item.userId === user.uid &&
      inRange(item.measuredDate, range.startDate, range.endDate),
  );
  const scorePercent = Math.round(
    Math.min(foodDays / expectedDays, 1) * 70 +
      (bloodPressureUpdated ? 20 : 0) +
      (weightUpdated ? 10 : 0),
  );
  const status =
    scorePercent >= 80 ? 'baik' : scorePercent >= 50 ? 'perlu_perhatian' : 'tidak_aktif';

  return {
    userId: user.uid,
    fullName: user.fullName,
    periodStart: range.startDate,
    periodEnd: range.endDate,
    foodLogDays: foodDays,
    expectedFoodLogDays: expectedDays,
    bloodPressureUpdated,
    weightUpdated,
    scorePercent,
    status,
  };
}

async function analyticsData(range) {
  const [respondents, logs, pressures, weights] = await Promise.all([
    userRepo.listRespondents(),
    researchRepo.listCollection('daily_food_logs'),
    researchRepo.listCollection('blood_pressures'),
    researchRepo.listCollection('weight_logs'),
  ]);
  const filteredLogs = logs.filter((log) => inRange(log.logDate, range.startDate, range.endDate));
  const filteredPressures = pressures.filter((item) =>
    inRange(item.measuredDate, range.startDate, range.endDate),
  );
  const filteredWeights = weights.filter((item) =>
    inRange(item.measuredDate, range.startDate, range.endDate),
  );
  const compliance = respondents.map((user) =>
    scoreFor(user, logs, pressures, weights, range),
  );
  return {
    respondents,
    logs: filteredLogs,
    pressures: filteredPressures,
    weights: filteredWeights,
    compliance,
  };
}

async function statistics(req, res) {
  const range = parseRange(req.query, 30);
  if (range.error) return errorResponse(res, range.error, 400);
  const data = await analyticsData(range);
  const sodium = data.logs.map((log) => Number(log.totals?.sodiumMg || 0));
  const sugar = data.logs.map((log) => Number(log.totals?.sugarGram || 0));
  return successResponse(res, 'Berhasil mengambil statistik penelitian', {
    range,
    statistics: {
      totalRespondents: data.respondents.length,
      activeRespondents: data.compliance.filter((item) => item.status !== 'tidak_aktif').length,
      needsFollowUp: data.compliance.filter((item) => item.status !== 'baik').length,
      averageCompliance: average(data.compliance.map((item) => item.scorePercent)),
      averageSystolic: average(data.pressures.map((item) => Number(item.systolic))),
      averageDiastolic: average(data.pressures.map((item) => Number(item.diastolic))),
      averageSodiumMg: average(sodium),
      averageSugarGram: average(sugar),
      foodLogCount: data.logs.length,
      bloodPressureCount: data.pressures.length,
      weightLogCount: data.weights.length,
    },
  });
}

async function compliance(req, res) {
  const range = parseRange(req.query, 7);
  if (range.error) return errorResponse(res, range.error, 400);
  const data = await analyticsData(range);
  const scores = await Promise.all(data.compliance.map(researchRepo.saveCompliance));
  return successResponse(res, 'Skor kepatuhan berhasil dihitung', { range, scores });
}

function timestampValue(value) {
  if (!value) return '';
  if (typeof value === 'string') return value;
  if (typeof value.toDate === 'function') return value.toDate().toISOString();
  return new Date(value).toISOString();
}

async function activityLogs(req, res) {
  const range = parseRange(req.query, 7);
  if (range.error) return errorResponse(res, range.error, 400);
  const data = await analyticsData(range);
  const users = new Map(data.respondents.map((user) => [user.uid, user.fullName]));
  const activities = [
    ...data.logs.map((item) => ({
      type: 'food_log',
      userId: item.userId,
      fullName: users.get(item.userId) || 'Responden',
      date: item.logDate,
      detail: item.mealCategory,
      createdAt: timestampValue(item.createdAt),
    })),
    ...data.pressures.map((item) => ({
      type: 'blood_pressure',
      userId: item.userId,
      fullName: users.get(item.userId) || 'Responden',
      date: item.measuredDate,
      detail: `${item.systolic}/${item.diastolic} mmHg`,
      createdAt: timestampValue(item.createdAt),
    })),
    ...data.weights.map((item) => ({
      type: 'weight',
      userId: item.userId,
      fullName: users.get(item.userId) || 'Responden',
      date: item.measuredDate,
      detail: `${item.weightKg} kg`,
      createdAt: timestampValue(item.createdAt),
    })),
  ].sort((left, right) => right.date.localeCompare(left.date));
  const paged = paginate(activities, req.query, { defaultLimit: 25, maxLimit: 100 });
  return successResponse(res, 'Berhasil mengambil log aktivitas', {
    range,
    activities: paged.data,
    pagination: paged.pagination,
  });
}

function csvCell(value) {
  return `"${String(value ?? '').replaceAll('"', '""')}"`;
}

async function exportResearch(req, res) {
  const range = parseRange(req.query, 30);
  if (range.error) return errorResponse(res, range.error, 400);
  const data = await analyticsData(range);
  const rows = [
    ['uid', 'nama', 'status', 'kepatuhan', 'hari_catat_makanan', 'update_tekanan_darah', 'update_berat'],
    ...data.compliance.map((item) => [
      item.userId,
      item.fullName,
      item.status,
      item.scorePercent,
      item.foodLogDays,
      item.bloodPressureUpdated,
      item.weightUpdated,
    ]),
  ];
  const csv = rows.map((row) => row.map(csvCell).join(',')).join('\n');
  res.setHeader('Content-Type', 'text/csv; charset=utf-8');
  res.setHeader(
    'Content-Disposition',
    `attachment; filename="sididi-${range.startDate}-${range.endDate}.csv"`,
  );
  return res.status(200).send(csv);
}

module.exports = {
  activityLogs,
  compliance,
  exportResearch,
  statistics,
};
