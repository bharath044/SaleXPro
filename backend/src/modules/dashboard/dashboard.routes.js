const express = require('express');
const router = express.Router();
const { authenticate, branchFilter } = require('../../middlewares/auth.middleware');

// TODO: Implement dashboard controllers
router.get('/', authenticate, branchFilter, (req, res) => {
  res.json({ message: 'dashboard endpoint - implement controller', branch_id: req.branchId });
});

router.post('/', authenticate, (req, res) => {
  res.json({ message: 'dashboard create - implement controller' });
});

router.get('/:id', authenticate, (req, res) => {
  res.json({ message: 'dashboard detail - implement controller', id: req.params.id });
});

router.put('/:id', authenticate, (req, res) => {
  res.json({ message: 'dashboard update - implement controller', id: req.params.id });
});

module.exports = router;
