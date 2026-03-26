const express = require('express');
const router = express.Router();
const { authenticate, branchFilter } = require('../../middlewares/auth.middleware');

// TODO: Implement isp controllers
router.get('/', authenticate, branchFilter, (req, res) => {
  res.json({ message: 'isp endpoint - implement controller', branch_id: req.branchId });
});

router.post('/', authenticate, (req, res) => {
  res.json({ message: 'isp create - implement controller' });
});

router.get('/:id', authenticate, (req, res) => {
  res.json({ message: 'isp detail - implement controller', id: req.params.id });
});

router.put('/:id', authenticate, (req, res) => {
  res.json({ message: 'isp update - implement controller', id: req.params.id });
});

module.exports = router;
