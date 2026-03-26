const express = require('express');
const router = express.Router();
const { authenticate } = require('../../middlewares/auth.middleware');
const { sequelize } = require('../../config/database');

// Get my notifications
router.get('/', authenticate, async (req, res) => {
  try {
    const [rows] = await sequelize.query(
      `SELECT * FROM notifications
       WHERE employee_id = ?
       ORDER BY created_at DESC LIMIT 50`,
      { replacements: [req.user.id] }
    );
    const unreadCount = rows.filter((n) => !n.is_read).length;
    return res.json({ notifications: rows, unread_count: unreadCount });
  } catch (err) {
    return res.status(500).json({ error: 'Server error' });
  }
});

// Mark one as read
router.put('/:id/read', authenticate, async (req, res) => {
  try {
    await sequelize.query(
      'UPDATE notifications SET is_read = 1 WHERE id = ? AND employee_id = ?',
      { replacements: [req.params.id, req.user.id] }
    );
    return res.json({ message: 'Marked as read' });
  } catch (err) {
    return res.status(500).json({ error: 'Server error' });
  }
});

// Mark all as read
router.put('/read-all', authenticate, async (req, res) => {
  try {
    await sequelize.query(
      'UPDATE notifications SET is_read = 1 WHERE employee_id = ?',
      { replacements: [req.user.id] }
    );
    return res.json({ message: 'All marked as read' });
  } catch (err) {
    return res.status(500).json({ error: 'Server error' });
  }
});

// Unread count only (for badge)
router.get('/unread-count', authenticate, async (req, res) => {
  try {
    const [[result]] = await sequelize.query(
      'SELECT COUNT(*) as count FROM notifications WHERE employee_id = ? AND is_read = 0',
      { replacements: [req.user.id] }
    );
    return res.json({ count: result.count });
  } catch (err) {
    return res.status(500).json({ error: 'Server error' });
  }
});

module.exports = router;
