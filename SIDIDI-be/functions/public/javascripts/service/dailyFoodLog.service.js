const { errorResponse, successResponse } = require('../DTO/response/apiResponse');
const { isPlainObject, normalizeString, toNumber } = require('../helper/validation');
const dailyFoodLogRepo = require('../repo/dailyFoodLog.repo');
const foodRepo = require('../repo/food.repo');
const { isDateString } = require('../helper/dateRange');

const MEAL_CATEGORIES = ['sarapan', 'makan_siang', 'makan_malam', 'camilan'];
const GEMINI_ENDPOINT = 'https://generativelanguage.googleapis.com/v1beta/models';

function validateDate(value, label) {
  if (!isDateString(value)) {
    return `${label} wajib memakai format YYYY-MM-DD`;
  }
  return null;
}

function validatePayload(body) {
  const errors = [];
  errors.push(validateDate(body.logDate, 'Tanggal catatan'));

  if (!MEAL_CATEGORIES.includes(body.mealCategory)) {
    errors.push('Kategori makan tidak valid');
  }

  if (!Array.isArray(body.foods) || body.foods.length === 0) {
    errors.push('Minimal satu makanan wajib dipilih');
  } else if (body.foods.some((food) => !isPlainObject(food) ||
      !normalizeString(food.foodName) ||
      !Number.isFinite(toNumber(food.portion)) ||
      toNumber(food.portion) <= 0 ||
      !Number.isFinite(toNumber(food.caloriesKcal)) ||
      toNumber(food.caloriesKcal) < 0 ||
      !Number.isFinite(toNumber(food.sodiumMg)) ||
      toNumber(food.sodiumMg) < 0 ||
      !Number.isFinite(toNumber(food.sugarGram)) ||
      toNumber(food.sugarGram) < 0)) {
    errors.push('Data makanan tidak valid');
  }

  return errors.filter(Boolean);
}

function foodSnapshot(food) {
  const portion = toNumber(food.portion);
  return {
    foodId: normalizeString(food.foodId) || null,
    foodName: normalizeString(food.foodName),
    servingLabel: normalizeString(food.servingLabel),
    portion,
    caloriesKcal: Math.max(0, Math.round(toNumber(food.caloriesKcal) || 0)),
    sodiumMg: Math.max(0, Math.round(toNumber(food.sodiumMg) || 0)),
    sugarGram: Math.max(0, toNumber(food.sugarGram) || 0),
    proteinGram: Math.max(0, toNumber(food.proteinGram) || 0),
    fatGram: Math.max(0, toNumber(food.fatGram) || 0),
    carbohydrateGram: Math.max(0, toNumber(food.carbohydrateGram) || 0),
    fiberGram: Math.max(0, toNumber(food.fiberGram) || 0),
    potassiumMg: Math.max(0, toNumber(food.potassiumMg) || 0),
  };
}

function detectedFoodSnapshot(food) {
  return {
    foodName: normalizeString(food.foodName),
    confidence: Math.min(1, Math.max(0, toNumber(food.confidence) || 0)),
    caloriesKcal: Math.max(0, Math.round(toNumber(food.caloriesKcal) || 0)),
    sodiumMg: Math.max(0, Math.round(toNumber(food.sodiumMg) || 0)),
    sugarGram: Math.max(0, toNumber(food.sugarGram) || 0),
    proteinGram: Math.max(0, toNumber(food.proteinGram) || 0),
    fatGram: Math.max(0, toNumber(food.fatGram) || 0),
    carbohydrateGram: Math.max(0, toNumber(food.carbohydrateGram) || 0),
    fiberGram: Math.max(0, toNumber(food.fiberGram) || 0),
    potassiumMg: Math.max(0, toNumber(food.potassiumMg) || 0),
  };
}

function mealPhotoSnapshot(mealPhoto) {
  if (!isPlainObject(mealPhoto)) return null;
  const imageUrl = normalizeString(mealPhoto.imageUrl);
  const detectedItems = Array.isArray(mealPhoto.detectedItems)
    ? mealPhoto.detectedItems
        .filter((food) => isPlainObject(food) && normalizeString(food.foodName))
        .map(detectedFoodSnapshot)
        .slice(0, 12)
    : [];

  if (!imageUrl && detectedItems.length === 0) return null;
  return {
    imageUrl: imageUrl || null,
    detectedItems,
    source: normalizeString(mealPhoto.source) || 'mobile_photo',
  };
}

