-- Smt. Kamalabai Patil College of Pharmacy — Supabase backend setup
-- Run this once in Supabase Dashboard > SQL Editor.
-- Admin (only this email can read enquiries / edit the site):
--   pravinbageli2007@gmail.com

create extension if not exists pgcrypto;

-- ---------------------------------------------------------------- enquiries
create table if not exists public.enquiries (
  id uuid primary key default gen_random_uuid(),
  name text not null check (char_length(name) between 1 and 200),
  phone text not null check (char_length(phone) between 1 and 30),
  email text not null default '' check (char_length(email) <= 200),
  subject text not null default '' check (char_length(subject) <= 200),
  message text not null check (char_length(message) between 1 and 5000),
  status text not null default 'new' check (status in ('new', 'contacted')),
  created_at timestamptz not null default now()
);

-- ------------------------------------------------------------- site content
-- Single row (id = 1); data holds:
-- { announcement, phone, email, admissionNote,
--   notices: [{ title, category, body }] }
create table if not exists public.site_content (
  id int primary key check (id = 1),
  data jsonb not null default '{}'::jsonb,
  updated_at timestamptz not null default now()
);

insert into public.site_content (id, data)
values (1, '{}'::jsonb)
on conflict (id) do nothing;

-- ---------------------------------------------------------------------- RLS
alter table public.enquiries enable row level security;
alter table public.site_content enable row level security;

grant select, insert, update, delete on public.enquiries to anon, authenticated;
grant select, insert, update on public.site_content to anon, authenticated;

-- Anyone may submit an enquiry, but only as a fresh 'new' enquiry.
drop policy if exists "anon can insert enquiries" on public.enquiries;
create policy "anon can insert enquiries"
  on public.enquiries
  for insert
  to anon, authenticated
  with check (status = 'new');

-- Only the admin may read enquiries.
drop policy if exists "admin can read enquiries" on public.enquiries;
create policy "admin can read enquiries"
  on public.enquiries
  for select
  to authenticated
  using (lower(auth.jwt() ->> 'email') = 'pravinbageli2007@gmail.com');

-- Only the admin may update enquiries (mark contacted / new).
drop policy if exists "admin can update enquiries" on public.enquiries;
create policy "admin can update enquiries"
  on public.enquiries
  for update
  to authenticated
  using (lower(auth.jwt() ->> 'email') = 'pravinbageli2007@gmail.com')
  with check (lower(auth.jwt() ->> 'email') = 'pravinbageli2007@gmail.com');

-- Only the admin may delete enquiries.
drop policy if exists "admin can delete enquiries" on public.enquiries;
create policy "admin can delete enquiries"
  on public.enquiries
  for delete
  to authenticated
  using (lower(auth.jwt() ->> 'email') = 'pravinbageli2007@gmail.com');

-- Anyone may read the published site content.
drop policy if exists "anyone can read site content" on public.site_content;
create policy "anyone can read site content"
  on public.site_content
  for select
  to anon, authenticated
  using (true);

-- Only the admin may create/update the site content row.
drop policy if exists "admin can insert site content" on public.site_content;
create policy "admin can insert site content"
  on public.site_content
  for insert
  to authenticated
  with check (lower(auth.jwt() ->> 'email') = 'pravinbageli2007@gmail.com');

drop policy if exists "admin can update site content" on public.site_content;
create policy "admin can update site content"
  on public.site_content
  for update
  to authenticated
  using (lower(auth.jwt() ->> 'email') = 'pravinbageli2007@gmail.com')
  with check (lower(auth.jwt() ->> 'email') = 'pravinbageli2007@gmail.com');
