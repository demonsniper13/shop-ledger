-- Run once in the Supabase SQL editor.
create table public.customers (
 id uuid primary key default gen_random_uuid(),
 owner_id uuid not null default auth.uid() references auth.users(id) on delete cascade,
 name text not null check (length(trim(name)) > 0),
 phone text not null default '', address text not null default '',
 created_at timestamptz not null default now(),
 unique (id, owner_id)
);
create table public.entries (
 id uuid primary key default gen_random_uuid(),
 owner_id uuid not null default auth.uid() references auth.users(id) on delete cascade,
 customer_id uuid not null,
 entry_date date not null default current_date,
 kind text not null check (kind in ('debit','credit')),
 amount numeric(14,2) not null check (amount > 0 and amount <> 'NaN'::numeric),
 note text not null default '', created_at timestamptz not null default now(),
 foreign key (customer_id, owner_id) references public.customers(id, owner_id) on delete restrict
);
create index customers_owner_idx on public.customers(owner_id);
create index entries_customer_idx on public.entries(owner_id, customer_id, entry_date, created_at);
alter table public.customers enable row level security;
alter table public.entries enable row level security;
create policy customers_own on public.customers for all to authenticated using (owner_id = (select auth.uid())) with check (owner_id = (select auth.uid()));
create policy entries_own on public.entries for all to authenticated using (owner_id = (select auth.uid())) with check (owner_id = (select auth.uid()));
revoke all on public.customers, public.entries from anon;
grant select, insert, update, delete on public.customers, public.entries to authenticated;
-- Server-side aggregation avoids the default API row limit for dashboard totals.
create view public.customer_balances with (security_invoker=true) as
select c.*, coalesce(sum(e.amount) filter (where e.kind='debit'),0) as debit,
coalesce(sum(e.amount) filter (where e.kind='credit'),0) as credit,
coalesce(sum(case when e.kind='debit' then e.amount else -e.amount end),0) as balance
from public.customers c left join public.entries e on e.customer_id=c.id and e.owner_id=c.owner_id group by c.id;
revoke all on public.customer_balances from anon;
grant select on public.customer_balances to authenticated;
