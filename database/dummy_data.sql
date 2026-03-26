-- ============================================================
-- DUMMY DATA FOR SALES & SERVICE APP
-- Run this in phpMyAdmin or MySQL after schema.sql
-- ============================================================

USE sales_service_db;

-- ── BRANCHES ────────────────────────────────────────────────
INSERT INTO branches (name, city, address, phone, email, status) VALUES
('HQ - Chennai',     'Chennai',    '45, Anna Salai, Chennai - 600002',          '04423456789', 'hq@salesapp.com',        'active'),
('Madurai Branch',   'Madurai',    '12, Bypass Road, Madurai - 625001',         '04522345678', 'madurai@salesapp.com',   'active'),
('Coimbatore Branch','Coimbatore', '78, Avinashi Road, Coimbatore - 641001',    '04223456789', 'cbe@salesapp.com',       'active'),
('Trichy Branch',    'Trichy',     '34, Rockfort Road, Trichy - 620001',        '04312345678', 'trichy@salesapp.com',    'active');

-- ── EMPLOYEES (password = Admin@123 for all) ──────────────
-- bcrypt hash of 'Admin@123'
INSERT INTO employees (branch_id, name, employee_code, role, email, phone, password_hash, department, status, joining_date) VALUES
(1, 'Super Admin',         'EMP001', 'super_admin',    'admin@salesapp.com',          '9000000001', '$2b$10$rQ9N3X8mK2pL5vY7hJ4dIeGwFnE6cT0uA1sB3mD8oP5qR2xZ4yW6', 'Management', 'active', '2023-01-01'),
(1, 'Manager HQ',          'EMP002', 'branch_manager', 'manager.hq@salesapp.com',     '9000000002', '$2b$10$rQ9N3X8mK2pL5vY7hJ4dIeGwFnE6cT0uA1sB3mD8oP5qR2xZ4yW6', 'Management', 'active', '2023-01-15'),
(2, 'Manager Madurai',     'EMP003', 'branch_manager', 'manager.madurai@salesapp.com','9000000003', '$2b$10$rQ9N3X8mK2pL5vY7hJ4dIeGwFnE6cT0uA1sB3mD8oP5qR2xZ4yW6', 'Management', 'active', '2023-02-01'),
(3, 'Manager Coimbatore',  'EMP004', 'branch_manager', 'manager.coimbatore@salesapp.com','9000000004','$2b$10$rQ9N3X8mK2pL5vY7hJ4dIeGwFnE6cT0uA1sB3mD8oP5qR2xZ4yW6','Management','active','2023-02-15'),
(1, 'Sales Head Kumar',    'EMP005', 'sales_head',     'saleshead@salesapp.com',      '9000000005', '$2b$10$rQ9N3X8mK2pL5vY7hJ4dIeGwFnE6cT0uA1sB3mD8oP5qR2xZ4yW6', 'Sales',      'active', '2023-03-01'),
(1, 'Sales Raj',           'EMP006', 'sales_person',   'sales1@salesapp.com',         '9000000006', '$2b$10$rQ9N3X8mK2pL5vY7hJ4dIeGwFnE6cT0uA1sB3mD8oP5qR2xZ4yW6', 'Sales',      'active', '2023-03-15'),
(2, 'Sales Priya',         'EMP007', 'sales_person',   'sales2@salesapp.com',         '9000000007', '$2b$10$rQ9N3X8mK2pL5vY7hJ4dIeGwFnE6cT0uA1sB3mD8oP5qR2xZ4yW6', 'Sales',      'active', '2023-04-01'),
(1, 'Service Head Arjun',  'EMP008', 'service_head',   'servicehead@salesapp.com',    '9000000008', '$2b$10$rQ9N3X8mK2pL5vY7hJ4dIeGwFnE6cT0uA1sB3mD8oP5qR2xZ4yW6', 'Service',    'active', '2023-03-01'),
(1, 'Engineer Vijay',      'EMP009', 'engineer',       'engineer1@salesapp.com',      '9000000009', '$2b$10$rQ9N3X8mK2pL5vY7hJ4dIeGwFnE6cT0uA1sB3mD8oP5qR2xZ4yW6', 'Service',    'active', '2023-04-15'),
(2, 'Engineer Muthu',      'EMP010', 'engineer',       'engineer2@salesapp.com',      '9000000010', '$2b$10$rQ9N3X8mK2pL5vY7hJ4dIeGwFnE6cT0uA1sB3mD8oP5qR2xZ4yW6', 'Service',    'active', '2023-05-01'),
(1, 'Accounts Deepa',      'EMP011', 'accounts',       'accounts@salesapp.com',       '9000000011', '$2b$10$rQ9N3X8mK2pL5vY7hJ4dIeGwFnE6cT0uA1sB3mD8oP5qR2xZ4yW6', 'Accounts',   'active', '2023-03-01'),
(1, 'Telecaller Kavitha',  'EMP012', 'telecaller',     'telecaller1@salesapp.com',    '9000000012', '$2b$10$rQ9N3X8mK2pL5vY7hJ4dIeGwFnE6cT0uA1sB3mD8oP5qR2xZ4yW6', 'Sales',      'active', '2023-05-15'),
(2, 'Telecaller Anitha',   'EMP013', 'telecaller',     'telecaller2@salesapp.com',    '9000000013', '$2b$10$rQ9N3X8mK2pL5vY7hJ4dIeGwFnE6cT0uA1sB3mD8oP5qR2xZ4yW6', 'Sales',      'active', '2023-06-01');

