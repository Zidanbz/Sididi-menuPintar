const router = require('express').Router();

const adminRoutes = require('./admin.routes');
const authRoutes = require('./auth.routes');
const bloodPressuresRoutes = require('./blood-pressures.routes');
const dailyFoodLogsRoutes = require('./daily-food-logs.routes');
const educationsRoutes = require('./educations.routes');
const foodsRoutes = require('./foods.routes');
const healthRoutes = require('./health.routes');
const recipesRoutes = require('./recipes.routes');
const recommendationsRoutes = require('./recommendations.routes');
const usersRoutes = require('./users.routes');
const weightLogsRoutes = require('./weight-logs.routes');

router.use('/admin', adminRoutes);
router.use('/auth', authRoutes);
router.use('/blood-pressures', bloodPressuresRoutes);
router.use('/daily-food-logs', dailyFoodLogsRoutes);
router.use('/educations', educationsRoutes);
router.use('/foods', foodsRoutes);
router.use('/health', healthRoutes);
router.use('/recipes', recipesRoutes);
router.use('/recommendations', recommendationsRoutes);
router.use('/users', usersRoutes);
router.use('/weight-logs', weightLogsRoutes);

module.exports = router;
