# 👥 PeopleFlow HRMS – Employee Management SaaS

<p align="center">
  <img src="https://img.shields.io/badge/React-2026-blue?logo=react" />
  <img src="https://img.shields.io/badge/TypeScript-Strict-blue?logo=typescript" />
  <img src="https://img.shields.io/badge/Vite-Fast-purple?logo=vite" />
  <img src="https://img.shields.io/badge/Supabase-Backend-3FCF8E?logo=supabase" />
  <img src="https://img.shields.io/badge/PostgreSQL-Database-4169E1?logo=postgresql" />
  <img src="https://img.shields.io/badge/SaaS-Multi--Tenant-success" />
</p>

<p align="center">
  <b>Empowering Businesses. Simplifying Human Resource Management.</b>
</p>

<p align="center">
  A modern, secure, multi-tenant Human Resource Management System designed to simplify employee management, attendance tracking, leave management, and business operations.
</p>

---

## 🚀 Overview

**PeopleFlow HRMS** is a modern Employee Management SaaS platform designed for startups, small businesses, IT companies, agencies, and growing organizations.

The platform allows multiple independent companies to register and manage their employees through a centralized HR management workspace.

Built using React, TypeScript, Supabase, and PostgreSQL, PeopleFlow follows a multi-tenant architecture with database-level Row Level Security (RLS) to protect company-specific information.

Each organization gets its own secure workspace with role-based access for owners, HR administrators, managers, and employees.

## ✨ Key Features

### 🏢 Multi-Tenant Company Management
- Independent company registration.
- Company onboarding.
- Dedicated company workspaces.
- Company profile management.
- Company-level data isolation.
- Organization settings.

### 🔐 Authentication & Authorization
- User registration and login.
- Secure authentication using Supabase Auth.
- Password recovery.
- Email verification.
- Role-based access control.
- Protected application routes.

### 👥 Employee Management
- Add and manage employees.
- Employee profiles.
- Employee ID management.
- Department and designation assignment.
- Employment status tracking.
- Employee invitations.
- Employee profile updates.
- Employee activity history.

### 🏬 Department Management
- Create and manage departments.
- Assign department heads.
- Department-wise employee management.
- Department information and reporting.

### 💼 Designation Management
- Manage employee designations.
- Assign job positions.
- Organize company hierarchy.

### 📅 Attendance Management
- Employee check-in and check-out.
- Daily attendance tracking.
- Attendance history.
- Monthly attendance overview.
- Working hours calculation.
- Attendance status monitoring.

### 📝 Leave Management
- Employee leave applications.
- Leave type management.
- Leave approval and rejection.
- Leave balance tracking.
- Leave request history.
- Manager approval workflow.

### 📆 Holiday Calendar
- Company holiday management.
- Holiday scheduling.
- Holiday calendar view.
- Company-wide holiday information.

### 📄 Employee Document Management
- Employee document uploads.
- Document organization.
- Secure file storage.
- Employee document access.

### 🔔 Notification System
- Leave request notifications.
- Approval notifications.
- Employee invitation notifications.
- In-app notification management.

### 📊 Reports & Analytics
- Employee statistics.
- Department-wise employee reports.
- Attendance reports.
- Leave utilization reports.
- Workforce analytics.

### 💳 Subscription & Billing
- SaaS subscription management.
- Pricing plans.
- Subscription upgrades.
- Billing history.
- Razorpay payment integration.

### 🛡️ Security & Audit
- PostgreSQL Row Level Security.
- Company-level access control.
- Role-based permissions.
- Activity audit logs.
- Protected employee information.

---

## 🛠️ Tech Stack

| Technology | Purpose |
|---|---|
| React | Frontend development |
| TypeScript | Type safety |
| Vite | Development and build tooling |
| Tailwind CSS | Styling |
| shadcn/ui | UI components |
| Lucide React | Icons |
| Supabase | Backend platform |
| PostgreSQL | Relational database |
| Supabase Auth | Authentication |
| Supabase Storage | Document storage |
| Supabase Edge Functions | Secure backend operations |
| TanStack Query | Server-state management |
| Zustand | Client-state management |
| React Hook Form | Form management |
| Zod | Validation |
| TanStack Table | Data tables |
| Recharts | Analytics |
| Razorpay | Subscription payments |
| Vitest | Unit testing |
| Playwright | End-to-end testing |

---

## 🏗️ Project Architecture

