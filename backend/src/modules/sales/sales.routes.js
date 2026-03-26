const express = require('express');
const router = express.Router();
const { authenticate, branchFilter } = require('../../middlewares/auth.middleware');

// TODO: Implement sales controllers
router.get('/', authenticate, branchFilter, (req, res) => {
  res.json({ message: 'sales endpoint - implement controller', branch_id: req.branchId });
});

router.post('/', authenticate, (req, res) => {
  res.json({ message: 'sales create - implement controller' });
});

router.get('/:id', authenticate, (req, res) => {
  res.json({ message: 'sales detail - implement controller', id: req.params.id });
});

router.put('/:id', authenticate, (req, res) => {
  res.json({ message: 'sales update - implement controller', id: req.params.id });
});

module.exports = router;
