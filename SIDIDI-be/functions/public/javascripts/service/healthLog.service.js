const { errorResponse, successResponse } = require('../DTO/response/apiResponse');
const { isPlainObject, normalizeString, toNumber, validateNumberRange } = require('../helper/validation');
const healthLogRepo = require('../repo/healthLog.repo');

function measuredAt(body) {
  const value = normalizeString(body.measuredAt) || new Date().toISOString();
  return Number.isNaN(Date.parse(value)) ? null : value;
}

async function listBloodPressures(req, res) {
  const entries = await healthLogRepo.listByUser(
    'blood_pressures',
    req.auth.uid,
    'measuredAt',
  );
  return successResponse(res, 'Berhasil mengambil riwayat tekanan darah', {
    bloodPressures: entries,
  });
}

async function createBloodPressure(req, res) {
  const body = isPlainObject(req.body) ? req.body : {};
  const errors = [
    validateNumberRange(body, 'systolic', 'Sistolik', 70, 250),
    validateNumberRange(body, 'diastolic', 'Diastolik', 40, 160),
  ].filter(Boolean);
  const timestamp = measuredAt(body);
  if (!timestamp) errors.push('Waktu pengukuran tidak valid');

  const systolic = Math.round(toNumber(body.systolic));
  const diastolic = Math.round(toNumber(body.diastolic));
  if (Number.isFinite(systolic) && Number.isFinite(diastolic) && systolic <= diastolic) {
    errors.push('Sistolik harus lebih besar dari diastolik');
  }
  if (body.pulseBpm !== undefined) {
    const pulseError = validateNumberRange(body, 'pulseBpm', 'Denyut nadi', 30, 220);
    if (pulseError) errors.push(pulseError);
  }
  if (errors.length > 0) return errorResponse(res, errors[0], 400);

  const bloodPressure = await healthLogRepo.create('blood_pressures', {
    userId: req.auth.uid,
    systolic,
    diastolic,
    pulseBpm: body.pulseBpm === undefined ? null : Math.round(toNumber(body.pulseBpm)),
    measuredAt: timestamp,
    measuredDate: timestamp.slice(0, 10),
    notes: normalizeString(body.notes),
  });
  return successResponse(res, 'Tekanan darah berhasil disimpan', { bloodPressure }, 201);
}

async function listWeightLogs(req, res) {
  const entries = await healthLogRepo.listByUser(
    'weight_logs',
    req.auth.uid,
    'measuredAt',
  );
  return successResponse(res, 'Berhasil mengambil riwayat berat badan', {
    weightLogs: entries,
  });
}

async function createWeightLog(req, res) {
  const body = isPlainObject(req.body) ? req.body : {};
  const errors = [validateNumberRange(body, 'weightKg', 'Berat badan', 30, 250)]
    .filter(Boolean);
  const timestamp = measuredAt(body);
  if (!timestamp) errors.push('Waktu pengukuran tidak valid');
  if (errors.length > 0) return errorResponse(res, errors[0], 400);

  const weightLog = await healthLogRepo.create('weight_logs', {
    userId: req.auth.uid,
    weightKg: toNumber(body.weightKg),
    measuredAt: timestamp,
    measuredDate: timestamp.slice(0, 10),
    notes: normalizeString(body.notes),
  });
  return successResponse(res, 'Berat badan berhasil disimpan', { weightLog }, 201);
}

module.exports = {
  createBloodPressure,
  createWeightLog,
  listBloodPressures,
  listWeightLogs,
};
