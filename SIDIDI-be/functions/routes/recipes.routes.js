const router = require('express').Router();

const asyncHandler = require('../public/javascripts/helper/asyncHandler');
const {
  verifyFirebaseToken,
} = require('../public/javascripts/middleware/auth.middleware');
const {
  createRecipe,
  deleteRecipe,
  getRecipe,
  listRecipes,
  updateRecipe,
} = require('../public/javascripts/service/recipe.service');

router.get('/', asyncHandler(listRecipes));
router.get('/:id', asyncHandler(getRecipe));
router.post('/', verifyFirebaseToken, asyncHandler(createRecipe));
router.put('/:id', verifyFirebaseToken, asyncHandler(updateRecipe));
router.delete('/:id', verifyFirebaseToken, asyncHandler(deleteRecipe));

module.exports = router;
