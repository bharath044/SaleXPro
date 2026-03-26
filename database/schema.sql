-- ============================================================
--  Sales, Service & ISP Management System — MySQL Schema
--  Tech Stack: Flutter + Node.js + MySQL
--  Generated: 2026-03-23
-- ============================================================

CREATE DATABASE IF NOT EXISTS sales_service_db CHARACTER SET utf8mb4 COLLATE utf8mb4_unicode_ci;
USE sales_service_db;

-- ── BRANCHES ──────────────────────────────────────────────────
CREATE TABLE branches (
  id            INT AUTO_INCREMENT PRIMARY KEY,
  name          VARCHAR(100) NOT NULL,
  branch_code   VARCHAR(20) UNIQUE NOT NULL,
  address       TEXT,
  city          VARCHAR(80),
  state         VARCHAR(80),
  pincode       VARCHAR(10),
  contact_number VARCHAR(15),
  email         VARCHAR(100),
  manager_name  VARCHAR(100),
  lat           DECIMAL(10, 7),
  lng           DECIMAL(10, 7),
  status        ENUM('active', 'inactive') DEFAULT 'active',
  created_at    TIMESTAMP DEFAULT CURRENT_TIMESTAMP,
  updated_at    TIMESTAMP DEFAULT CURRENT_TIMESTAMP ON UPDATE CURRENT_TIMESTAMP
);

-- ── EMPLOYEES ─────────────────────────────────────────────────
CREATE TABLE employees (
  id            INT AUTO_INCREMENT PRIMARY KEY,
  branch_id     INT NOT NULL,
  name          VARCHAR(100) NOT NULL,
  employee_code VARCHAR(20) UNIQUE,
  role          ENUM('super_admin','branch_manager','sales_head','sales_person',
                     'service_head','engineer','accounts','telecaller') NOT NULL,
  phone         VARCHAR(15) UNIQUE,
  email         VARCHAR(100) UNIQUE NOT NULL,
  password_hash VARCHAR(255) NOT NULL,
  department    VARCHAR(80),
  profile_image VARCHAR(255),
  fcm_token     VARCHAR(255),               -- Firebase push notification token
  status        ENUM('active','inactive','on_leave') DEFAULT 'active',
  joining_date  DATE,
  created_at    TIMESTAMP DEFAULT CURRENT_TIMESTAMP,
  updated_at    TIMESTAMP DEFAULT CURRENT_TIMESTAMP ON UPDATE CURRENT_TIMESTAMP,
  FOREIGN KEY (branch_id) REFERENCES branches(id)
);

-- ── CUSTOMERS / SUBSCRIBERS ───────────────────────────────────
CREATE TABLE customers (
  id            INT AUTO_INCREMENT PRIMARY KEY,
  branch_id     INT NOT NULL,
  name          VARCHAR(100) NOT NULL,
  phone         VARCHAR(15),
  email         VARCHAR(100),
  address       TEXT,
  city          VARCHAR(80),
  lat           DECIMAL(10, 7),
  lng           DECIMAL(10, 7),
  customer_type ENUM('retail','isp_subscriber','corporate') DEFAULT 'retail',
  status        ENUM('active','inactive') DEFAULT 'active',
  created_by    INT,
  created_at    TIMESTAMP DEFAULT CURRENT_TIMESTAMP,
  updated_at    TIMESTAMP DEFAULT CURRENT_TIMESTAMP ON UPDATE CURRENT_TIMESTAMP,
  FOREIGN KEY (branch_id) REFERENCES branches(id),
  FOREIGN KEY (created_by) REFERENCES employees(id)
);

-- ── PRODUCTS ──────────────────────────────────────────────────
CREATE TABLE products (
  id            INT AUTO_INCREMENT PRIMARY KEY,
  name          VARCHAR(150) NOT NULL,
  brand         VARCHAR(80),
  model         VARCHAR(80),
  part_no       VARCHAR(80),
  category      VARCHAR(80),
  warranty_days INT DEFAULT 365,
  price         DECIMAL(10, 2),
  status        ENUM('active','inactive') DEFAULT 'active',
  created_at    TIMESTAMP DEFAULT CURRENT_TIMESTAMP
);

