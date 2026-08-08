const { errorResponse, successResponse } = require('../DTO/response/apiResponse');
const {
  isPlainObject,
  normalizeString,
  validateRequiredString,
} = require('../helper/validation');
const { paginate } = require('../helper/pagination');
const masterDataRepo = require('../repo/masterData.repo');

const COLLECTION = 'educations';

function validate(body) {
  return [
    validateRequiredString(body, 'title', 'Judul artikel', { minLength: 3 }),
    validateRequiredString(body, 'excerpt', 'Ringkasan artikel', { minLength: 10 }),
    validateRequiredString(body, 'content', 'Isi artikel', { minLength: 30 }),
    validateRequiredString(body, 'category', 'Kategori artikel'),
  ].filter(Boolean);
}

function payload(body, adminUid) {
  const published = body.isPublished !== false;
  return {
    title: normalizeString(body.title),
    excerpt: normalizeString(body.excerpt),
    content: normalizeString(body.content),
    category: normalizeString(body.category),
    imageUrl: normalizeString(body.imageUrl) || null,
    isPublished: published,
    publishedAt: published ? new Date() : null,
    updatedBy: adminUid,
  };
}

async function listEducations(req, res) {
  let educations = await masterDataRepo.list(COLLECTION, 'isPublished');
  if (req.query.category) {
    educations = educations.filter((item) => item.category === req.query.category);
  }
  const search = normalizeString(req.query.search).toLowerCase();
  const filter = normalizeString(req.query.filter).toLowerCase();
  if (search) {
    educations = educations.filter((item) =>
      [
        item.title,
        item.excerpt,
        item.content,
        item.category,
      ].join(' ').toLowerCase().includes(search),
    );
  }
  if (filter) {
    educations = educations.filter((item) => String(item.category || '').toLowerCase() === filter);
  }
  educations.sort((left, right) => left.title.localeCompare(right.title));
  const paged = paginate(educations, req.query, {
    defaultLimit: educations.length || 25,
    maxLimit: 100,
  });
  return successResponse(res, 'Berhasil mengambil artikel edukasi', {
    educations: paged.data,
    pagination: paged.pagination,
  });
}

async function getEducation(req, res) {
  const education = await masterDataRepo.findById(COLLECTION, req.params.id);
  if (!education || !education.isPublished) {
    return errorResponse(res, 'Artikel edukasi tidak ditemukan', 404);
  }
  return successResponse(res, 'Berhasil mengambil artikel edukasi', { education });
}

async function createEducation(req, res) {
  const body = isPlainObject(req.body) ? req.body : {};
  const errors = validate(body);
  if (errors.length > 0) return errorResponse(res, errors[0], 400);
  const education = await masterDataRepo.create(COLLECTION, {
    ...payload(body, req.auth.uid),
    createdBy: req.auth.uid,
  });
  return successResponse(res, 'Artikel edukasi berhasil dibuat', { education }, 201);
}

async function updateEducation(req, res) {
  const existing = await masterDataRepo.findById(COLLECTION, req.params.id);
  if (!existing) return errorResponse(res, 'Artikel edukasi tidak ditemukan', 404);
  const body = isPlainObject(req.body) ? req.body : {};
  const errors = validate(body);
  if (errors.length > 0) return errorResponse(res, errors[0], 400);
  const education = await masterDataRepo.update(
    COLLECTION,
    req.params.id,
    payload(body, req.auth.uid),
  );
  return successResponse(res, 'Artikel edukasi berhasil diperbarui', { education });
}

async function deleteEducation(req, res) {
  const existing = await masterDataRepo.findById(COLLECTION, req.params.id);
  if (!existing) return errorResponse(res, 'Artikel edukasi tidak ditemukan', 404);
  const education = await masterDataRepo.update(COLLECTION, req.params.id, {
    isPublished: false,
    updatedBy: req.auth.uid,
  });
  return successResponse(res, 'Artikel edukasi berhasil dinonaktifkan', { education });
}

module.exports = {
  createEducation,
  deleteEducation,
  getEducation,
  listEducations,
  updateEducation,
};
