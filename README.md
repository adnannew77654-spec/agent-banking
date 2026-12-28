# Agent Banking — Starter v0.2

Bilingual Bangla/English React + Vite prototype with separate User, Agent and Admin entry points.

## Setup
1. Install Node.js 20+.
2. Copy `.env.example` to `.env`.
3. Set `VITE_SUPABASE_URL` and `VITE_SUPABASE_PUBLISHABLE_KEY`.
4. Run `npm install`, then `npm run dev`.

## Routes
- `/` portal selector
- `/register` user registration (new accounts are always role=user)
- `/user`, `/agent`, `/admin` separate sign-in pages
- `/user/dashboard`, `/agent/dashboard`, `/admin/dashboard` protected dashboard views

## Admin access policy
- There is no public Admin registration, Admin application, or self-service Admin role request.
- Every new Auth signup receives only the `user` role from the trusted database trigger.
- Client roles can read their own profile and edit only `full_name`; clients cannot insert profiles or change `role` or `account_status`.
- Admin provisioning is restricted to the project owner through a trusted, audited database operation; never expose a service-role key in the browser.

## Agent onboarding
- Signed-in users can submit a business application from the User dashboard.
- Users can read only their own application records.
- Only an active Admin can review pending applications.
- Approving an application promotes a profile from user to agent using a database trigger; rejecting it leaves the applicant as a user.
- Only one pending application per user is allowed. Rejected applicants may submit a new one.
- No document uploads or sensitive identity numbers are collected in this starter.

## Authentication and security
- Supabase email/password sign-up and sign-in are used.
- The database trigger creates each new profile with role=user; the public registration form cannot choose Agent or Admin.
- Sign-in and dashboard routes check the database profile role and active account status.
- Agent/Admin role assignment must be performed only by a trusted operator; never trust user-editable metadata for authorization.
- Frontend uses only the Supabase publishable key. Never expose service_role or secret keys in browser code.
- RLS is enabled on the onboarding table: applicants can insert/read only their own requests; active admins can read and review applications.

## Safety status
This is a development prototype only. Dashboard values are demo placeholders. No deposits, withdrawals, transfers, balance mutations, or live money movement are implemented. The current starter schema is not a complete financial ledger or production authorization system. Do not process real funds without applicable Bangladesh authorization, licensed partner, KYC/AML controls, security review and audit.
