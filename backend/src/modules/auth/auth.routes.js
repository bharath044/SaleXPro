const express = require('express');
const router = express.Router();
const { login, logout, getProfile, changePassword } = require('./auth.controller');
const { authenticate } = require('../../middlewares/auth.middleware');

router.post('/login', login);
router.post('/logout', authenticate, logout);
router.get('/profile', authenticate, getProfile);
router.put('/change-password', authenticate, changePassword);

module.exports = router;
