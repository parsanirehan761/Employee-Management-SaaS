# PeopleFlow HRMS

PeopleFlow is a multi-tenant employee management SaaS built with React, TypeScript, Vite, Supabase, PostgreSQL, and TanStack Query.

## Setup

1. Create a Supabase project.
2. Copy `.env.example` to `.env.local`.
3. Set `VITE_SUPABASE_URL` and `VITE_SUPABASE_ANON_KEY` (never use the service-role key in the frontend).
4. Apply `supabase/migrations/20261230000000_initial_peopleflow.sql` through the Supabase SQL editor or CLI.
5. Install and run:

```powershell
npm install
npm run dev
```

## Database migration

```powershell
npx supabase login
npx supabase link --project-ref <project-ref>
npx supabase db push
```

The migration creates tenant tables, membership roles, Row Level Security policies, company onboarding, audit logging, subscriptions, and private document storage.

## Security model

- Every company-owned record contains `company_id`.
- Frontend filtering is not authorization.
- RLS uses authenticated membership and server-side role checks.
- Never expose a Supabase service-role key or Razorpay secret in React or `VITE_*` variables.
- Private documents use a private Storage bucket and object policies.

## Validation

```powershell
npm run build
npm run lint
```
