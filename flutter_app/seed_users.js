/**
 * SALES & SERVICE APP — NODE.JS SEED SCRIPT
 *
 * Usage:
 *   npm install bcrypt mysql2   (or pg for PostgreSQL)
 *   node seed_users.js
 *
 * This creates branches + all user roles with hashed passwords.
 */

const bcrypt = require('bcrypt');
const mysql = require('mysql2/promise'); // Change to 'pg' if using PostgreSQL

// ── DB Config ─────────────────────────────────────────────────
const DB_CONFIG = {
  host: 'localhost',
  user: 'root',          // 🔁 Change to your DB username
  password: '',          // 🔁 Change to your DB password
  database: 'sales_service_db', // 🔁 Change to your DB name
};

const PLAIN_PASSWORD = 'admin@123'; // Default password for all users

// ── All Users ─────────────────────────────────────────────────
const branches = [
  { id: 1, name: 'Head Office',          city: 'Chennai',     phone: '044-11111111' },
  { id: 2, name: 'Branch - Madurai',     city: 'Madurai',     phone: '0452-2222222' },
  { id: 3, name: 'Branch - Coimbatore',  city: 'Coimbatore',  phone: '0422-3333333' },
];

const users = [
  // id | branch_id | name                | emp_code | role             | email
  [1,  1, 'Super Admin',        'EMP001', 'super_admin',      'admin@salesapp.com'],
  [2,  1, 'Ravi Kumar',         'EMP002', 'branch_manager',   'manager.hq@salesapp.com'],
  [3,  2, 'Suresh Babu',        'EMP003', 'branch_manager',   'manager.madurai@salesapp.com'],
  [4,  3, 'Priya Devi',         'EMP004', 'branch_manager',   'manager.coimbatore@salesapp.com'],
  [5,  1, 'Karthik Raja',       'EMP005', 'sales_head',       'saleshead@salesapp.com'],
  [6,  1, 'Anand Vel',          'EMP006', 'sales_person',     'sales1@salesapp.com'],
  [7,  2, 'Meena Kumari',       'EMP007', 'sales_person',     'sales2@salesapp.com'],
  [8,  1, 'Vijay Anand',        'EMP008', 'service_head',     'servicehead@salesapp.com'],
  [9,  1, 'Murugan S',          'EMP009', 'engineer',         'engineer1@salesapp.com'],
  [10, 2, 'Dinesh Kumar',       'EMP010', 'engineer',         'engineer2@salesapp.com'],
  [11, 1, 'Lakshmi Priya',      'EMP011', 'accounts',         'accounts@salesapp.com'],
  [12, 1, 'Deepa R',            'EMP012', 'telecaller',       'telecaller1@salesapp.com'],
  [13, 2, 'Kavitha M',          'EMP013', 'telecaller',       'telecaller2@salesapp.com'],
];

// ── Run Seed ──────────────────────────────────────────────────
async function seed() {
  const conn = await mysql.createConnection(DB_CONFIG);
  console.log('✅ Connected to database\n');

  // Hash password once
  const hash = await bcrypt.hash(PLAIN_PASSWORD, 10);
  console.log(`🔐 Password hash for "${PLAIN_PASSWORD}":\n   ${hash}\n`);

  // Insert branches
  console.log('📌 Inserting branches...');
  for (const b of branches) {
    await conn.execute(
      `INSERT IGNORE INTO branches (id, name, city, phone, status, created_at)
       VALUES (?, ?, ?, ?, 'active', NOW())`,
      [b.id, b.name, b.city, b.phone]
    );
    console.log(`   Branch ${b.id}: ${b.name}`);
  }

  // Insert users
  console.log('\n👤 Inserting users...');
  for (const u of users) {
    const [id, branchId, name, empCode, role, email] = u;
    await conn.execute(
      `INSERT IGNORE INTO users
         (id, branch_id, name, employee_code, role, email, password_hash, status, joining_date, created_at)
       VALUES (?, ?, ?, ?, ?, ?, ?, 'active', '2024-01-01', NOW())`,
      [id, branchId, name, empCode, role, email, hash]
    );
    console.log(`   ✔ ${role.padEnd(18)} | ${email}`);
  }

  console.log('\n🎉 Seed complete! Login credentials:\n');
  console.log('┌─────────────────────────────────────────────────────────────────┐');
  console.log('│  ROLE               EMAIL                          PASSWORD      │');
  console.log('├─────────────────────────────────────────────────────────────────┤');
  for (const u of users) {
    const [, , , , role, email] = u;
    console.log(`│  ${role.padEnd(18)} ${email.padEnd(38)} ${PLAIN_PASSWORD}  │`);
  }
  console.log('└─────────────────────────────────────────────────────────────────┘');

  await conn.end();
}

seed().catch(err => {
  console.error('❌ Seed failed:', err.message);
  process.exit(1);
});
