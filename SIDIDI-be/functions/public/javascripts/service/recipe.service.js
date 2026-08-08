const { errorResponse, successResponse } = require('../DTO/response/apiResponse');
const {
  isPlainObject,
  normalizeString,
  toNumber,
  validateNumberRange,
  validateRequiredString,
} = require('../helper/validation');
const { paginate } = require('../helper/pagination');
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
  const payload = {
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

  const cycleDay = toNumber(body.cycleDay);
  if (Number.isFinite(cycleDay) && cycleDay > 0) {
    payload.cycleDay = Math.round(cycleDay);
  }

  const cycleMeal = normalizeString(body.cycleMeal);
  if (cycleMeal) payload.cycleMeal = cycleMeal;

  const servingTime = normalizeString(body.servingTime);
  if (servingTime) payload.servingTime = servingTime;

  const sourceName = normalizeString(body.sourceName);
  if (sourceName) payload.sourceName = sourceName;

  const sourceReferences = normalizeStringArray(body.sourceReferences);
  if (sourceReferences.length > 0) payload.sourceReferences = sourceReferences;

  return payload;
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
  let recipes = await recipeRepo.listActive();
  const search = normalizeString(req.query.search).toLowerCase();
  const filter = normalizeString(req.query.filter).toLowerCase();
  if (search) {
    recipes = recipes.filter((recipe) =>
      [
        recipe.title,
        recipe.description,
        recipe.cycleMeal,
        recipe.servingTime,
        recipe.cycleDay ? `hari ${recipe.cycleDay}` : '',
        ...(Array.isArray(recipe.tags) ? recipe.tags : []),
        ...(Array.isArray(recipe.mealCategories) ? recipe.mealCategories : []),
        ...(Array.isArray(recipe.ingredients) ? recipe.ingredients : []),
      ].join(' ').toLowerCase().includes(search),
    );
  }
  if (filter) {
    recipes = recipes.filter((recipe) =>
      [
        ...(Array.isArray(recipe.tags) ? recipe.tags : []),
        ...(Array.isArray(recipe.mealCategories) ? recipe.mealCategories : []),
        recipe.cycleDay ? `Hari ${recipe.cycleDay}` : '',
      ].some((value) => String(value).toLowerCase() === filter),
    );
  }
  const paged = paginate(recipes, req.query, { defaultLimit: recipes.length || 25, maxLimit: 100 });
  return successResponse(res, 'Berhasil mengambil resep', {
    recipes: paged.data,
    pagination: paged.pagination,
  });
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
