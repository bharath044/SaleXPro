# 📱 Sales, Service & ISP Management App

**Tech Stack:** Flutter (Android/iOS/Web) · Node.js (Express) · MySQL

---

## Project Structure

```
SalesServiceApp/
├── flutter_app/          ← Flutter frontend
│   ├── lib/
│   │   ├── core/         ← Theme, Router, Constants, API Service
│   │   ├── data/         ← Models, Datasources, Repositories
│   │   ├── domain/       ← Entities, Use Cases, Interfaces
│   │   └── presentation/ ← Screens (10+ screens), Providers, Widgets
│   └── pubspec.yaml
│
├── backend/              ← Node.js Express API
│   ├── src/
│   │   ├── modules/      ← auth, branch, employees, attendance,
│   │   │                    customers, sales, service, isp,
│   │   │                    billing, targets, feedback, dashboard
│   │   ├── middlewares/  ← JWT auth, role-based access, branch filter
│   │   ├── jobs/         ← Cron: warranty alerts, follow-up reminders
│   │   └── utils/        ← Email (SMTP), Push Notifications (Firebase)
│   ├── .env.example
│   └── package.json
│
└── database/
    └── schema.sql        ← Full MySQL schema (15 tables)
```

---

## Quick Start

### 1. Database Setup
```sql
mysql -u root -p < database/schema.sql
```

### 2. Backend
```bash
cd backend
cp .env.example .env        # Fill in your credentials
npm install
npm run dev                 # Starts on port 3000
```

### 3. Flutter App
```bash
cd flutter_app
flutter pub get
# Update lib/core/constants/app_constants.dart → set your server IP
flutter run
```

---

## Key Modules

| Module | Status |
|---|---|
| Auth (JWT + Roles) | ✅ Ready |
| Attendance (Selfie + GPS) | ✅ Ready |
| Multi-Branch Support | ✅ Ready |
| Sales (Leads, Visits, Orders) | 🔧 Stub ready |
| Service Tickets | 🔧 Stub ready |
| ISP Subscribers | 🔧 Stub ready |
| Billing & Invoices | 🔧 Stub ready |
| Targets & Performance | 🔧 Stub ready |
| Customer Feedback | 🔧 Stub ready |
| Dashboards (Admin/Branch/Sales/Service) | 🔧 Stub ready |
| Cron Jobs (Warranty / Follow-up) | ✅ Ready |
| Push Notifications (Firebase) | ✅ Ready |
| Email Alerts (SMTP) | ✅ Ready |

---

## Roles & Access

| Role | Access |
|---|---|
| super_admin | All branches, full control |
| branch_manager | Only their branch |
| sales_head | Branch sales team |
| sales_person | Own leads & orders |
| service_head | Branch tickets |
| engineer | Assigned jobs only |
| accounts | Branch billing |
| telecaller | Lead entry |

---

## Default Login
- Email: `admin@company.com`
- Password: `Admin@123`