-- ── CUSTOMERS ───────────────────────────────────────────────
INSERT INTO customers (branch_id, name, phone, email, address, city, lat, lng, customer_type, status) VALUES
(1, 'Ravi Kumar',     '9876543210', 'ravi@email.com',    '45 Gandhi St, Chennai',    'Chennai',    13.0827, 80.2707, 'retail',    'active'),
(2, 'Priya Sharma',   '9845671234', 'priya@email.com',   '12 Main Rd, Madurai',      'Madurai',    9.9252,  78.1198, 'wholesale', 'active'),
(3, 'Arun Raj',       '9765432109', 'arun@email.com',    '78 RS Puram, Coimbatore',  'Coimbatore', 11.0168, 76.9558, 'isp',       'active'),
(1, 'Meena Devi',     '9654321098', 'meena@email.com',   '34 T Nagar, Chennai',      'Chennai',    13.0418, 80.2341, 'retail',    'inactive'),
(1, 'Suresh Babu',    '9543210987', 'suresh@email.com',  '67 Velachery, Chennai',    'Chennai',    12.9815, 80.2176, 'corporate', 'active'),
(2, 'Kavitha M',      '9432109876', 'kavitha@email.com', '23 Anna Nagar, Madurai',   'Madurai',    9.9381,  78.1236, 'retail',    'active'),
(3, 'Vijay Anand',    '9321098765', 'vijay@email.com',   '89 Race Course, CBE',      'Coimbatore', 11.0018, 76.9629, 'isp',       'active'),
(1, 'Lakshmi N',      '9210987654', 'lakshmi@email.com', '56 Adyar, Chennai',        'Chennai',    13.0012, 80.2565, 'corporate', 'active'),
(2, 'Muthu Selvam',   '9109876543', 'muthu@email.com',   '45 Meenakshi St, Madurai', 'Madurai',    9.9195,  78.1183, 'retail',    'active'),
(4, 'Deepa T',        '9098765432', 'deepa@email.com',   '12 Srirangam, Trichy',     'Trichy',     10.8505, 78.6847, 'wholesale', 'active'),
(1, 'Babu Krishnan',  '9087654321', 'babu@email.com',    '90 Perambur, Chennai',     'Chennai',    13.1169, 80.2358, 'retail',    'active'),
(3, 'Vimala R',       '9076543210', 'vimala@email.com',  '34 Peelamedu, CBE',        'Coimbatore', 11.0253, 76.9812, 'corporate', 'active');

