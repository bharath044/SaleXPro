/**
 * SALES & SERVICE APP — DATABASE SEED SCRIPT
 *
 * Run from backend folder:
 *   node seed_users.js
 *
 * Creates: branches table + employees table + all login users
 */

require('dotenv').config();
const bcrypt = require('bcryptjs');
const mysql = require('mysql2/promise');

const DB_CONFIG = {
  host:     process.env.DB_HOST     || 'localhost',
  port:     process.env.DB_PORT     || 3306,
  user:     process.env.DB_USER     || 'root',
  password: process.env.DB_PASSWORD || '',
  database: process.env.DB_NAME     || 'sales_service_db',
  multipleStatements: true,
};

const PASSWORD = 'admin@123';

// ── All Login Users ────────────────────────────────────────────
const users = [
  { name: 'Super Admin',           emp_code: 'EMP001', role: 'super_admin',      email: 'admin@salesapp.com',                  branch_id: 1, phone: '9000000001', dept: 'Admin' },
  { name: 'Ravi Kumar',            emp_code: 'EMP002', role: 'branch_manager',   email: 'manager.hq@salesapp.com',             branch_id: 1, phone: '9000000002', dept: 'Management' },
  { name: 'Suresh Babu',           emp_code: 'EMP003', role: 'branch_manager',   email: 'manager.madurai@salesapp.com',        branch_id: 2, phone: '9000000003', dept: 'Management' },
  { name: 'Priya Devi',            emp_code: 'EMP004', role: 'branch_manager',   email: 'manager.coimbatore@salesapp.com',     branch_id: 3, phone: '9000000004', dept: 'Management' },
  { name: 'Karthik Raja',          emp_code: 'EMP005', role: 'sales_head',       email: 'saleshead@salesapp.com',              branch_id: 1, phone: '9000000005', dept: 'Sales' },
  { name: 'Anand Vel',             emp_code: 'EMP006', role: 'sales_person',     email: 'sales1@salesapp.com',                 branch_id: 1, phone: '9000000006', dept: 'Sales' },
  { name: 'Meena Kumari',          emp_code: 'EMP007', role: 'sales_person',     email: 'sales2@salesapp.com',                 branch_id: 2, phone: '9000000007', dept: 'Sales' },
  { name: 'Vijay Anand',           emp_code: 'EMP008', role: 'service_head',     email: 'servicehead@salesapp.com',            branch_id: 1, phone: '9000000008', dept: 'Service' },
  { name: 'Murugan S',             emp_code: 'EMP009', role: 'engineer',         email: 'engineer1@salesapp.com',              branch_id: 1, phone: '9000000009', dept: 'Service' },
  { name: 'Dinesh Kumar',          emp_code: 'EMP010', role: 'engineer',         email: 'engineer2@salesapp.com',              branch_id: 2, phone: '9000000010', dept: 'Service' },
  { name: 'Lakshmi Priya',         emp_code: 'EMP011', role: 'accounts',         email: 'accounts@salesapp.com',               branch_id: 1, phone: '9000000011', dept: 'Accounts' },
  { name: 'Deepa R',               emp_code: 'EMP012', role: 'telecaller',       email: 'telecaller1@salesapp.com',            branch_id: 1, phone: '9000000012', dept: 'Sales' },
  { name: 'Kavitha M',             emp_code: 'EMP013', role: 'telecaller',       email: 'telecaller2@salesapp.com',            branch_id: 2, phone: '9000000013', dept: 'Sales' },
];

