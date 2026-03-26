const express = require('express');
const router = express.Router();
const multer = require('multer');
const path = require('path');
const { authenticate, branchFilter } = require('../../middlewares/auth.middleware');
const { checkIn, checkOut, getHistory, getTodayStatus } = require('./attendance.controller');

const storage = multer.diskStorage({
  destination: (req, file, cb) => cb(null, 'uploads/attendance/'),
  filename: (req, file, cb) => {
    const ext = path.extname(file.originalname);
    cb(null, `att_${req.user.id}_${Date.now()}${ext}`);
  },
});
const upload = multer({ storage, limits: { fileSize: 5 * 1024 * 1024 } });

router.post('/check-in', authenticate, upload.single('selfie'), checkIn);
router.post('/check-out', authenticate, upload.single('selfie'), checkOut);
router.get('/history', authenticate, branchFilter, getHistory);
router.get('/today', authenticate, getTodayStatus);

module.exports = router;