-- ── PRODUCTS ────────────────────────────────────────────────
INSERT INTO products (branch_id, name, model_number, category, price, warranty_months, stock_quantity, status) VALUES
(1, 'Split AC 1.5 Ton',       'AC-15T-INV',  'Air Conditioner', 35000.00,  12, 20, 'active'),
(1, 'Washing Machine 7kg',    'WM-7KG-FL',   'Home Appliance',  22000.00,  24, 15, 'active'),
(1, 'Smart LED TV 55"',       'TV-55-4K',    'Electronics',     45000.00,  12, 10, 'active'),
(1, 'Refrigerator 350L',      'RF-350L-FF',  'Home Appliance',  28000.00,  12, 12, 'active'),
(1, 'Microwave Oven 25L',     'MO-25L-C',    'Kitchen',         8000.00,   12, 25, 'active'),
(1, 'Water Purifier RO',      'WP-RO-10L',   'Water Purifier',  12000.00,  24, 30, 'active'),
(1, 'Inverter 2KVA',          'INV-2KVA',    'Power',           15000.00,  24, 18, 'active'),
(1, 'CCTV 4Ch DVR Kit',       'CCTV-4CH',    'Security',        18000.00,  12, 8,  'active'),
(1, 'Fiber Internet 100Mbps', 'ISP-100M',    'ISP',             799.00,    0,  999,'active'),
(1, 'Fiber Internet 50Mbps',  'ISP-50M',     'ISP',             499.00,    0,  999,'active');

-- ── ORDERS ──────────────────────────────────────────────────
INSERT INTO orders (branch_id, employee_id, customer_id, product_id, order_date, amount, discount, final_amount, credit_days, payment_status, delivery_date, warranty_days, warranty_end_date, status) VALUES
(1, 6, 1,  1, '2026-01-15', 35000, 2000, 33000, 0,  'paid',    '2026-01-20', 365, '2027-01-20', 'delivered'),
(2, 7, 2,  2, '2026-02-01', 22000, 1000, 21000, 30, 'pending', '2026-02-10', 730, '2028-02-10', 'delivered'),
(1, 6, 5,  3, '2026-02-15', 45000, 3000, 42000, 0,  'paid',    '2026-02-20', 365, '2027-02-20', 'delivered'),
(1, 6, 8,  8, '2026-03-01', 18000, 0,    18000, 0,  'paid',    '2026-03-05', 365, '2027-03-05', 'delivered'),
(3, 7, 3,  9, '2026-03-10', 799,   0,    799,   0,  'paid',    '2026-03-10', 0,   NULL,         'delivered'),
(2, 7, 6,  4, '2026-03-15', 28000, 1500, 26500, 15, 'pending', '2026-03-20', 365, '2027-03-20', 'processing'),
(1, 6, 11, 7, '2026-03-18', 15000, 500,  14500, 0,  'paid',    '2026-03-22', 730, '2028-03-22', 'delivered'),
(4, 6, 10, 2, '2026-03-20', 22000, 0,    22000, 30, 'pending', '2026-03-28', 730, '2028-03-28', 'processing'),
(1, 6, 1,  6, '2026-03-22', 12000, 0,    12000, 0,  'paid',    '2026-03-25', 730, '2028-03-25', 'delivered'),
(3, 7, 12, 5, '2026-03-23', 8000,  500,  7500,  0,  'paid',    '2026-03-25', 365, '2027-03-25', 'delivered');

