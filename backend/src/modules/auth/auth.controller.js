const bcrypt = require('bcryptjs');
const jwt = require('jsonwebtoken');
const { sequelize } = require('../../config/database');

const login = async (req, res) => {
  try {
    const { email, password } = req.body;
    if (!email || !password) {
      return res.status(400).json({ error: 'Email and password required' });
    }

    const [employees] = await sequelize.query(
      'SELECT * FROM employees WHERE email = ? AND status = "active" LIMIT 1',
      { replacements: [email] }
    );

    const employee = employees[0];
    if (!employee) return res.status(401).json({ error: 'Invalid credentials' });

    const isMatch = await bcrypt.compare(password, employee.password_hash);
    if (!isMatch) return res.status(401).json({ error: 'Invalid credentials' });

    const token = jwt.sign(
      {
        id: employee.id,
        name: employee.name,
        role: employee.role,
        branch_id: employee.branch_id,
        email: employee.email,
      },
      process.env.JWT_SECRET,
      { expiresIn: process.env.JWT_EXPIRES_IN || '7d' }
    );

    // Remove sensitive data
    delete employee.password_hash;

    return res.json({
      message: 'Login successful',
      token,
      user: employee,
    });
  } catch (err) {
    console.error('Login error:', err);
    return res.status(500).json({ error: 'Server error' });
  }
};

const logout = async (req, res) => {
  // With JWT, logout is handled client-side by deleting the token
  return res.json({ message: 'Logged out successfully' });
};

const getProfile = async (req, res) => {
  try {
    const [employees] = await sequelize.query(
      `SELECT e.*, b.name as branch_name
       FROM employees e
       LEFT JOIN branches b ON e.branch_id = b.id
       WHERE e.id = ?`,
      { replacements: [req.user.id] }
    );
    if (!employees[0]) return res.status(404).json({ error: 'User not found' });
    delete employees[0].password_hash;
    return res.json(employees[0]);
  } catch (err) {
    return res.status(500).json({ error: 'Server error' });
  }
};

const changePassword = async (req, res) => {
  try {
    const { current_password, new_password } = req.body;
    const [employees] = await sequelize.query(
      'SELECT * FROM employees WHERE id = ?',
      { replacements: [req.user.id] }
    );
    const employee = employees[0];
    const isMatch = await bcrypt.compare(current_password, employee.password_hash);
    if (!isMatch) return res.status(400).json({ error: 'Current password incorrect' });

    const hash = await bcrypt.hash(new_password, 10);
    await sequelize.query(
      'UPDATE employees SET password_hash = ? WHERE id = ?',
      { replacements: [hash, req.user.id] }
    );
    return res.json({ message: 'Password changed successfully' });
  } catch (err) {
    return res.status(500).json({ error: 'Server error' });
  }
};

module.exports = { login, logout, getProfile, changePassword };
