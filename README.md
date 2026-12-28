# Agent Banking — Multi-app starter

A shared React + Vite codebase that builds three separate Android apps and one User web app. All clients use the same Supabase Auth and database.

## App targets
- `VITE_APP_TARGET=user`: User Android app and public User web app.
- `VITE_APP_TARGET=agent`: Agent-only Android app.
- `VITE_APP_TARGET=admin`: Admin-only Android app.
- Each Android build has its own Capacitor application ID and app name.

## Setup
1. Install Node.js 20+.
2. Copy `.env.example` to `.env`.
3. Set `VITE_SUPABASE_URL` and `VITE_SUPABASE_PUBLISHABLE_KEY`.
4. Run `npm install`, then `npm run dev`.

## Identity and access
- All public signups create only the `user` role.
- Agent role is granted only after an active Admin approves an Agent application.
- No public Admin registration or Admin application exists. The project owner provisions Admin access through a trusted, audited process.
- The Admin Android app can review Agent applications and suspend/reactivate User or Agent accounts with a required reason.
- Account status changes are written to `admin_logs`; the Admin UI shows recent audit entries.
- Suspended accounts are denied access by database RLS policies for onboarding, KYC and transaction data. Profile status remains readable so the account can display its state.
- Client code never receives the Supabase service-role or secret key. Only the publishable key is embedded in public clients.

## Shared backend
- All three Android apps and the web app use the same Supabase project and Auth user identities.
- Role and account status are verified against `public.profiles`; client-editable metadata is never used for authorization.
- Admin account suspension grants only the required profile columns to authenticated users and relies on the existing active-admin RLS update policy.
- Migration: `supabase/migrations/20261228210000_admin_account_controls.sql`.

## Safety status
This remains a development/demo prototype. Dashboard balances and transaction counts are placeholders. No deposits, withdrawals, transfers, balance mutations, or live money movement are implemented. Do not process real funds without applicable Bangladesh authorization, a licensed partner, KYC/AML controls, independent security review and audit.