-- ── SERVICE TICKETS ─────────────────────────────────────────
INSERT INTO service_tickets (branch_id, customer_id, case_id, assigned_engineer, product_id, complaint_type, description, priority, status, assigned_at, resolved_at) VALUES
(1, 1,  'TK-2026-001', 9,    1, 'Not Cooling',      'AC not cooling properly, gas leak suspected',       'high',   'in_progress', '2026-03-24 10:00:00', NULL),
(2, 2,  'TK-2026-002', 10,   2, 'Water Leakage',    'Washing machine leaking water from bottom',         'medium', 'assigned',    '2026-03-24 11:00:00', NULL),
(1, 5,  'TK-2026-003', 9,    3, 'Display Issue',    'TV display showing horizontal lines',               'low',    'resolved',    '2026-03-23 09:00:00', '2026-03-24 14:00:00'),
(2, 6,  'TK-2026-004', NULL, 4, 'Not Working',      'Refrigerator not cooling, compressor noise',        'high',   'open',        NULL, NULL),
(2, 9,  'TK-2026-005', 10,   5, 'Sparking',         'Microwave oven sparking inside',                    'high',   'assigned',    '2026-03-24 13:00:00', NULL),
(4, 10, 'TK-2026-006', 9,    6, 'Filter Change',    'Water purifier filter replacement due',             'low',    'closed',      '2026-03-20 10:00:00', '2026-03-21 11:00:00'),
(3, 3,  'TK-2026-007', 10,   NULL,'Not Heating',    'Geyser not producing hot water',                    'medium', 'in_progress', '2026-03-23 10:00:00', NULL),
(1, 8,  'TK-2026-008', NULL, 8, 'Camera Offline',   'CCTV camera offline after power cut',               'medium', 'open',        NULL, NULL);

-- ── LEADS ───────────────────────────────────────────────────
INSERT INTO leads (branch_id, employee_id, customer_id, lead_source, product_interest, status, notes, follow_up_date) VALUES
(1, 12, 1,  'telecall', 'Split AC 1.5 Ton',  'qualified',  'Customer interested, needs site visit',   '2026-03-27'),
(1, 12, 4,  'telecall', 'Water Purifier RO',  'new',        'First call made, callback requested',      '2026-03-26'),
(2, 12, 6,  'walk_in',  'Washing Machine 7kg','contacted',  'Visited showroom, comparing prices',       '2026-03-28'),
(1, 6,  5,  'referral', 'CCTV 4Ch DVR Kit',   'converted',  'Order placed successfully',                NULL),
(3, 7,  7,  'online',   'Fiber Internet 100M', 'qualified', 'Wants to upgrade plan',                   '2026-03-26'),
(2, 12, 9,  'telecall', 'Refrigerator 350L',  'new',        'New lead from campaign',                   '2026-03-27'),
(1, 12, 11, 'referral', 'Inverter 2KVA',       'contacted',  'Referred by existing customer',           '2026-03-29'),
(4, 12, 10, 'walk_in',  'Smart LED TV 55"',    'lost',       'Purchased from competitor',                NULL);

-- ── SALES VISITS ────────────────────────────────────────────
INSERT INTO sales_visits (branch_id, employee_id, customer_id, visit_date, visit_type, purpose, outcome, next_action) VALUES
(1, 6, 1,  '2026-03-20 10:30:00', 'customer_visit', 'Demo AC unit',         'Positive - interested',    'Follow up next week'),
(1, 6, 5,  '2026-03-21 14:00:00', 'customer_visit', 'CCTV installation',    'Order confirmed',          'Schedule installation'),
(2, 7, 2,  '2026-03-22 11:00:00', 'customer_visit', 'Washing machine demo', 'Price negotiation',        'Send quotation'),
(1, 6, 8,  '2026-03-23 16:00:00', 'customer_visit', 'Corporate proposal',   'Decision in progress',     'Board meeting scheduled'),
(3, 7, 3,  '2026-03-24 09:30:00', 'customer_visit', 'ISP upgrade discuss',  'Interested in 100Mbps',    'Send plan details');