-- ── ATTENDANCE ────────────────────────────────────────────────
CREATE TABLE attendance (
  id              INT AUTO_INCREMENT PRIMARY KEY,
  employee_id     INT NOT NULL,
  branch_id       INT NOT NULL,
  check_in_time   DATETIME NOT NULL,
  check_out_time  DATETIME,
  check_in_lat    DECIMAL(10, 7),
  check_in_lng    DECIMAL(10, 7),
  check_out_lat   DECIMAL(10, 7),
  check_out_lng   DECIMAL(10, 7),
  check_in_image  VARCHAR(255),
  check_out_image VARCHAR(255),
  distance_km     DECIMAL(8, 2) DEFAULT 0,
  device_info     VARCHAR(255),
  remarks         TEXT,
  created_at      TIMESTAMP DEFAULT CURRENT_TIMESTAMP,
  FOREIGN KEY (employee_id) REFERENCES employees(id),
  FOREIGN KEY (branch_id) REFERENCES branches(id),
  INDEX idx_employee_date (employee_id, check_in_time)
);

-- ── SALES VISITS ──────────────────────────────────────────────
CREATE TABLE sales_visits (
  id            INT AUTO_INCREMENT PRIMARY KEY,
  branch_id     INT NOT NULL,
  employee_id   INT NOT NULL,
  customer_id   INT NOT NULL,
  visit_time    DATETIME NOT NULL,
  lat           DECIMAL(10, 7),
  lng           DECIMAL(10, 7),
  purpose       VARCHAR(255),
  status        ENUM('scheduled','visited','no_response','follow_up',
                     'converted','closed') DEFAULT 'scheduled',
  remarks       TEXT,
  next_followup DATETIME,
  created_at    TIMESTAMP DEFAULT CURRENT_TIMESTAMP,
  updated_at    TIMESTAMP DEFAULT CURRENT_TIMESTAMP ON UPDATE CURRENT_TIMESTAMP,
  FOREIGN KEY (branch_id) REFERENCES branches(id),
  FOREIGN KEY (employee_id) REFERENCES employees(id),
  FOREIGN KEY (customer_id) REFERENCES customers(id)
);

-- ── LEADS ─────────────────────────────────────────────────────
CREATE TABLE leads (
  id            INT AUTO_INCREMENT PRIMARY KEY,
  branch_id     INT NOT NULL,
  employee_id   INT NOT NULL,
  customer_id   INT,
  lead_source   ENUM('walk_in','telecall','reference','online','campaign') DEFAULT 'telecall',
  product_interest VARCHAR(255),
  status        ENUM('new','contacted','interested','negotiation',
                     'converted','lost') DEFAULT 'new',
  notes         TEXT,
  follow_up_date DATE,
  created_at    TIMESTAMP DEFAULT CURRENT_TIMESTAMP,
  updated_at    TIMESTAMP DEFAULT CURRENT_TIMESTAMP ON UPDATE CURRENT_TIMESTAMP,
  FOREIGN KEY (branch_id) REFERENCES branches(id),
  FOREIGN KEY (employee_id) REFERENCES employees(id),
  FOREIGN KEY (customer_id) REFERENCES customers(id)
);

-- ── ORDERS ────────────────────────────────────────────────────
CREATE TABLE orders (
  id                  INT AUTO_INCREMENT PRIMARY KEY,
  branch_id           INT NOT NULL,
  employee_id         INT NOT NULL,
  customer_id         INT NOT NULL,
  product_id          INT NOT NULL,
  order_date          DATE NOT NULL,
  amount              DECIMAL(12, 2) NOT NULL,
  discount            DECIMAL(10, 2) DEFAULT 0,
  final_amount        DECIMAL(12, 2) NOT NULL,
  credit_days         INT DEFAULT 0,
  payment_status      ENUM('pending','partial','paid') DEFAULT 'pending',
  delivery_date       DATE,
  warranty_days       INT DEFAULT 365,
  warranty_end_date   DATE,
  warranty_alert_sent TINYINT(1) DEFAULT 0,
  status              ENUM('pending','processing','delivered','cancelled') DEFAULT 'pending',
  notes               TEXT,
  created_at          TIMESTAMP DEFAULT CURRENT_TIMESTAMP,
  updated_at          TIMESTAMP DEFAULT CURRENT_TIMESTAMP ON UPDATE CURRENT_TIMESTAMP,
  FOREIGN KEY (branch_id) REFERENCES branches(id),
  FOREIGN KEY (employee_id) REFERENCES employees(id),
  FOREIGN KEY (customer_id) REFERENCES customers(id),
  FOREIGN KEY (product_id) REFERENCES products(id)
);