function normalizeImageBase64(value) {
  const normalized = normalizeString(value);
  if (!normalized) return '';
  return normalized.includes(',') ? normalized.split(',').pop() : normalized;
}

function foodDetectionSnapshot(food, confidence = 0.66, source = 'catalog') {
  return {
    foodId: food.id || null,
    foodName: food.name,
    servingLabel: food.servingLabel || food.serving || '1 porsi',
    confidence: Math.min(1, Math.max(0, toNumber(confidence) || 0.66)),
    caloriesKcal: Math.max(0, Math.round(toNumber(food.caloriesKcal) || 0)),
    sodiumMg: Math.max(0, Math.round(toNumber(food.sodiumMg) || 0)),
    sugarGram: Math.max(0, toNumber(food.sugarGram) || 0),
    proteinGram: Math.max(0, toNumber(food.proteinGram) || 0),
    fatGram: Math.max(0, toNumber(food.fatGram) || 0),
    carbohydrateGram: Math.max(0, toNumber(food.carbohydrateGram) || 0),
    fiberGram: Math.max(0, toNumber(food.fiberGram) || 0),
    potassiumMg: Math.max(0, toNumber(food.potassiumMg) || 0),
    category: food.category || null,
    source,
  };
}

function estimatedFoodDetectionSnapshot(item) {
  const foodName = normalizeString(item.foodName);
  if (!foodName) return null;
  return {
    foodId: null,
    foodName,
    servingLabel: normalizeString(item.servingLabel) || '1 porsi',
    confidence: Math.min(1, Math.max(0, toNumber(item.confidence) || 0.55)),
    caloriesKcal: Math.max(0, Math.round(toNumber(item.caloriesKcal) || 0)),
    sodiumMg: Math.max(0, Math.round(toNumber(item.sodiumMg) || 0)),
    sugarGram: Math.max(0, toNumber(item.sugarGram) || 0),
    proteinGram: Math.max(0, toNumber(item.proteinGram) || 0),
    fatGram: Math.max(0, toNumber(item.fatGram) || 0),
    carbohydrateGram: Math.max(0, toNumber(item.carbohydrateGram) || 0),
    fiberGram: Math.max(0, toNumber(item.fiberGram) || 0),
    potassiumMg: Math.max(0, toNumber(item.potassiumMg) || 0),
    category: normalizeString(item.category) || 'lauk',
    source: 'gemini_estimate',
  };
}