async function seed() {
  let conn;
  try {
    // Connect without DB first to create it if needed
    const initConn = await mysql.createConnection({
      host: DB_CONFIG.host,
      port: DB_CONFIG.port,
      user: DB_CONFIG.user,
      password: DB_CONFIG.password,
      multipleStatements: true,
    });
    await initConn.execute(`CREATE DATABASE IF NOT EXISTS \`${DB_CONFIG.database}\``);
    await initConn.end();

    conn = await mysql.createConnection(DB_CONFIG);
    console.log('✅ Connected to MySQL\n');

    // ── Create branches table ──────────────────────────────────
    await conn.execute(`
      CREATE TABLE IF NOT EXISTS branches (
        id           INT AUTO_INCREMENT PRIMARY KEY,
        name         VARCHAR(100) NOT NULL,
        address      VARCHAR(255),
        city         VARCHAR(100),
        phone        VARCHAR(20),
        status       ENUM('active','inactive') DEFAULT 'active',
        created_at   TIMESTAMP DEFAULT CURRENT_TIMESTAMP,
        updated_at   TIMESTAMP DEFAULT CURRENT_TIMESTAMP ON UPDATE CURRENT_TIMESTAMP
      )
    `);

    // ── Create employees table ─────────────────────────────────
    await conn.execute(`
      CREATE TABLE IF NOT EXISTS employees (
        id             INT AUTO_INCREMENT PRIMARY KEY,
        branch_id      INT NOT NULL,
        name           VARCHAR(100) NOT NULL,
        employee_code  VARCHAR(20) UNIQUE,
        role           ENUM('super_admin','branch_manager','sales_head','sales_person',
                            'service_head','engineer','accounts','telecaller') NOT NULL,
        email          VARCHAR(150) UNIQUE NOT NULL,
        password_hash  VARCHAR(255) NOT NULL,
        phone          VARCHAR(20),
        department     VARCHAR(100),
        profile_image  VARCHAR(255),
        status         ENUM('active','inactive') DEFAULT 'active',
        joining_date   DATE,
        created_at     TIMESTAMP DEFAULT CURRENT_TIMESTAMP,
        updated_at     TIMESTAMP DEFAULT CURRENT_TIMESTAMP ON UPDATE CURRENT_TIMESTAMP,
        FOREIGN KEY (branch_id) REFERENCES branches(id)
      )
    `);
    console.log('✅ Tables ready\n');

    // ── Check & add missing columns to branches ───────────────
    const [cols] = await conn.execute(`SHOW COLUMNS FROM branches`);
    const colNames = cols.map(c => c.Field);
    if (!colNames.includes('phone'))   await conn.execute(`ALTER TABLE branches ADD COLUMN phone VARCHAR(20)`);
    if (!colNames.includes('address')) await conn.execute(`ALTER TABLE branches ADD COLUMN address VARCHAR(255)`);
    if (!colNames.includes('city'))    await conn.execute(`ALTER TABLE branches ADD COLUMN city VARCHAR(100)`);

    // ── Insert branches ────────────────────────────────────────
    const branches = [
      [1, 'Head Office',           '12 Main Road, Chennai',      'Chennai',     '044-11111111'],
      [2, 'Branch - Madurai',      '56 Anna Nagar, Madurai',     'Madurai',     '0452-2222222'],
      [3, 'Branch - Coimbatore',   '78 RS Puram, Coimbatore',    'Coimbatore',  '0422-3333333'],
    ];
    console.log('📌 Inserting branches...');
    for (const [id, name, address, city, phone] of branches) {
      await conn.execute(
        `INSERT IGNORE INTO branches (id, name, address, city, phone) VALUES (?, ?, ?, ?, ?)`,
        [id, name, address, city, phone]
      );
      console.log(`   ✔ Branch ${id}: ${name}`);
    }

    // ── Hash password ──────────────────────────────────────────
    console.log(`\n🔐 Hashing password "${PASSWORD}"...`);
    const hash = await bcrypt.hash(PASSWORD, 10);

    // ── Insert users ───────────────────────────────────────────
    console.log('\n👤 Inserting employees...');
    for (const u of users) {
      await conn.execute(
        `INSERT IGNORE INTO employees
           (branch_id, name, employee_code, role, email, password_hash, phone, department, status, joining_date)
         VALUES (?, ?, ?, ?, ?, ?, ?, ?, 'active', '2024-01-01')`,
        [u.branch_id, u.name, u.emp_code, u.role, u.email, hash, u.phone, u.dept]
      );
      console.log(`   ✔ ${u.role.padEnd(18)} | ${u.email}`);
    }

    // ── Print credentials table ────────────────────────────────
    console.log('\n');
    console.log('╔══════════════════════════════════════════════════════════════════════╗');
    console.log('║           ALL LOGIN CREDENTIALS — PASSWORD: admin@123               ║');
    console.log('╠══════════════════════════════════════════╦═══════════════════════════╣');
    console.log('║  ROLE                                    ║  EMAIL                    ║');
    console.log('╠══════════════════════════════════════════╬═══════════════════════════╣');
    for (const u of users) {
      console.log(`║  ${u.role.padEnd(40)}║  ${u.email.padEnd(25)}║`);
    }
    console.log('╚══════════════════════════════════════════╩═══════════════════════════╝');
    console.log('\n🎉 Seed complete! Open your app and login with any email above.\n');

  } catch (err) {
    console.error('\n❌ Seed failed:', err.message);
    if (err.message.includes('ECONNREFUSED')) {
      console.error('   ➜ XAMPP MySQL running-ஆ இருக்கா? Start பண்ணுங்க!');
    }
    process.exit(1);
  } finally {
    if (conn) await conn.end();
  }
}

seed();
