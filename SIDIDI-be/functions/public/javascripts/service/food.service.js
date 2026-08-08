const { errorResponse, successResponse } = require('../DTO/response/apiResponse');
const {
  isPlainObject,
  normalizeString,
  toNumber,
  validateNumberRange,
  validateRequiredString,
} = require('../helper/validation');
const foodRepo = require('../repo/food.repo');
const { paginate } = require('../helper/pagination');

const CATEGORIES = [
  'makanan_pokok',
  'lauk',
  'sayur',
  'buah',
  'minuman',
  'camilan',
];

function validateFood(body) {
  const errors = [
    validateRequiredString(body, 'name', 'Nama makanan', { minLength: 2 }),
    validateRequiredString(body, 'servingLabel', 'Label porsi'),
    validateRequiredString(body, 'servingUnit', 'Satuan porsi'),
    validateNumberRange(body, 'servingSize', 'Ukuran porsi', 0.01, 10000),
    validateNumberRange(body, 'caloriesKcal', 'Kalori', 0, 5000),
    validateNumberRange(body, 'sodiumMg', 'Natrium', 0, 50000),
    validateNumberRange(body, 'sugarGram', 'Gula', 0, 1000),
  ].filter(Boolean);
  if (!CATEGORIES.includes(body.category)) errors.push('Kategori makanan tidak valid');
  return errors;
}

function foodPayload(body, adminUid) {
  return {
    name: normalizeString(body.name),
    category: body.category,
    servingLabel: normalizeString(body.servingLabel),
    servingSize: toNumber(body.servingSize),
    servingUnit: normalizeString(body.servingUnit),
    caloriesKcal: Math.round(toNumber(body.caloriesKcal)),
    sodiumMg: Math.round(toNumber(body.sodiumMg)),
    sugarGram: toNumber(body.sugarGram),
    isActive: body.isActive !== false,
    updatedBy: adminUid,
  };
}

async function listFoods(req, res) {
  let foods = await foodRepo.listActive();
  const search = normalizeString(req.query.search).toLowerCase();
  const filter = normalizeString(req.query.filter).toLowerCase();
  if (search) {
    foods = foods.filter((food) =>
      [
        food.name,
        food.category,
        food.servingLabel,
        food.servingUnit,
      ].join(' ').toLowerCase().includes(search),
    );
  }
  if (filter) {
    foods = foods.filter((food) => String(food.category || '').toLowerCase() === filter);
  }
  const paged = paginate(foods, req.query, { defaultLimit: foods.length || 25, maxLimit: 100 });
  return successResponse(res, 'Berhasil mengambil master makanan', {
    foods: paged.data,
    pagination: paged.pagination,
  });
}

async function createFood(req, res) {
  const body = isPlainObject(req.body) ? req.body : {};
  const errors = validateFood(body);
  if (errors.length > 0) return errorResponse(res, errors[0], 400);

  const food = await foodRepo.create({
    ...foodPayload(body, req.auth.uid),
    createdBy: req.auth.uid,
  });
  return successResponse(res, 'Master makanan berhasil dibuat', { food }, 201);
}

async function updateFood(req, res) {
  const existing = await foodRepo.findById(req.params.id);
  if (!existing) return errorResponse(res, 'Master makanan tidak ditemukan', 404);

  const body = isPlainObject(req.body) ? req.body : {};
  const errors = validateFood(body);
  if (errors.length > 0) return errorResponse(res, errors[0], 400);

  const food = await foodRepo.update(req.params.id, foodPayload(body, req.auth.uid));
  return successResponse(res, 'Master makanan berhasil diperbarui', { food });
}

async function deleteFood(req, res) {
  const existing = await foodRepo.findById(req.params.id);
  if (!existing) return errorResponse(res, 'Master makanan tidak ditemukan', 404);
  const food = await foodRepo.update(req.params.id, {
    isActive: false,
    updatedBy: req.auth.uid,
  });
  return successResponse(res, 'Master makanan berhasil dinonaktifkan', { food });
}

module.exports = {
  createFood,
  deleteFood,
  listFoods,
  updateFood,
};
