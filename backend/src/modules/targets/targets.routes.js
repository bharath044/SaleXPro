const express = require('express');
const router = express.Router();
const { authenticate, branchFilter } = require('../../middlewares/auth.middleware');

// TODO: Implement targets controllers
router.get('/', authenticate, branchFilter, (req, res) => {
  res.json({ message: 'targets endpoint - implement controller', branch_id: req.branchId });
});

router.post('/', authenticate, (req, res) => {
  res.json({ message: 'targets create - implement controller' });
});

router.get('/:id', authenticate, (req, res) => {
  res.json({ message: 'targets detail - implement controller', id: req.params.id });
});

router.put('/:id', authenticate, (req, res) => {
  res.json({ message: 'targets update - implement controller', id: req.params.id });
});

module.exports = router;
