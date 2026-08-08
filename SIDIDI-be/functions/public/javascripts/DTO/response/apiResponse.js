function successResponse(res, message = 'Berhasil', data = {}, statusCode = 200) {
  return res.status(statusCode).json({
    success: true,
    message,
    data,
  });
}

function errorResponse(res, message = 'Terjadi kesalahan', statusCode = 500) {
  return res.status(statusCode).json({
    success: false,
    message,
  });
}

module.exports = {
  successResponse,
  errorResponse,
};