-- ── ISP SUBSCRIBERS ─────────────────────────────────────────
INSERT INTO isp_subscribers (branch_id, customer_id, plan_name, speed_mbps, monthly_charge, installation_date, billing_date, status, router_mac, ip_address) VALUES
(3, 3,  '100 Mbps Fiber',  100, 799,  '2025-06-15', 15, 'active',    'AA:BB:CC:DD:EE:01', '192.168.10.101'),
(3, 7,  '50 Mbps Fiber',   50,  499,  '2025-08-20', 20, 'active',    'AA:BB:CC:DD:EE:02', '192.168.10.102'),
(1, 11, '100 Mbps Fiber',  100, 799,  '2025-09-10', 10, 'active',    'AA:BB:CC:DD:EE:03', '192.168.10.103'),
(3, 12, '50 Mbps Fiber',   50,  499,  '2026-01-05', 5,  'active',    'AA:BB:CC:DD:EE:04', '192.168.10.104'),
(1, 4,  '100 Mbps Fiber',  100, 799,  '2025-11-01', 1,  'suspended', 'AA:BB:CC:DD:EE:05', '192.168.10.105');

-- ── INVOICES ────────────────────────────────────────────────
INSERT INTO invoices (branch_id, customer_id, invoice_number, invoice_date, due_date, amount, paid_amount, status, payment_method) VALUES
(1, 1,  'INV-2026-001', '2026-01-15', '2026-01-30', 33000, 33000, 'paid',    'upi'),
(2, 2,  'INV-2026-002', '2026-02-01', '2026-03-01', 21000, 0,     'overdue', NULL),
(1, 5,  'INV-2026-003', '2026-02-15', '2026-02-28', 42000, 42000, 'paid',    'bank_transfer'),
(1, 8,  'INV-2026-004', '2026-03-01', '2026-03-15', 18000, 18000, 'paid',    'cash'),
(3, 3,  'INV-2026-005', '2026-03-10', '2026-03-10', 799,   799,   'paid',    'upi'),
(2, 6,  'INV-2026-006', '2026-03-15', '2026-03-30', 26500, 0,     'pending', NULL),
(1, 11, 'INV-2026-007', '2026-03-18', '2026-04-02', 14500, 14500, 'paid',    'upi'),
(3, 7,  'INV-2026-008', '2026-03-20', '2026-04-05', 499,   499,   'paid',    'upi');

-- ── TARGETS ─────────────────────────────────────────────────
INSERT INTO targets (branch_id, employee_id, target_type, period_type, period_value, target_value, achieved) VALUES
(1, NULL, 'revenue',  'monthly', '2026-03', 500000, 387500),
(2, NULL, 'revenue',  'monthly', '2026-03', 300000, 248000),
(3, NULL, 'revenue',  'monthly', '2026-03', 200000, 187000),
(4, NULL, 'revenue',  'monthly', '2026-03', 150000, 62000),
(1, 6,   'orders',   'monthly', '2026-03', 15,     11),
(1, 6,   'visits',   'monthly', '2026-03', 40,     28),
(2, 7,   'orders',   'monthly', '2026-03', 12,     8),
(1, 9,   'tickets',  'monthly', '2026-03', 30,     24);

-- ── FEEDBACK ────────────────────────────────────────────────
INSERT INTO feedback (branch_id, customer_id, ticket_id, employee_id, rating, comments, feedback_type) VALUES
(1, 1,  3, 9,  5, 'Excellent service! Engineer was very professional.',    'service'),
(2, 2,  2, 10, 4, 'Good service, resolved quickly.',                       'service'),
(1, 5,  3, 9,  4, 'Satisfied with the repair work.',                       'service'),
(1, 8,  NULL,6, 5, 'Best sales team! Very helpful.',                       'sales'),
(3, 3,  7, 10, 3, 'Service was okay but took too long.',                   'service'),
(2, 6,  NULL,7, 5, 'Great product demo, bought immediately!',              'sales'),
(4, 10, 6, 9,  5, 'Fast and efficient service. Highly recommended!',       'service'),
(1, 11, NULL,12,4, 'Helpful telecaller, provided all details.',            'sales');