```text
PeopleFlow-HRMS/
│
├── public/
│
├── src/
│   ├── app/
│   │   ├── App.tsx
│   │   ├── router.tsx
│   │   └── providers.tsx
│   │
│   ├── components/
│   │   ├── ui/
│   │   ├── layout/
│   │   ├── shared/
│   │   └── feedback/
│   │
│   ├── features/
│   │   ├── auth/
│   │   ├── onboarding/
│   │   ├── dashboard/
│   │   ├── employees/
│   │   ├── departments/
│   │   ├── designations/
│   │   ├── invitations/
│   │   ├── attendance/
│   │   ├── leaves/
│   │   ├── holidays/
│   │   ├── documents/
│   │   ├── notifications/
│   │   ├── reports/
│   │   ├── billing/
│   │   └── settings/
│   │
│   ├── services/
│   ├── hooks/
│   ├── stores/
│   ├── schemas/
│   ├── types/
│   ├── utils/
│   └── main.tsx
│
├── supabase/
│   ├── migrations/
│   └── functions/
│
├── .env.example
├── package.json
├── tsconfig.json
└── vite.config.ts
```

---

## ⚙️ Installation & Setup

### 1. Clone the repository

```bash
git clone https://github.com/parsanirehan761/PeopleFlow-HRMS.git
```

### 2. Navigate to the project

```bash
cd PeopleFlow-HRMS
```

### 3. Install dependencies

```bash
npm install
```

### 4. Configure environment variables

Create a `.env` file in the project root.

```env
VITE_SUPABASE_URL=your_supabase_project_url
VITE_SUPABASE_ANON_KEY=your_supabase_publishable_key
```

Use the publishable/anon key intended for frontend applications. Never put the Supabase service role key or Razorpay secret key in frontend environment variables.

### 5. Configure Supabase

1. Create a Supabase project.
2. Configure authentication.
3. Apply database migrations.
4. Enable Row Level Security.
5. Configure private storage buckets.
6. Deploy required Edge Functions.
7. Configure email delivery.

### 6. Start the development server

```bash
npm run dev
```

### 7. Build for production

```bash
npm run build
```

### 8. Preview production build

```bash
npm run preview
```

---

## 🔒 Multi-Tenant Security Architecture

PeopleFlow HRMS uses a multi-tenant database architecture.

Each organization has its own company ID, and company-owned records are protected using PostgreSQL Row Level Security.

**Example:**

- Company A can access its own employee records.
- Company B can access its own employee records.
- Company A cannot access Company B's information.
- Employee permissions are restricted according to assigned roles.

Security is enforced at the database level rather than relying only on frontend filtering.

---

## 👤 User Roles

| Role | Permissions |
|---|---|
| Owner | Full company administration |
| HR Admin | Employee and HR management |
| Manager | Assigned team management |
| Employee | Personal profile, attendance and leave |

---

## 🎯 Project Objectives

- Simplify employee management.
- Automate HR operations.
- Improve attendance tracking.
- Streamline leave approval workflows.
- Provide secure multi-company management.
- Maintain employee records centrally.
- Build a scalable SaaS architecture.

---

## 🔮 Future Enhancements

- Advanced payroll management.
- Employee performance management.
- Employee onboarding automation.
- Organization hierarchy charts.
- Shift scheduling.
- Expense management.
- Asset management.
- Advanced HR analytics.
- Mobile application.
- AI-powered HR insights.
- Advanced workforce planning.

---

## 🧪 Testing

The project uses:

- Vitest for unit testing.
- React Testing Library for component testing.
- Playwright for end-to-end testing.

Critical testing areas include authentication, role permissions, attendance calculations, leave approvals, and cross-company data isolation.

---

## 🤝 Contributing

Contributions and suggestions are welcome.

1. Fork the repository.
2. Create a feature branch.
3. Make your changes.
4. Commit your changes.
5. Push your branch.
6. Open a Pull Request.

---

## 👨‍💻 Developer

**Rehan Parsani**

Software Developer | Frontend & Full-Stack Engineer

- GitHub: [@parsanirehan761](https://github.com/parsanirehan761)
- LinkedIn: [Rehan Parsani](https://www.linkedin.com/in/rehan-parsani-206166453/)

---

## 📄 License

This project is licensed under the MIT License. See the LICENSE file for details.

---

<p align="center">
  <b>PeopleFlow HRMS — People First. Business Forward.</b>
</p>

<p align="center">
  Built with ❤️ using React, TypeScript, Supabase and PostgreSQL.
</p>
