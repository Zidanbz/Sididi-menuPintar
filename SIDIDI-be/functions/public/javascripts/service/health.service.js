const { successResponse } = require('../DTO/response/apiResponse');

function getHealth(req, res) {
  return successResponse(res, 'Backend SIDIDI aktif', {
    service: 'sididi-be',
    status: 'ok',
  });
}

module.exports = {
  getHealth,
};
