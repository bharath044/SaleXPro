require('dotenv').config();
const express = require('express');
const cors = require('cors');
const helmet = require('helmet');
const morgan = require('morgan');
const compression = require('compression');
const rateLimit = require('express-rate-limit');
const { sequelize } = require('./config/database');

// Route Imports
const authRoutes = require('./modules/auth/auth.routes');
const branchRoutes = require('./modules/branch/branch.routes');
const employeeRoutes = require('./modules/employees/employees.routes');
const attendanceRoutes = require('./modules/attendance/attendance.routes');
const customerRoutes = require('./modules/customers/customers.routes');
const salesRoutes = require('./modules/sales/sales.routes');
const serviceRoutes = require('./modules/service/service.routes');
const ispRoutes = require('./modules/isp/isp.routes');
const billingRoutes = require('./modules/billing/billing.routes');
const targetRoutes = require('./modules/targets/targets.routes');
const feedbackRoutes = require('./modules/feedback/feedback.routes');
const dashboardRoutes = require('./modules/dashboard/dashboard.routes');

// Cron Jobs
require('./jobs/warrantyAlert.job');
require('./jobs/followupReminder.job');
require('./jobs/weeklyReport.job');

const app = express();
const PORT = process.env.PORT || 3000;

// ── Security & Middleware ──────────────────────────────────────
app.use(helmet());
app.use(cors({ origin: '*', methods: ['GET', 'POST', 'PUT', 'DELETE', 'PATCH'] }));
app.use(compression());
app.use(morgan('dev'));
app.use(express.json({ limit: '10mb' }));
app.use(express.urlencoded({ extended: true }));

// Rate Limiting
app.use('/api', rateLimit({
  windowMs: 15 * 60 * 1000,
  max: 200,
  message: { error: 'Too many requests. Please try again later.' },
}));

// Static files (uploaded images)
app.use('/uploads', express.static('uploads'));

// ── API Routes ─────────────────────────────────────────────────
const api = '/api/v1';
app.use(`${api}/auth`, authRoutes);
app.use(`${api}/branches`, branchRoutes);
app.use(`${api}/employees`, employeeRoutes);
app.use(`${api}/attendance`, attendanceRoutes);
app.use(`${api}/customers`, customerRoutes);
app.use(`${api}/sales`, salesRoutes);
app.use(`${api}/service`, serviceRoutes);
app.use(`${api}/isp`, ispRoutes);
app.use(`${api}/billing`, billingRoutes);
app.use(`${api}/targets`, targetRoutes);
app.use(`${api}/feedback`, feedbackRoutes);
app.use(`${api}/dashboard`, dashboardRoutes);

// Health Check
app.get('/health', (req, res) => res.json({ status: 'OK', timestamp: new Date() }));

// 404 Handler
app.use('*', (req, res) => res.status(404).json({ error: 'Route not found' }));

// Global Error Handler
app.use((err, req, res, next) => {
  console.error(err.stack);
  res.status(err.status || 500).json({
    error: err.message || 'Internal Server Error',
    ...(process.env.NODE_ENV === 'development' && { stack: err.stack }),
  });
});

// ── Start Server ───────────────────────────────────────────────
async function startServer() {
  try {
    await sequelize.authenticate();
    console.log('✅ Database connected');
    await sequelize.sync({ alter: false }); // Use migrations in production
    app.listen(PORT, () => console.log(`🚀 Server running on port ${PORT}`));
  } catch (err) {
    console.error('❌ Failed to start server:', err);
    process.exit(1);
  }
}

startServer();

module.exports = app;
