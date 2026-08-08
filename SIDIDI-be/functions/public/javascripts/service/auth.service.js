const { errorResponse, successResponse } = require('../DTO/response/apiResponse');
const userRepo = require('../repo/user.repo');
const {
  isPlainObject,
  normalizeString,
  validateOptionalString,
  validateRequiredString,
} = require('../helper/validation');

async function registerCurrentUser(req, res) {
  const body = isPlainObject(req.body) ? req.body : {};
  const errors = [
    validateRequiredString(body, 'fullName', 'Nama lengkap', { minLength: 2 }),
    validateOptionalString(body, 'phoneNumber', 'Nomor telepon'),
  ].filter(Boolean);

  if (errors.length > 0) {
    return errorResponse(res, errors[0], 400);
  }

  if (!req.auth.email) {
    return errorResponse(res, 'Email Firebase wajib tersedia', 400);
  }

  const existingUser = await userRepo.findByUid(req.auth.uid);

  if (existingUser) {
    const user = await userRepo.updateLastLogin(req.auth.uid);
    return successResponse(res, 'Profil sudah terdaftar', { user });
  }

  const user = await userRepo.createUser({
    uid: req.auth.uid,
    email: req.auth.email,
    fullName: normalizeString(body.fullName),
    phoneNumber: normalizeString(body.phoneNumber) || null,
    role: 'responden',
  });

  return successResponse(res, 'Registrasi profil berhasil', { user }, 201);
}

async function getCurrentUser(req, res) {
  const user = await userRepo.findByUid(req.auth.uid);

  if (!user) {
    return errorResponse(res, 'Profil user belum terdaftar', 404);
  }

  return successResponse(res, 'Berhasil mengambil profil', { user });
}

async function loginCurrentUser(req, res) {
  const existingUser = await userRepo.findByUid(req.auth.uid);

  if (!existingUser) {
    return errorResponse(res, 'Profil user belum terdaftar', 404);
  }

  const user = await userRepo.updateLastLogin(req.auth.uid);

  return successResponse(res, 'Login berhasil', { user });
}

module.exports = {
  getCurrentUser,
  loginCurrentUser,
  registerCurrentUser,
};
