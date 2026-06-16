const { errorResponse, successResponse } = require('../DTO/response/apiResponse');
const {
  isPlainObject,
  normalizeString,
  toNumber,
  validateNumberRange,
  validateRequiredString,
} = require('../helper/validation');
const recipeRepo = require('../repo/recipe.repo');
const userRepo = require('../repo/user.repo');

function normalizeStringArray(value) {
  if (!Array.isArray(value)) {
    return [];
  }

  return value.map(normalizeString).filter(Boolean);
}

function validateRecipe(body) {
  const errors = [
    validateRequiredString(body, 'title', 'Judul resep', { minLength: 3 }),
    validateRequiredString(body, 'description', 'Deskripsi resep', {
      minLength: 10,
    }),
    validateRequiredString(body, 'imageUrl', 'URL gambar', { minLength: 8 }),
    validateNumberRange(body, 'caloriesKcal', 'Kalori', 0, 5000),
    validateNumberRange(body, 'sodiumMg', 'Natrium', 0, 10000),
    validateNumberRange(body, 'sugarGram', 'Gula', 0, 500),
  ].filter(Boolean);

  if (!Array.isArray(body.ingredients) || body.ingredients.length === 0) {
    errors.push('Bahan resep wajib diisi');
  }

  if (!Array.isArray(body.instructions) || body.instructions.length === 0) {
    errors.push('Langkah memasak wajib diisi');
  }

  return errors;
}

function recipePayload(body) {
  return {
    title: normalizeString(body.title),
    description: normalizeString(body.description),
    imageUrl: normalizeString(body.imageUrl),
    tags: normalizeStringArray(body.tags),
    mealCategories: normalizeStringArray(body.mealCategories),
    ingredients: normalizeStringArray(body.ingredients),
    instructions: normalizeStringArray(body.instructions),
    caloriesKcal: Math.round(toNumber(body.caloriesKcal)),
    sodiumMg: Math.round(toNumber(body.sodiumMg)),
    sugarGram: toNumber(body.sugarGram),
  };
}

async function requireAdmin(req, res) {
  const user = await userRepo.findByUid(req.auth.uid);

  if (!user || user.role !== 'admin') {
    errorResponse(res, 'Akses hanya untuk admin', 403);
    return null;
  }

  return user;
}

async function listRecipes(req, res) {
  const recipes = await recipeRepo.listActive();
  return successResponse(res, 'Berhasil mengambil resep', { recipes });
}

async function getRecipe(req, res) {
  const recipe = await recipeRepo.findById(req.params.id);

  if (!recipe || !recipe.isActive) {
    return errorResponse(res, 'Resep tidak ditemukan', 404);
  }

  return successResponse(res, 'Berhasil mengambil detail resep', { recipe });
}

async function createRecipe(req, res) {
  if (!(await requireAdmin(req, res))) {
    return null;
  }

  const body = isPlainObject(req.body) ? req.body : {};
  const errors = validateRecipe(body);

  if (errors.length > 0) {
    return errorResponse(res, errors[0], 400);
  }

  const recipe = await recipeRepo.createRecipe({
    ...recipePayload(body),
    createdBy: req.auth.uid,
  });

  return successResponse(res, 'Resep berhasil dibuat', { recipe }, 201);
}

async function updateRecipe(req, res) {
  if (!(await requireAdmin(req, res))) {
    return null;
  }

  const existing = await recipeRepo.findById(req.params.id);

  if (!existing) {
    return errorResponse(res, 'Resep tidak ditemukan', 404);
  }

  const body = isPlainObject(req.body) ? req.body : {};
  const errors = validateRecipe(body);

  if (errors.length > 0) {
    return errorResponse(res, errors[0], 400);
  }

  const recipe = await recipeRepo.updateRecipe(req.params.id, {
    ...recipePayload(body),
    updatedBy: req.auth.uid,
  });

  return successResponse(res, 'Resep berhasil diperbarui', { recipe });
}

async function deleteRecipe(req, res) {
  if (!(await requireAdmin(req, res))) {
    return null;
  }

  const existing = await recipeRepo.findById(req.params.id);

  if (!existing) {
    return errorResponse(res, 'Resep tidak ditemukan', 404);
  }

  const recipe = await recipeRepo.deactivateRecipe(req.params.id);
  return successResponse(res, 'Resep berhasil dinonaktifkan', { recipe });
}

module.exports = {
  createRecipe,
  deleteRecipe,
  getRecipe,
  listRecipes,
  updateRecipe,
};
