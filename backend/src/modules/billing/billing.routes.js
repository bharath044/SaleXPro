const express = require('express');
const router = express.Router();
const { authenticate, authorize, branchFilter } = require('../../middlewares/auth.middleware');
const {
  getInvoices, createInvoice, recordPayment,
  downloadInvoicePDF, emailInvoice,
} = require('./billing.controller');

router.get('/', authenticate, branchFilter, getInvoices);
router.post('/', authenticate, authorize('super_admin', 'branch_manager', 'accounts'), createInvoice);
router.put('/:id/payment', authenticate, authorize('super_admin', 'branch_manager', 'accounts'), recordPayment);
router.get('/:id/pdf', authenticate, downloadInvoicePDF);
router.post('/:id/email', authenticate, emailInvoice);

module.exports = router;
