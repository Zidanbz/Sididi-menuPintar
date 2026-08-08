const router = require('express').Router();

const { getHealth } = require('../public/javascripts/service/health.service');

router.get('/', getHealth);

module.exports = router;
