# Agent Banking — Starter v0.1

Bilingual Bangla/English dark UI prototype built with React + Vite. Includes separate User, Agent and Admin entry routes.

## Run
1. Install Node.js 20+.
2. Copy `.env.example` to `.env` and set the Supabase project URL and publishable key.
3. Run `npm install` then `npm run dev`.

## Routes
- `/` portal selector
- `/user`, `/agent`, `/admin` separate sign-in screens
- `/user/dashboard`, `/agent/dashboard`, `/admin/dashboard` UI previews

## Safety
This is a prototype only. Dashboard values are fictional. No money movement, balance changes, deposits, withdrawals or transfers are implemented. Role authorization, registration, password recovery, tests and production security remain to be built. Never expose Supabase service-role or secret keys in frontend code. Do not process real funds without applicable Bangladesh authorization, licensed partner, KYC/AML controls, security review and audit.
