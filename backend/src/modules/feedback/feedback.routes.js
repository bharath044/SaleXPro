const express = require('express');
const router = express.Router();
const { authenticate, branchFilter } = require('../../middlewares/auth.middleware');

// TODO: Implement feedback controllers
router.get('/', authenticate, branchFilter, (req, res) => {
  res.json({ message: 'feedback endpoint - implement controller', branch_id: req.branchId });
});

router.post('/', authenticate, (req, res) => {
  res.json({ message: 'feedback create - implement controller' });
});

router.get('/:id', authenticate, (req, res) => {
  res.json({ message: 'feedback detail - implement controller', id: req.params.id });
});

router.put('/:id', authenticate, (req, res) => {
  res.json({ message: 'feedback update - implement controller', id: req.params.id });
});

module.exports = router;