-- ── SERVICE TICKETS ───────────────────────────────────────────
CREATE TABLE service_tickets (
  id                  INT AUTO_INCREMENT PRIMARY KEY,
  case_id             VARCHAR(20) UNIQUE NOT NULL,
  branch_id           INT NOT NULL,
  customer_id         INT NOT NULL,
  assigned_engineer   INT,
  product_id          INT,
  complaint_type      VARCHAR(100),
  description         TEXT,
  priority            ENUM('low','medium','high','critical') DEFAULT 'medium',
  status              ENUM('open','assigned','in_progress','resolved','closed',
                           'reopened') DEFAULT 'open',
  assigned_at         DATETIME,
  started_at          DATETIME,
  resolved_at         DATETIME,
  closed_at           DATETIME,
  distance_travelled  DECIMAL(8, 2),
  time_spent_minutes  INT,
  resolution_notes    TEXT,
  before_photo        VARCHAR(255),
  after_photo         VARCHAR(255),
  created_at          TIMESTAMP DEFAULT CURRENT_TIMESTAMP,
  updated_at          TIMESTAMP DEFAULT CURRENT_TIMESTAMP ON UPDATE CURRENT_TIMESTAMP,
  FOREIGN KEY (branch_id) REFERENCES branches(id),
  FOREIGN KEY (customer_id) REFERENCES customers(id),
  FOREIGN KEY (assigned_engineer) REFERENCES employees(id),
  FOREIGN KEY (product_id) REFERENCES products(id),
  INDEX idx_case_id (case_id),
  INDEX idx_status (status)
);

-- ── AMC / ASC CONTRACTS ───────────────────────────────────────
CREATE TABLE amc_contracts (
  id            INT AUTO_INCREMENT PRIMARY KEY,
  branch_id     INT NOT NULL,
  customer_id   INT NOT NULL,
  product_id    INT NOT NULL,
  contract_type ENUM('amc','asc') NOT NULL,
  start_date    DATE NOT NULL,
  end_date      DATE NOT NULL,
  amount        DECIMAL(10, 2),
  status        ENUM('active','expired','cancelled') DEFAULT 'active',
  alert_sent    TINYINT(1) DEFAULT 0,
  created_by    INT,
  created_at    TIMESTAMP DEFAULT CURRENT_TIMESTAMP,
  FOREIGN KEY (branch_id) REFERENCES branches(id),
  FOREIGN KEY (customer_id) REFERENCES customers(id),
  FOREIGN KEY (product_id) REFERENCES products(id),
  FOREIGN KEY (created_by) REFERENCES employees(id)
);

-- ── ISP SUBSCRIBERS ───────────────────────────────────────────
CREATE TABLE isp_subscribers (
  id                INT AUTO_INCREMENT PRIMARY KEY,
  branch_id         INT NOT NULL,
  customer_id       INT NOT NULL,
  subscriber_id     VARCHAR(30) UNIQUE NOT NULL,
  plan_name         VARCHAR(100),
  speed_mbps        INT,
  monthly_charge    DECIMAL(10, 2),
  installation_date DATE,
  connection_type   ENUM('fiber','cable','wireless') DEFAULT 'fiber',
  olt_id            INT,
  port_no           VARCHAR(20),
  ip_address        VARCHAR(20),
  status            ENUM('active','suspended','terminated') DEFAULT 'active',
  created_at        TIMESTAMP DEFAULT CURRENT_TIMESTAMP,
  updated_at        TIMESTAMP DEFAULT CURRENT_TIMESTAMP ON UPDATE CURRENT_TIMESTAMP,
  FOREIGN KEY (branch_id) REFERENCES branches(id),
  FOREIGN KEY (customer_id) REFERENCES customers(id)
);

-- ── ISP BILLING ───────────────────────────────────────────────
CREATE TABLE invoices (
  id              INT AUTO_INCREMENT PRIMARY KEY,
  branch_id       INT NOT NULL,
  customer_id     INT NOT NULL,
  subscriber_id   INT,
  invoice_number  VARCHAR(30) UNIQUE NOT NULL,
  invoice_date    DATE NOT NULL,
  due_date        DATE,
  amount          DECIMAL(10, 2) NOT NULL,
  paid_amount     DECIMAL(10, 2) DEFAULT 0,
  status          ENUM('pending','paid','partial','overdue') DEFAULT 'pending',
  payment_method  ENUM('cash','upi','bank_transfer','cheque'),
  payment_date    DATE,
  notes           TEXT,
  created_by      INT,
  created_at      TIMESTAMP DEFAULT CURRENT_TIMESTAMP,
  FOREIGN KEY (branch_id) REFERENCES branches(id),
  FOREIGN KEY (customer_id) REFERENCES customers(id),
  FOREIGN KEY (subscriber_id) REFERENCES isp_subscribers(id),
  FOREIGN KEY (created_by) REFERENCES employees(id)
);

