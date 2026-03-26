/**
 * Fix all employee passwords to: admin@123
 * Run: node fix_passwords.js
 */

require('dotenv').config();
const bcrypt = require('bcryptjs');
const mysql = require('mysql2/promise');

async function fixPasswords() {
  const conn = await mysql.createConnection({
    host:     process.env.DB_HOST     || 'localhost',
    port:     process.env.DB_PORT     || 3306,
    user:     process.env.DB_USER     || 'root',
    password: process.env.DB_PASSWORD || '',
    database: process.env.DB_NAME     || 'sales_service_db',
  });

  const newPassword = 'admin@123';
  const hash = await bcrypt.hash(newPassword, 10);

  console.log('\n🔐 New hash for "admin@123":', hash);

  await conn.execute(`UPDATE employees SET password_hash = ?`, [hash]);

  const [rows] = await conn.execute(`SELECT id, name, role, email FROM employees`);

  console.log('\n✅ Password updated for all employees:\n');
  console.log('┌─────────────────────────────────────────────────────────────┐');
  console.log('│  EMAIL                              PASSWORD                 │');
  console.log('├─────────────────────────────────────────────────────────────┤');
  for (const r of rows) {
    console.log(`│  ${r.email.padEnd(35)} admin@123               │`);
  }
  console.log('└─────────────────────────────────────────────────────────────┘');
  console.log('\n🎉 Done! Now login with any email above and password: admin@123\n');

  await conn.end();
}

fixPasswords().catch(err => {
  console.error('❌ Error:', err.message);
  process.exit(1);
});
