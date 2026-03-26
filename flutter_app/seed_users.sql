-- ============================================================
--  SALES & SERVICE APP — DATABASE SEED SCRIPT
--  Run this in your MySQL / PostgreSQL database
--  All passwords are hashed with bcrypt (rounds=10)
--  Plain-text passwords are shown in comments
-- ============================================================

-- ── 1. BRANCHES ─────────────────────────────────────────────
INSERT INTO branches (id, name, address, city, phone, status, created_at) VALUES
(1, 'Head Office',     '12 Main Road, Chennai',    'Chennai',   '044-11111111', 'active', NOW()),
(2, 'Branch - Madurai','56 Anna Nagar, Madurai',   'Madurai',   '0452-2222222', 'active', NOW()),
(3, 'Branch - Coimbatore','78 RS Puram, Coimbatore','Coimbatore','0422-3333333','active', NOW());

-- ── 2. USERS (All Roles) ─────────────────────────────────────
-- Passwords hashed with bcrypt (cost=10)
-- Plain passwords shown in comment beside each row

INSERT INTO users (
  id, branch_id, name, employee_code, role, email, password_hash,
  phone, department, status, joining_date, created_at
) VALUES

-- ── SUPER ADMIN (Full Access - All Branches) ──
(1,  1, 'Super Admin',        'EMP001', 'super_admin',
 'admin@salesapp.com',
 '$2b$10$92IXUNpkjO0rOQ5byMi.Ye4oKoEa3Ro9llC/.og/at2.ucrm3OBfK',
 -- Password: admin@123
 '9000000001', 'Admin', 'active', '2024-01-01', NOW()),

-- ── BRANCH MANAGER (Branch-wise Access) ──
(2,  1, 'Ravi Kumar',         'EMP002', 'branch_manager',
 'manager.hq@salesapp.com',
 '$2b$10$92IXUNpkjO0rOQ5byMi.Ye4oKoEa3Ro9llC/.og/at2.ucrm3OBfK',
 -- Password: admin@123
 '9000000002', 'Management', 'active', '2024-01-05', NOW()),

(3,  2, 'Suresh Babu',        'EMP003', 'branch_manager',
 'manager.madurai@salesapp.com',
 '$2b$10$92IXUNpkjO0rOQ5byMi.Ye4oKoEa3Ro9llC/.og/at2.ucrm3OBfK',
 -- Password: admin@123
 '9000000003', 'Management', 'active', '2024-01-05', NOW()),

(4,  3, 'Priya Devi',         'EMP004', 'branch_manager',
 'manager.coimbatore@salesapp.com',
 '$2b$10$92IXUNpkjO0rOQ5byMi.Ye4oKoEa3Ro9llC/.og/at2.ucrm3OBfK',
 -- Password: admin@123
 '9000000004', 'Management', 'active', '2024-01-05', NOW()),

-- ── SALES HEAD ──
(5,  1, 'Karthik Raja',       'EMP005', 'sales_head',
 'saleshead@salesapp.com',
 '$2b$10$92IXUNpkjO0rOQ5byMi.Ye4oKoEa3Ro9llC/.og/at2.ucrm3OBfK',
 -- Password: admin@123
 '9000000005', 'Sales', 'active', '2024-01-10', NOW()),

-- ── SALES PERSON ──
(6,  1, 'Anand Vel',          'EMP006', 'sales_person',
 'sales1@salesapp.com',
 '$2b$10$92IXUNpkjO0rOQ5byMi.Ye4oKoEa3Ro9llC/.og/at2.ucrm3OBfK',
 -- Password: admin@123
 '9000000006', 'Sales', 'active', '2024-02-01', NOW()),

(7,  2, 'Meena Kumari',       'EMP007', 'sales_person',
 'sales2@salesapp.com',
 '$2b$10$92IXUNpkjO0rOQ5byMi.Ye4oKoEa3Ro9llC/.og/at2.ucrm3OBfK',
 -- Password: admin@123
 '9000000007', 'Sales', 'active', '2024-02-01', NOW()),

-- ── SERVICE HEAD ──
(8,  1, 'Vijay Anand',        'EMP008', 'service_head',
 'servicehead@salesapp.com',
 '$2b$10$92IXUNpkjO0rOQ5byMi.Ye4oKoEa3Ro9llC/.og/at2.ucrm3OBfK',
 -- Password: admin@123
 '9000000008', 'Service', 'active', '2024-01-10', NOW()),

-- ── ENGINEER ──
(9,  1, 'Murugan S',          'EMP009', 'engineer',
 'engineer1@salesapp.com',
 '$2b$10$92IXUNpkjO0rOQ5byMi.Ye4oKoEa3Ro9llC/.og/at2.ucrm3OBfK',
 -- Password: admin@123
 '9000000009', 'Service', 'active', '2024-02-15', NOW()),

(10, 2, 'Dinesh Kumar',       'EMP010', 'engineer',
 'engineer2@salesapp.com',
 '$2b$10$92IXUNpkjO0rOQ5byMi.Ye4oKoEa3Ro9llC/.og/at2.ucrm3OBfK',
 -- Password: admin@123
 '9000000010', 'Service', 'active', '2024-02-15', NOW()),

-- ── ACCOUNTS ──
(11, 1, 'Lakshmi Priya',      'EMP011', 'accounts',
 'accounts@salesapp.com',
 '$2b$10$92IXUNpkjO0rOQ5byMi.Ye4oKoEa3Ro9llC/.og/at2.ucrm3OBfK',
 -- Password: admin@123
 '9000000011', 'Accounts', 'active', '2024-01-10', NOW()),

-- ── TELECALLER ──
(12, 1, 'Deepa R',            'EMP012', 'telecaller',
 'telecaller1@salesapp.com',
 '$2b$10$92IXUNpkjO0rOQ5byMi.Ye4oKoEa3Ro9llC/.og/at2.ucrm3OBfK',
 -- Password: admin@123
 '9000000012', 'Sales', 'active', '2024-03-01', NOW()),

(13, 2, 'Kavitha M',          'EMP013', 'telecaller',
 'telecaller2@salesapp.com',
 '$2b$10$92IXUNpkjO0rOQ5byMi.Ye4oKoEa3Ro9llC/.og/at2.ucrm3OBfK',
 -- Password: admin@123
 '9000000013', 'Sales', 'active', '2024-03-01', NOW());

-- ── 3. VERIFY INSERT ─────────────────────────────────────────
SELECT id, name, role, email, branch_id, status FROM users ORDER BY id;
