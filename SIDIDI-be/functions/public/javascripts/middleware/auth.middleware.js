const admin = require('firebase-admin');

const { initializeFirebase } = require('../config/firebase');
const { errorResponse } = require('../DTO/response/apiResponse');
const userRepo = require('../repo/user.repo');

async function verifyFirebaseToken(req, res, next) {
  const authHeader = req.headers.authorization || '';
  const [scheme, token] = authHeader.split(' ');

  if (scheme !== 'Bearer' || !token) {
    return errorResponse(res, 'Token autentikasi wajib dikirim', 401);
  }

  try {
    initializeFirebase();
    const decodedToken = await admin.auth().verifyIdToken(token);

    req.auth = {
      uid: decodedToken.uid,
      email: decodedToken.email || null,
      name: decodedToken.name || null,
      token: decodedToken,
    };

    return next();
  } catch (error) {
    return errorResponse(res, 'Token autentikasi tidak valid', 401);
  }
}

async function loadCurrentUser(req, res, next) {
  const user = await userRepo.findByUid(req.auth.uid);

  if (!user || !user.isActive) {
    return errorResponse(res, 'Profil user tidak ditemukan atau tidak aktif', 403);
  }

  req.user = user;
  return next();
}

function requireRole(allowedRoles) {
  const roles = Array.isArray(allowedRoles) ? allowedRoles : [allowedRoles];

  return function roleMiddleware(req, res, next) {
    if (!req.user || !roles.includes(req.user.role)) {
      return errorResponse(res, 'Akses tidak diizinkan', 403);
    }

    return next();
  };
}

module.exports = {
  loadCurrentUser,
  requireRole,
  verifyFirebaseToken,
};
