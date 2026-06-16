const crypto = require('crypto');

const { errorResponse, successResponse } = require('../DTO/response/apiResponse');
const { getStorageBucket } = require('../config/firebase');
const { isPlainObject, normalizeString } = require('../helper/validation');

const ALLOWED_TYPES = ['image/jpeg', 'image/png', 'image/webp'];
const ALLOWED_FOLDERS = ['recipes', 'educations', 'profiles'];

async function createUploadUrl(req, res) {
  const body = isPlainObject(req.body) ? req.body : {};
  const contentType = normalizeString(body.contentType);
  const folder = normalizeString(body.folder);
  const originalName = normalizeString(body.fileName);

  if (!ALLOWED_TYPES.includes(contentType)) {
    return errorResponse(res, 'Format gambar wajib JPG, PNG, atau WebP', 400);
  }
  if (!ALLOWED_FOLDERS.includes(folder)) {
    return errorResponse(res, 'Folder upload tidak valid', 400);
  }
  if (!originalName) return errorResponse(res, 'Nama file wajib dikirim', 400);

  const extension = contentType === 'image/jpeg' ? 'jpg' : contentType.split('/')[1];
  const objectPath = `${folder}/${Date.now()}-${crypto.randomUUID()}.${extension}`;
  const downloadToken = crypto.randomUUID();
  const bucket = getStorageBucket();
  const file = bucket.file(objectPath);
  const expires = Date.now() + 15 * 60 * 1000;
  const [uploadUrl] = await file.getSignedUrl({
    action: 'write',
    expires,
    contentType,
    extensionHeaders: {
      'x-goog-meta-firebasestoragedownloadtokens': downloadToken,
    },
  });

  return successResponse(res, 'URL upload berhasil dibuat', {
    upload: {
      uploadUrl,
      method: 'PUT',
      contentType,
      objectPath,
      expiresAt: new Date(expires).toISOString(),
      requiredHeaders: {
        'Content-Type': contentType,
        'x-goog-meta-firebasestoragedownloadtokens': downloadToken,
      },
      publicUrl: `https://firebasestorage.googleapis.com/v0/b/${bucket.name}/o/${encodeURIComponent(objectPath)}?alt=media&token=${downloadToken}`,
    },
  });
}

module.exports = { createUploadUrl };