function extractJson(text) {
  if (!text) return null;
  const cleaned = text
    .replace(/^```json\s*/i, '')
    .replace(/^```\s*/i, '')
    .replace(/```$/i, '')
    .trim();
  try {
    return JSON.parse(cleaned);
  } catch (_) {
    const start = cleaned.indexOf('{');
    const end = cleaned.lastIndexOf('}');
    if (start < 0 || end <= start) return null;
    try {
      return JSON.parse(cleaned.slice(start, end + 1));
    } catch (_) {
      return null;
    }
  }
}

function matchAiDetections(aiItems, foods) {
  if (!Array.isArray(aiItems)) return [];
  const detections = [];
  for (const item of aiItems) {
    if (!isPlainObject(item)) continue;
    const foodId = normalizeString(item.foodId);
    const foodName = normalizeString(item.foodName).toLowerCase();
    const match = foods.find((food) => food.id === foodId) ||
      foods.find((food) => {
        const name = normalizeString(food.name).toLowerCase();
        return name === foodName || name.includes(foodName) || foodName.includes(name);
      });
    if (match && !detections.some((detection) => detection.foodId === match.id)) {
      detections.push(foodDetectionSnapshot(match, item.confidence, 'gemini'));
      continue;
    }
    const estimated = estimatedFoodDetectionSnapshot(item);
    if (estimated && !detections.some((detection) =>
        normalizeString(detection.foodName).toLowerCase() === normalizeString(estimated.foodName).toLowerCase())) {
      detections.push(estimated);
    }
  }
  return detections.slice(0, 6);
}

async function detectWithGemini({ imageBase64, mimeType, mealCategory, foods }) {
  const apiKey = process.env.GEMINI_API_KEY || process.env.SIDIDI_GEMINI_API_KEY;
  if (!apiKey) {
    return {
      detections: null,
      reason: 'missing_key',
      message: 'API key Gemini belum dikonfigurasi.',
    };
  }

  const model = process.env.GEMINI_MODEL || 'gemini-2.5-flash';
  const catalog = foods.slice(0, 80).map((food) => ({
    foodId: food.id,
    foodName: food.name,
    servingLabel: food.servingLabel,
    category: food.category,
    caloriesKcal: food.caloriesKcal,
    sodiumMg: food.sodiumMg,
    sugarGram: food.sugarGram,
    proteinGram: food.proteinGram,
    fatGram: food.fatGram,
    carbohydrateGram: food.carbohydrateGram,
    fiberGram: food.fiberGram,
    potassiumMg: food.potassiumMg,
  }));
  const prompt = [
    'Anda adalah asisten pencatatan makanan untuk aplikasi hipertensi SIDIDI.',
    'Tugas: identifikasi makanan yang benar-benar tampak pada foto.',
    `Kategori waktu makan: ${mealCategory}.`,
    'Prioritas pertama: jika makanan cocok dengan katalog, gunakan foodId dan nama katalog.',
    'Jika makanan tampak jelas tetapi tidak ada di katalog, tetap kembalikan nama makanan umum Indonesia dan estimasi nutrisi per 1 porsi.',
    'Contoh: jika tampak ayam goreng, balas "Ayam goreng" walaupun katalog tidak memuat ayam.',
    'Jangan mengarang makanan yang tidak tampak. Jangan pilih bubur/nasi/ikan jika foto tampak ayam goreng.',
    'Balas JSON valid saja tanpa markdown dengan format:',
    '{"items":[{"foodId":"id katalog atau null","foodName":"nama makanan","servingLabel":"1 porsi","confidence":0.0,"caloriesKcal":0,"sodiumMg":0,"sugarGram":0,"proteinGram":0,"fatGram":0,"carbohydrateGram":0,"fiberGram":0,"potassiumMg":0,"category":"lauk"}]}',
    'Jika foto tidak jelas, balas {"items":[]}.',
    `Katalog: ${JSON.stringify(catalog)}`,
  ].join('\n');

  const response = await fetch(`${GEMINI_ENDPOINT}/${model}:generateContent`, {
    method: 'POST',
    headers: {
      'Content-Type': 'application/json',
      'x-goog-api-key': apiKey,
    },
    body: JSON.stringify({
      contents: [{
        parts: [
          {
            inline_data: {
              mime_type: mimeType,
              data: imageBase64,
            },
          },
          { text: prompt },
        ],
      }],
      generationConfig: {
        temperature: 0.1,
        responseMimeType: 'application/json',
      },
    }),
  });

  if (!response.ok) {
    let errorBody = {};
    try {
      errorBody = await response.json();
    } catch (_) {
      errorBody = {};
    }
    const status = errorBody.error?.status;
    const reason = response.status === 429 || status === 'RESOURCE_EXHAUSTED'
      ? 'quota_exhausted'
      : 'gemini_error';
    const message = 'Belum berhasil mengambil foto.';
    console.warn('[food-photo-detection]', {
      reason,
      statusCode: response.status,
      geminiStatus: status,
      geminiMessage: errorBody.error?.message,
    });
    return { detections: null, reason, message };
  }
  const result = await response.json();
  const text = result.candidates?.[0]?.content?.parts
    ?.map((part) => part.text || '')
    .join('\n');
  const parsed = extractJson(text);
  const detections = matchAiDetections(parsed?.items, foods);
  return {
    detections,
    reason: detections.length > 0 ? null : 'no_food_detected',
    message: detections.length > 0
      ? null
      : 'Belum berhasil mengambil foto.',
  };
}

function payload(body, userId) {
  const foods = body.foods.map(foodSnapshot);
  const mealPhoto = mealPhotoSnapshot(body.mealPhoto);
  const data = {
    userId,
    logDate: body.logDate,
    recordedAt: normalizeString(body.recordedAt) || new Date().toISOString(),
    mealCategory: body.mealCategory,
    mealTitle: normalizeString(body.mealTitle),
    notes: normalizeString(body.notes),
    foods,
    totals: {
      caloriesKcal: Math.round(
        foods.reduce((total, food) => total + food.caloriesKcal * food.portion, 0),
      ),
      sodiumMg: Math.round(
        foods.reduce((total, food) => total + food.sodiumMg * food.portion, 0),
      ),
      sugarGram: foods.reduce(
        (total, food) => total + food.sugarGram * food.portion,
        0,
      ),
      proteinGram: foods.reduce(
        (total, food) => total + food.proteinGram * food.portion,
        0,
      ),
      fatGram: foods.reduce(
        (total, food) => total + food.fatGram * food.portion,
        0,
      ),
      carbohydrateGram: foods.reduce(
        (total, food) => total + food.carbohydrateGram * food.portion,
        0,
      ),
      fiberGram: foods.reduce(
        (total, food) => total + food.fiberGram * food.portion,
        0,
      ),
      potassiumMg: foods.reduce(
        (total, food) => total + food.potassiumMg * food.portion,
        0,
      ),
    },
  };
  if (mealPhoto) data.mealPhoto = mealPhoto;
  return data;
}

async function listLogs(req, res) {
  const dateError = req.query.date ? validateDate(req.query.date, 'Tanggal') : null;
  if (dateError) return errorResponse(res, dateError, 400);

  const logs = await dailyFoodLogRepo.listByUser(req.auth.uid, req.query.date);
  return successResponse(res, 'Berhasil mengambil catatan makanan', { logs });
}

async function createLog(req, res) {
  const body = isPlainObject(req.body) ? req.body : {};
  const errors = validatePayload(body);
  if (errors.length > 0) return errorResponse(res, errors[0], 400);

  const log = await dailyFoodLogRepo.create(payload(body, req.auth.uid));
  return successResponse(res, 'Catatan makanan berhasil disimpan', { log }, 201);
}

async function detectPhoto(req, res) {
  const body = isPlainObject(req.body) ? req.body : {};
  const imageBase64 = normalizeImageBase64(body.imageBase64);
  const mimeType = normalizeString(body.mimeType) || 'image/jpeg';
  const mealCategory = MEAL_CATEGORIES.includes(body.mealCategory)
    ? body.mealCategory
    : 'camilan';

  if (!imageBase64) return errorResponse(res, 'Foto makanan wajib dikirim', 400);
  if (!['image/jpeg', 'image/png', 'image/webp'].includes(mimeType)) {
    return errorResponse(res, 'Format foto makanan tidak didukung', 400);
  }
  if (imageBase64.length > 3_600_000) {
    return errorResponse(res, 'Ukuran foto terlalu besar', 413);
  }

  const foods = await foodRepo.listActive();
  let analysis = null;
  try {
    analysis = await detectWithGemini({ imageBase64, mimeType, mealCategory, foods });
  } catch (error) {
    console.warn('[food-photo-detection]', {
      reason: 'internal_error',
      message: error?.message,
    });
    analysis = {
      detections: null,
      reason: 'internal_error',
      message: 'Belum berhasil mengambil foto.',
    };
  }
  const detections = analysis?.detections || [];

  return successResponse(res, 'Foto makanan berhasil dianalisis', {
    detections,
    source: detections.some((detection) => detection.source?.startsWith('gemini'))
      ? 'gemini'
      : 'unavailable',
    reason: analysis?.reason || null,
    detectionMessage: analysis?.message || null,
  });
}

async function updateLog(req, res) {
  const existing = await dailyFoodLogRepo.findById(req.params.id);
  if (!existing) return errorResponse(res, 'Catatan makanan tidak ditemukan', 404);
  if (existing.userId !== req.auth.uid) return errorResponse(res, 'Akses tidak diizinkan', 403);

  const body = isPlainObject(req.body) ? req.body : {};
  const errors = validatePayload(body);
  if (errors.length > 0) return errorResponse(res, errors[0], 400);

  const log = await dailyFoodLogRepo.update(req.params.id, payload(body, req.auth.uid));
  return successResponse(res, 'Catatan makanan berhasil diperbarui', { log });
}

async function deleteLog(req, res) {
  const existing = await dailyFoodLogRepo.findById(req.params.id);
  if (!existing) return errorResponse(res, 'Catatan makanan tidak ditemukan', 404);
  if (existing.userId !== req.auth.uid) return errorResponse(res, 'Akses tidak diizinkan', 403);

  await dailyFoodLogRepo.remove(req.params.id);
  return successResponse(res, 'Catatan makanan berhasil dihapus');
}

module.exports = {
  createLog,
  deleteLog,
  detectPhoto,
  listLogs,
  updateLog,
};
