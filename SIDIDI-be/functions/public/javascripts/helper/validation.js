function isPlainObject(value) {
  return value !== null && typeof value === 'object' && !Array.isArray(value);
}

function normalizeString(value) {
  if (typeof value !== 'string') {
    return '';
  }

  return value.trim();
}

function toNumber(value) {
  if (typeof value === 'number') {
    return value;
  }

  if (typeof value === 'string' && value.trim() !== '') {
    return Number(value);
  }

  return Number.NaN;
}

function validateRequiredString(body, field, label, options = {}) {
  const value = normalizeString(body[field]);
  const minLength = options.minLength || 1;

  if (value.length < minLength) {
    return `${label} wajib diisi`;
  }

  return null;
}

function validateOptionalString(body, field, label) {
  if (body[field] === undefined || body[field] === null || body[field] === '') {
    return null;
  }

  if (typeof body[field] !== 'string') {
    return `${label} harus berupa teks`;
  }

  return null;
}

function validateNumberRange(body, field, label, min, max) {
  const value = toNumber(body[field]);

  if (!Number.isFinite(value)) {
    return `${label} wajib berupa angka`;
  }

  if (value < min || value > max) {
    return `${label} harus berada pada rentang ${min}-${max}`;
  }

  return null;
}

module.exports = {
  isPlainObject,
  normalizeString,
  toNumber,
  validateNumberRange,
  validateOptionalString,
  validateRequiredString,
};
