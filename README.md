# Agent Banking — Starter v0.1

Bilingual Bangla/English React + Vite prototype with separate User, Agent and Admin entry points.

## Setup
1. Install Node.js 20+.
2. Copy `.env.example` to `.env`.
3. Set `VITE_SUPABASE_URL` and `VITE_SUPABASE_PUBLISHABLE_KEY`.
4. Run `npm install`, then `npm run dev`.

## Routes
- `/` portal selector
- `/user`, `/agent`, `/admin` separate sign-in pages
- `/user/dashboard`, `/agent/dashboard`, `/admin/dashboard` dashboard previews

## Current authentication behavior
- Supabase email/password sign-in uses `signInWithPassword`.
- After sign-in, the app reads the signed-in user's own `profiles.role` and `account_status` row; the requested portal is allowed only when role matches and status is active.
- Dashboard routes re-check the current user and profile.
- Agent/Admin role assignment must be performed only by a trusted operator; never trust user-editable metadata for authorization.
- The current sign-in form requires Supabase environment variables. No account creation or password reset flow is exposed yet.

## Safety
This is a development prototype only. Dashboard values are demo placeholders. No deposits, withdrawals, transfers, balance mutations, or live money movement are implemented. The current starter schema is not a complete financial ledger or production authorization system. Never expose Supabase service-role or secret keys in frontend code. Do not process real funds without applicable Bangladesh authorization, licensed partner, KYC/AML controls, security review and audit.