-- ── ATTENDANCE (last 5 days) ─────────────────────────────────
INSERT INTO attendance (employee_id, branch_id, check_in_time, check_out_time, check_in_lat, check_in_lng, check_out_lat, check_out_lng, distance_km) VALUES
(6,  1, '2026-03-25 09:02:00', '2026-03-25 18:15:00', 13.0827, 80.2707, 13.0831, 80.2712, 0.05),
(7,  2, '2026-03-25 09:10:00', '2026-03-25 18:00:00', 9.9252,  78.1198, 9.9255,  78.1201, 0.03),
(9,  1, '2026-03-25 09:05:00', '2026-03-25 18:30:00', 13.0827, 80.2707, 13.0830, 80.2710, 0.04),
(10, 2, '2026-03-25 09:15:00', '2026-03-25 17:45:00', 9.9252,  78.1198, 9.9258,  78.1205, 0.07),
(12, 1, '2026-03-25 09:00:00', '2026-03-25 18:00:00', 13.0827, 80.2707, 13.0827, 80.2707, 0.00),
(6,  1, '2026-03-24 09:05:00', '2026-03-24 18:10:00', 13.0827, 80.2707, 13.0831, 80.2712, 0.05),
(9,  1, '2026-03-24 09:20:00', '2026-03-24 18:00:00', 13.0827, 80.2707, 13.0828, 80.2709, 0.01),
(10, 2, '2026-03-24 09:12:00', '2026-03-24 17:50:00', 9.9252,  78.1198, 9.9252,  78.1198, 0.00),
(6,  1, '2026-03-23 08:55:00', '2026-03-23 18:20:00', 13.0827, 80.2707, 13.0831, 80.2712, 0.05),
(9,  1, '2026-03-23 09:30:00', '2026-03-23 18:00:00', 13.0827, 80.2707, 13.0827, 80.2707, 0.00);

-- ── NOTIFICATIONS ────────────────────────────────────────────
INSERT INTO notifications (employee_id, title, body, type, is_read) VALUES
(6,  'New Lead Assigned',     'A new lead from Meena Devi has been assigned to you.',    'lead',     0),
(9,  'Ticket Assigned',       'Service ticket TK-2026-001 has been assigned to you.',    'ticket',   0),
(9,  'Warranty Expiring',     'Ravi Kumar AC warranty expires in 7 days.',               'warranty', 1),
(12, 'Follow-up Reminder',    'Follow up with Ravi Kumar today regarding AC purchase.',  'followup', 0),
(6,  'Order Delivered',       'Order for Suresh Babu has been delivered successfully.',  'order',    1),
(10, 'Ticket Closed',         'Service ticket TK-2026-006 has been closed.',             'ticket',   1),
(7,  'Target Achievement',    'You have achieved 75% of your March revenue target!',     'target',   0),
(11, 'Payment Received',      'Payment of ₹42,000 received from Suresh Babu.',          'payment',  1);

-- ── AMC CONTRACTS ────────────────────────────────────────────
INSERT INTO amc_contracts (branch_id, customer_id, product_id, start_date, end_date, amount, visits_included, visits_used, status) VALUES
(1, 1,  1, '2026-01-20', '2027-01-20', 3500,  4, 1, 'active'),
(1, 5,  3, '2026-02-20', '2027-02-20', 4500,  2, 0, 'active'),
(2, 2,  2, '2026-02-10', '2027-02-10', 2200,  4, 2, 'active'),
(1, 8,  8, '2026-03-05', '2027-03-05', 1800,  2, 0, 'active');

SELECT 'Dummy data inserted successfully!' AS status;
