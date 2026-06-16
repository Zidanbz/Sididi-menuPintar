const { errorResponse, successResponse } = require('../DTO/response/apiResponse');
const userRepo = require('../repo/user.repo');
const {
  isPlainObject,
  normalizeString,
  toNumber,
  validateNumberRange,
  validateRequiredString,
} = require('../helper/validation');

function validateBaseline(body) {
  const errors = [
    validateNumberRange(body, 'age', 'Umur', 35, 60),
    validateNumberRange(body, 'heightCm', 'Tinggi badan', 120, 200),
    validateNumberRange(body, 'baselineWeightKg', 'Berat badan awal', 30, 200),
    validateNumberRange(body, 'baselineSystolic', 'Sistolik awal', 70, 250),
    validateNumberRange(body, 'baselineDiastolic', 'Diastolik awal', 40, 160),
  ].filter(Boolean);

  const systolic = toNumber(body.baselineSystolic);
  const diastolic = toNumber(body.baselineDiastolic);

  if (Number.isFinite(systolic) && Number.isFinite(diastolic) && systolic <= diastolic) {
    errors.push('Sistolik harus lebih besar dari diastolik');
  }

  return errors;
}

async function completeBaseline(req, res) {
  const body = isPlainObject(req.body) ? req.body : {};
  const errors = validateBaseline(body);

  if (errors.length > 0) {
    return errorResponse(res, errors[0], 400);
  }

  const existingUser = await userRepo.findByUid(req.auth.uid);

  if (!existingUser) {
    return errorResponse(res, 'Profil user belum terdaftar', 404);
  }

  if (existingUser.role !== 'responden') {
    return errorResponse(res, 'Baseline hanya untuk responden', 403);
  }

  const user = await userRepo.updateBaseline(req.auth.uid, {
    age: Math.round(toNumber(body.age)),
    heightCm: toNumber(body.heightCm),
    baselineWeightKg: toNumber(body.baselineWeightKg),
    baselineSystolic: Math.round(toNumber(body.baselineSystolic)),
    baselineDiastolic: Math.round(toNumber(body.baselineDiastolic)),
  });

  return successResponse(res, 'Baseline penelitian berhasil dilengkapi', { user });
}

async function updateProfile(req, res) {
  const body = isPlainObject(req.body) ? req.body : {};
  const errors = [
    validateRequiredString(body, 'fullName', 'Nama lengkap', { minLength: 2 }),
    validateNumberRange(body, 'age', 'Umur', 35, 60),
    validateNumberRange(body, 'heightCm', 'Tinggi badan', 120, 200),
  ].filter(Boolean);

  if (errors.length > 0) {
    return errorResponse(res, errors[0], 400);
  }

  const existingUser = await userRepo.findByUid(req.auth.uid);
  if (!existingUser) return errorResponse(res, 'Profil user belum terdaftar', 404);
  if (existingUser.role !== 'responden') {
    return errorResponse(res, 'Profil ini hanya untuk responden', 403);
  }

  const user = await userRepo.updateProfile(req.auth.uid, {
    fullName: normalizeString(body.fullName),
    age: Math.round(toNumber(body.age)),
    heightCm: toNumber(body.heightCm),
  });

  return successResponse(res, 'Profil responden berhasil diperbarui', { user });
}

module.exports = {
  completeBaseline,
  updateProfile,
};
