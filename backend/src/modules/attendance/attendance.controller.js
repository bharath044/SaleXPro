const { sequelize } = require('../../config/database');

const checkIn = async (req, res) => {
  try {
    const { lat, lng, device_info } = req.body;
    const employeeId = req.user.id;

    // Check if already checked in today
    const [existing] = await sequelize.query(
      `SELECT id FROM attendance
       WHERE employee_id = ? AND DATE(check_in_time) = CURDATE()`,
      { replacements: [employeeId] }
    );
    if (existing.length > 0) {
      return res.status(400).json({ error: 'Already checked in today' });
    }

    const imagePath = req.file ? `/uploads/attendance/${req.file.filename}` : null;

    const [result] = await sequelize.query(
      `INSERT INTO attendance
       (employee_id, branch_id, check_in_time, check_in_lat, check_in_lng,
        check_in_image, device_info)
       VALUES (?, ?, NOW(), ?, ?, ?, ?)`,
      { replacements: [employeeId, req.user.branch_id, lat, lng, imagePath, device_info || null] }
    );

    return res.status(201).json({
      message: 'Checked in successfully',
      attendance_id: result,
      check_in_time: new Date(),
    });
  } catch (err) {
    console.error('Check-in error:', err);
    return res.status(500).json({ error: 'Server error' });
  }
};

const checkOut = async (req, res) => {
  try {
    const { lat, lng } = req.body;
    const employeeId = req.user.id;

    const [attendance] = await sequelize.query(
      `SELECT id, check_in_lat, check_in_lng FROM attendance
       WHERE employee_id = ? AND DATE(check_in_time) = CURDATE()
       AND check_out_time IS NULL`,
      { replacements: [employeeId] }
    );
    if (!attendance[0]) {
      return res.status(400).json({ error: 'No active check-in found' });
    }

    // Calculate distance travelled (km)
    const distance = calculateDistance(
      attendance[0].check_in_lat, attendance[0].check_in_lng, lat, lng
    );

    const imagePath = req.file ? `/uploads/attendance/${req.file.filename}` : null;

    await sequelize.query(
      `UPDATE attendance
       SET check_out_time = NOW(), check_out_lat = ?, check_out_lng = ?,
           check_out_image = ?, distance_km = ?
       WHERE id = ?`,
      { replacements: [lat, lng, imagePath, distance, attendance[0].id] }
    );

    return res.json({ message: 'Checked out successfully', distance_km: distance });
  } catch (err) {
    return res.status(500).json({ error: 'Server error' });
  }
};

const getHistory = async (req, res) => {
  try {
    const { from_date, to_date, employee_id } = req.query;
    let whereClause = 'WHERE 1=1';
    const replacements = [];

    if (req.branchId) {
      whereClause += ' AND a.branch_id = ?';
      replacements.push(req.branchId);
    }
    if (employee_id) {
      whereClause += ' AND a.employee_id = ?';
      replacements.push(employee_id);
    }
    if (from_date) {
      whereClause += ' AND DATE(a.check_in_time) >= ?';
      replacements.push(from_date);
    }
    if (to_date) {
      whereClause += ' AND DATE(a.check_in_time) <= ?';
      replacements.push(to_date);
    }

    const [rows] = await sequelize.query(
      `SELECT a.*, e.name as employee_name, b.name as branch_name
       FROM attendance a
       JOIN employees e ON a.employee_id = e.id
       JOIN branches b ON a.branch_id = b.id
       ${whereClause}
       ORDER BY a.check_in_time DESC
       LIMIT 100`,
      { replacements }
    );
    return res.json(rows);
  } catch (err) {
    return res.status(500).json({ error: 'Server error' });
  }
};

const getTodayStatus = async (req, res) => {
  try {
    const [rows] = await sequelize.query(
      `SELECT * FROM attendance
       WHERE employee_id = ? AND DATE(check_in_time) = CURDATE()`,
      { replacements: [req.user.id] }
    );
    return res.json(rows[0] || { checked_in: false });
  } catch (err) {
    return res.status(500).json({ error: 'Server error' });
  }
};

// Haversine formula
function calculateDistance(lat1, lon1, lat2, lon2) {
  const R = 6371;
  const dLat = ((lat2 - lat1) * Math.PI) / 180;
  const dLon = ((lon2 - lon1) * Math.PI) / 180;
  const a = Math.sin(dLat / 2) ** 2 +
    Math.cos((lat1 * Math.PI) / 180) * Math.cos((lat2 * Math.PI) / 180) *
    Math.sin(dLon / 2) ** 2;
  return +(R * 2 * Math.atan2(Math.sqrt(a), Math.sqrt(1 - a))).toFixed(2);
}

module.exports = { checkIn, checkOut, getHistory, getTodayStatus };
