const masterDataRepo = require('./masterData.repo');

async function listActive() {
  const foods = await masterDataRepo.list('foods', 'isActive');
  return foods
    .sort((left, right) => left.name.localeCompare(right.name));
}

async function findById(id) {
  return masterDataRepo.findById('foods', id);
}

async function create(payload) {
  return masterDataRepo.create('foods', payload);
}

async function update(id, payload) {
  return masterDataRepo.update('foods', id, payload);
}

module.exports = {
  create,
  findById,
  listActive,
  update,
};
