/**
 * Push Notification Utility
 * Firebase removed — notifications stored in DB.
 * Flutter app polls /notifications endpoint to get new notifications.
 */

const { sequelize } = require('../config/database');

/**
 * Save a notification to the DB (employee will see it in the app)
 */
const sendPushNotification = async ({ employeeId, title, body, data = {} }) => {
  if (!employeeId) return;
  try {
    await sequelize.query(
      `INSERT INTO notifications (employee_id, title, body, data, is_read, created_at)
       VALUES (?, ?, ?, ?, 0, NOW())`,
      { replacements: [employeeId, title, body, JSON.stringify(data)] }
    );
  } catch (err) {
    console.error('Notification save error:', err.message);
  }
};

/**
 * Send notification to all employees in a branch
 */
const sendToBranch = async ({ branchId, title, body, data = {} }) => {
  if (!branchId) return;
  try {
    await sequelize.query(
      `INSERT INTO notifications (employee_id, title, body, data, is_read, created_at)
       SELECT id, ?, ?, ?, 0, NOW()
       FROM employees
       WHERE branch_id = ? AND status = 'active'`,
      { replacements: [title, body, JSON.stringify(data), branchId] }
    );
  } catch (err) {
    console.error('Branch notification error:', err.message);
  }
};

/**
 * Send notification to all employees with a specific role
 */
const sendToRole = async ({ role, branchId, title, body, data = {} }) => {
  try {
    let query = `INSERT INTO notifications (employee_id, title, body, data, is_read, created_at)
       SELECT id, ?, ?, ?, 0, NOW() FROM employees WHERE role = ? AND status = 'active'`;
    const params = [title, body, JSON.stringify(data), role];

    if (branchId) {
      query += ' AND branch_id = ?';
      params.push(branchId);
    }

    await sequelize.query(query, { replacements: params });
  } catch (err) {
    console.error('Role notification error:', err.message);
  }
};

module.exports = { sendPushNotification, sendToBranch, sendToRole };
