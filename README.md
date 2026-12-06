# Shop Ledger — Digital Khata

A responsive single-shop customer ledger built with JavaScript, Vite and Supabase (PostgreSQL + Auth). Amounts are in INR. Debit means goods sold / money owed to the shop; credit means money received. Positive balance is due, negative balance is an advance. Balances are calculated, not manually stored.

## Setup
1. Install Node.js 20+ and open this folder in VS Code.
2. Create a project at https://supabase.com/dashboard.
3. Open SQL Editor → New query, paste the entire `schema.sql`, and run once on a fresh project.
4. In the Supabase project settings/API Keys (or Connect dialog), copy the project URL and publishable key (legacy anon key also works). Never use the service-role or secret key in this application.
5. Copy `.env.example` to `.env` and fill in the two values. On Windows PowerShell: `Copy-Item .env.example .env`.
6. Run `npm install` then `npm run dev`. Open the URL printed in the terminal (normally http://localhost:5173).
7. Create your shop account using an email and password. If email confirmation is enabled, confirm the email then sign in. Configure Supabase Auth URL settings for localhost and your eventual production URL. After creating your shop account you may disable new sign-ups in Supabase Auth settings if desired.

## Features
- Secure email/password sign-in; each account's rows are protected by RLS.
- Add/search/edit customers with phone and address.
- Separate ledger for every customer; add dated debit and credit entries with particulars.
- Running balance, total debit/credit and shop-wide receivables/advances.
- Edit/delete transactions with confirmation; customer deletion is restricted while transactions exist.
- Filter entries by type, export full customer ledger to CSV, print the displayed ledger (use browser Save as PDF if desired).
- Responsive layout; desktop and mobile browsers.

## Example / verification checklist
Create a customer, add a debit of ₹5,000, then a credit of ₹2,000. Outstanding should be ₹3,000. Add a credit of ₹4,000: customer advance should be ₹1,000. Reload and check persistence. Edit or remove an entry and verify the balance changes. Export CSV and compare its final balance. Create a second account and verify it cannot see the first account's customers. Never use real customer data until these checks pass.

## Deployment
Run `npm run build`; deploy the `dist` output to a static hosting provider. For Vercel/Netlify use Vite preset, build command `npm run build`, output directory `dist`, and set both VITE environment variables before building. Configure Supabase Auth redirect/site URLs for the deployed app.

## Scope and limitations
One login owns one independent ledger; shared staff roles, password-reset UI, immutable audit history, invoices/GST and offline sync are not included. Entries can be edited/deleted; maintain regular database backups or export your ledgers. Do not use this as a statutory accounting system without review. No live Supabase credentials are bundled. The SQL must be installed and end-to-end persistence verified in your own project.