-- ── TARGETS ───────────────────────────────────────────────────
CREATE TABLE targets (
  id            INT AUTO_INCREMENT PRIMARY KEY,
  branch_id     INT NOT NULL,
  employee_id   INT,                         -- NULL = branch-level target
  target_type   ENUM('sales_revenue','sales_visits','service_tickets',
                     'lead_conversion','branch_revenue') NOT NULL,
  period_type   ENUM('monthly','quarterly','yearly') DEFAULT 'monthly',
  period_value  VARCHAR(10) NOT NULL,         -- e.g. '2026-03', '2026-Q1'
  target_value  DECIMAL(12, 2) NOT NULL,
  achieved      DECIMAL(12, 2) DEFAULT 0,
  created_at    TIMESTAMP DEFAULT CURRENT_TIMESTAMP,
  FOREIGN KEY (branch_id) REFERENCES branches(id),
  FOREIGN KEY (employee_id) REFERENCES employees(id)
);

-- ── FEEDBACK ──────────────────────────────────────────────────
CREATE TABLE feedback (
  id            INT AUTO_INCREMENT PRIMARY KEY,
  branch_id     INT NOT NULL,
  customer_id   INT NOT NULL,
  ticket_id     INT,
  employee_id   INT,
  rating        TINYINT NOT NULL CHECK (rating BETWEEN 1 AND 5),
  comments      TEXT,
  feedback_type ENUM('service','sales','general') DEFAULT 'service',
  created_at    TIMESTAMP DEFAULT CURRENT_TIMESTAMP,
  FOREIGN KEY (branch_id) REFERENCES branches(id),
  FOREIGN KEY (customer_id) REFERENCES customers(id),
  FOREIGN KEY (ticket_id) REFERENCES service_tickets(id),
  FOREIGN KEY (employee_id) REFERENCES employees(id)
);

-- ── OLT / NETWORK EQUIPMENT ───────────────────────────────────
CREATE TABLE network_equipment (
  id            INT AUTO_INCREMENT PRIMARY KEY,
  branch_id     INT NOT NULL,
  equipment_type ENUM('olt','tower','router','switch') NOT NULL,
  name          VARCHAR(100) NOT NULL,
  ip_address    VARCHAR(20),
  lat           DECIMAL(10, 7),
  lng           DECIMAL(10, 7),
  total_ports   INT,
  used_ports    INT DEFAULT 0,
  status        ENUM('active','inactive','maintenance') DEFAULT 'active',
  installed_date DATE,
  created_at    TIMESTAMP DEFAULT CURRENT_TIMESTAMP,
  FOREIGN KEY (branch_id) REFERENCES branches(id)
);

-- ── NOTIFICATIONS (no Firebase — DB based) ───────────────────
CREATE TABLE notifications (
  id          INT AUTO_INCREMENT PRIMARY KEY,
  employee_id INT NOT NULL,
  title       VARCHAR(200) NOT NULL,
  body        TEXT,
  data        JSON,
  is_read     TINYINT(1) DEFAULT 0,
  created_at  TIMESTAMP DEFAULT CURRENT_TIMESTAMP,
  FOREIGN KEY (employee_id) REFERENCES employees(id),
  INDEX idx_employee_unread (employee_id, is_read)
);

-- ── SEED: Default Super Admin ─────────────────────────────────
-- Password: Admin@123 (bcrypt hash)
INSERT INTO branches (name, branch_code, city, status)
VALUES ('Head Office', 'HO001', 'Chennai', 'active');

INSERT INTO employees (branch_id, name, employee_code, role, email, password_hash, status)
VALUES (
  1,
  'Super Admin',
  'EMP001',
  'super_admin',
  'admin@company.com',
  '$2a$10$YKkE9./lZ7a1VIBtTa4nMOJCU3PqgJH.0z0EFpq9qvwfXNYj4ZlNO',  -- Admin@123
  'active'
);
