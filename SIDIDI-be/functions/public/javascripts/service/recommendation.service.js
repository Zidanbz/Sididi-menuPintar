const { errorResponse, successResponse } = require('../DTO/response/apiResponse');
const {
  isPlainObject,
  normalizeString,
  validateRequiredString,
} = require('../helper/validation');
const { paginate } = require('../helper/pagination');
const masterDataRepo = require('../repo/masterData.repo');

const COLLECTION = 'recommendations';
const MEAL_CATEGORIES = ['sarapan', 'makan_siang', 'makan_malam', 'camilan'];

function optionalDate(value, label) {
  if (value === undefined || value === null || value === '') return { value: null };
  const date = new Date(value);
  return Number.isNaN(date.getTime())
    ? { error: `${label} tidak valid` }
    : { value: date };
}

function validate(body) {
  const errors = [
    validateRequiredString(body, 'title', 'Judul rekomendasi', { minLength: 3 }),
    validateRequiredString(body, 'description', 'Deskripsi rekomendasi', {
      minLength: 10,
    }),
  ].filter(Boolean);
  if (body.mealCategory && !MEAL_CATEGORIES.includes(body.mealCategory)) {
    errors.push('Kategori makan tidak valid');
  }
  if (body.items !== undefined && !Array.isArray(body.items)) {
    errors.push('Daftar item rekomendasi wajib berupa array');
  }
  const from = optionalDate(body.validFrom, 'Tanggal mulai');
  const to = optionalDate(body.validTo, 'Tanggal selesai');
  if (from.error) errors.push(from.error);
  if (to.error) errors.push(to.error);
  if (from.value && to.value && from.value > to.value) {
    errors.push('Tanggal selesai harus setelah tanggal mulai');
  }
  return errors;
}

function payload(body, adminUid) {
  return {
    title: normalizeString(body.title),
    description: normalizeString(body.description),
    mealCategory: body.mealCategory || null,
    items: (body.items || []).filter(isPlainObject),
    isActive: body.isActive !== false,
    validFrom: optionalDate(body.validFrom, '').value,
    validTo: optionalDate(body.validTo, '').value,
    updatedBy: adminUid,
  };
}

async function listRecommendations(req, res) {
  const now = Date.now();
  const milliseconds = (value) => {
    if (!value) return null;
    if (typeof value.toDate === 'function') return value.toDate().getTime();
    return new Date(value).getTime();
  };
  const recommendations = (await masterDataRepo.list(COLLECTION, 'isActive'))
    .filter((item) => !item.validFrom || milliseconds(item.validFrom) <= now)
    .filter((item) => !item.validTo || milliseconds(item.validTo) >= now);
  const search = normalizeString(req.query.search).toLowerCase();
  const filter = normalizeString(req.query.filter).toLowerCase();
  let filtered = recommendations;
  if (search) {
    filtered = filtered.filter((item) =>
      [
        item.title,
        item.description,
        item.mealCategory,
        ...(Array.isArray(item.items) ? item.items.map((entry) => entry.label || entry.name || entry.title) : []),
      ].join(' ').toLowerCase().includes(search),
    );
  }
  if (filter) {
    filtered = filtered.filter((item) => String(item.mealCategory || '').toLowerCase() === filter);
  }
  const paged = paginate(filtered, req.query, {
    defaultLimit: filtered.length || 25,
    maxLimit: 100,
  });
  return successResponse(res, 'Berhasil mengambil rekomendasi aktif', {
    recommendations: paged.data,
    pagination: paged.pagination,
  });
}

async function createRecommendation(req, res) {
  const body = isPlainObject(req.body) ? req.body : {};
  const errors = validate(body);
  if (errors.length > 0) return errorResponse(res, errors[0], 400);
  const recommendation = await masterDataRepo.create(COLLECTION, {
    ...payload(body, req.auth.uid),
    createdBy: req.auth.uid,
  });
  return successResponse(res, 'Rekomendasi berhasil dibuat', { recommendation }, 201);
}

async function updateRecommendation(req, res) {
  const existing = await masterDataRepo.findById(COLLECTION, req.params.id);
  if (!existing) return errorResponse(res, 'Rekomendasi tidak ditemukan', 404);
  const body = isPlainObject(req.body) ? req.body : {};
  const errors = validate(body);
  if (errors.length > 0) return errorResponse(res, errors[0], 400);
  const recommendation = await masterDataRepo.update(
    COLLECTION,
    req.params.id,
    payload(body, req.auth.uid),
  );
  return successResponse(res, 'Rekomendasi berhasil diperbarui', { recommendation });
}

async function deleteRecommendation(req, res) {
  const existing = await masterDataRepo.findById(COLLECTION, req.params.id);
  if (!existing) return errorResponse(res, 'Rekomendasi tidak ditemukan', 404);
  const recommendation = await masterDataRepo.update(COLLECTION, req.params.id, {
    isActive: false,
    updatedBy: req.auth.uid,
  });
  return successResponse(res, 'Rekomendasi berhasil dinonaktifkan', { recommendation });
}

module.exports = {
  createRecommendation,
  deleteRecommendation,
  listRecommendations,
  updateRecommendation,
};
