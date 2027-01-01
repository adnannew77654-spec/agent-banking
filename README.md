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
- Public signup creates User accounts only. A person can explicitly create an Agent account through the Agent registration flow or promote their own active User account by signing in through the Agent portal; public Admin registration remains unavailable.
- No public Admin registration or Admin application exists. The project owner provisions Admin access through a trusted, audited process.
- The Admin Android app can suspend/reactivate User or Agent accounts with a required reason, configure a custom Help & Support title/description/button label/destination URL, and manage Premium requests.
- Account status changes are written to `admin_logs`; the Admin UI shows recent audit entries.
- Suspended accounts are denied access by database RLS policies for onboarding, KYC and transaction data. Profile status remains readable so the account can display its state.
- Client code never receives the Supabase service-role or secret key. Only the publishable key is embedded in public clients.

## Shared backend
- All three Android apps and the web app use the same Supabase project and Auth user identities.
- Role and account status are verified against `public.profiles`; client-editable metadata is never used for authorization.
- Admin account suspension grants only the required profile columns to authenticated users and relies on the existing active-admin RLS update policy.
- Migrations are tracked under `supabase/migrations/`, including the custom Help & Support link-button setting.

## Safety status
The app currently supports an internal wallet ledger, Admin-reviewed Add Money/Cash Out requests, and manual payment-proof review. It does not connect to licensed bKash/Nagad/Rocket payment APIs, and must not be represented as a live regulated banking/payment service. Do not process real funds without applicable Bangladesh authorization, a licensed partner, KYC/AML controls, independent security review and audit.
