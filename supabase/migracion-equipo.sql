-- Novus · Migración para usuarios, PIN y roles (modo equipo)
-- Ejecutar una sola vez en Supabase → SQL Editor, antes de usar el APK nuevo.

create table if not exists public.users (
  business_id uuid not null references public.businesses (id) on delete cascade,
  id text not null,
  name text not null default '',
  role text not null default 'cajero',
  permissions text not null default '{}',
  active integer not null default 1,
  created_at text not null default '',
  primary key (business_id, id)
);

alter table public.users
  add column if not exists permissions text not null default '{}';

alter table public.sales
  add column if not exists user_id text;
alter table public.cash_sessions
  add column if not exists user_id text;
alter table public.account_payments
  add column if not exists user_id text;

alter table public.users enable row level security;

drop policy if exists users_read on public.users;
drop policy if exists users_insert on public.users;
drop policy if exists users_update on public.users;
drop policy if exists users_delete on public.users;

create policy users_read on public.users
  for select to authenticated
  using (public.is_member(business_id));

create policy users_insert on public.users
  for insert to authenticated
  with check (public.is_member(business_id));

create policy users_update on public.users
  for update to authenticated
  using (public.is_member(business_id))
  with check (public.is_member(business_id));

create policy users_delete on public.users
  for delete to authenticated
  using (public.is_member(business_id));

revoke all on public.users from anon;
grant select, insert, update, delete on public.users to authenticated;

notify pgrst, 'reload schema';
