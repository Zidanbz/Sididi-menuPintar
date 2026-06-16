const cors = require('cors');
const crypto = require('crypto');
const express = require('express');

const apiRoutes = require('./routes');
const { errorResponse } = require('./public/javascripts/DTO/response/apiResponse');

const app = express();

app.use((req, res, next) => {
  req.requestId = req.headers['x-request-id'] || crypto.randomUUID();
  res.setHeader('X-Request-Id', req.requestId);
  next();
});
app.use(cors({
  origin: process.env.SIDIDI_CORS_ORIGINS
    ? process.env.SIDIDI_CORS_ORIGINS.split(',').map((origin) => origin.trim())
    : true,
}));
app.use(express.json({ limit: process.env.SIDIDI_JSON_LIMIT || '4mb' }));

app.use('/api/v1', apiRoutes);

app.use((req, res) => {
  return errorResponse(res, 'Endpoint tidak ditemukan', 404);
});

app.use((err, req, res, next) => {
  if (process.env.NODE_ENV !== 'test') {
    console.error(`[${req.requestId}]`, err);
  }
  if (err instanceof SyntaxError && err.status === 400 && 'body' in err) {
    return errorResponse(res, 'Format JSON tidak valid', 400);
  }
  if (err.code === 5 || err.code === 'not-found') {
    return errorResponse(res, 'Data tidak ditemukan', 404);
  }
  if (err.code === 9 || err.code === 'failed-precondition') {
    return errorResponse(res, 'Index atau konfigurasi database belum siap', 503);
  }
  return errorResponse(res, 'Terjadi kesalahan internal', 500);
});

module.exports = app;
