-- Sir Apollo Kaggwa Vocational Secondary School
-- Initial Supabase schema. Review before running in the project's SQL Editor.
-- This migration intentionally does NOT create public self-registration or expose private applicant records.

create extension if not exists pgcrypto;

do $$ begin
  create type public.admin_role as enum (
    'super_admin', 'website_editor', 'media_manager', 'admissions_officer'
  );
exception when duplicate_object then null; end $$;

do $$ begin
  create type public.content_status as enum ('draft', 'published', 'archived');
exception when duplicate_object then null; end $$;

create table if not exists public.profiles (
  id uuid primary key references auth.users(id) on delete cascade,
  display_name text not null default '',
  role public.admin_role not null default 'website_editor',
  active boolean not null default true,
  created_at timestamptz not null default now(),
  updated_at timestamptz not null default now()
);

create table if not exists public.pages (
  id uuid primary key default gen_random_uuid(),
  slug text not null unique,
  title text not null,
  content jsonb not null default '{}'::jsonb,
  status public.content_status not null default 'draft',
  updated_by uuid references public.profiles(id) on delete set null,
  updated_at timestamptz not null default now(),
  published_at timestamptz
);

create table if not exists public.media (
  id uuid primary key default gen_random_uuid(),
  bucket text not null,
  object_path text not null,
  alt_text text not null default '',
  caption text not null default '',
  category text not null default 'general',
  uploaded_by uuid references public.profiles(id) on delete set null,
  created_at timestamptz not null default now(),
  unique(bucket, object_path)
);

create table if not exists public.slides (
  id uuid primary key default gen_random_uuid(),
  media_id uuid references public.media(id) on delete set null,
  image_url text not null,
  alt_text text not null default '',
  caption text not null default '',
  position integer not null default 0,
  is_active boolean not null default true,
  updated_at timestamptz not null default now()
);

create table if not exists public.news (
  id uuid primary key default gen_random_uuid(),
  slug text not null unique,
  title text not null,
  summary text not null default '',
  body jsonb not null default '{}'::jsonb,
  image_url text,
  status public.content_status not null default 'draft',
  event_date date,
  author_id uuid references public.profiles(id) on delete set null,
  created_at timestamptz not null default now(),
  updated_at timestamptz not null default now(),
  published_at timestamptz
);

create table if not exists public.programmes (
  id uuid primary key default gen_random_uuid(),
  name text not null,
  description text not null default '',
  category text not null default 'academic',
  status public.content_status not null default 'draft',
  position integer not null default 0,
  updated_at timestamptz not null default now()
);

create table if not exists public.enquiries (
  id uuid primary key default gen_random_uuid(),
  name text not null,
  contact text not null,
  subject text not null default '',
  message text not null,
  status text not null default 'new' check (status in ('new','in_progress','resolved','archived')),
  created_at timestamptz not null default now(),
  assigned_to uuid references public.profiles(id) on delete set null
);

create table if not exists public.applications (
  id uuid primary key default gen_random_uuid(),
  applicant_name text not null,
  class_applied_for text not null,
  guardian_name text not null,
  guardian_contact text not null,
  notes text not null default '',
  status text not null default 'received' check (status in ('received','reviewing','contacted','accepted','declined','closed')),
  created_at timestamptz not null default now(),
  reviewed_by uuid references public.profiles(id) on delete set null
);

create table if not exists public.site_settings (
  setting_key text primary key,
  setting_value jsonb not null default '{}'::jsonb,
  updated_by uuid references public.profiles(id) on delete set null,
  updated_at timestamptz not null default now()
);

create table if not exists public.activity_logs (
  id bigint generated always as identity primary key,
  actor_id uuid references public.profiles(id) on delete set null,
  action text not null,
  entity_type text not null,
  entity_id text,
  details jsonb not null default '{}'::jsonb,
  created_at timestamptz not null default now()
);

-- Role helper: SECURITY DEFINER avoids recursive profile RLS checks.
create or replace function public.has_admin_role(allowed_roles public.admin_role[])
returns boolean
language sql stable security definer
set search_path = ''
as $$
  select exists (
    select 1 from public.profiles p
    where p.id = (select auth.uid())
      and p.active = true
      and p.role = any(allowed_roles)
  );
$$;

alter table public.profiles enable row level security;
alter table public.pages enable row level security;
alter table public.media enable row level security;
alter table public.slides enable row level security;
alter table public.news enable row level security;
alter table public.programmes enable row level security;
alter table public.enquiries enable row level security;
alter table public.applications enable row level security;
alter table public.site_settings enable row level security;
alter table public.activity_logs enable row level security;

-- Public visitors can read published public content only.
create policy "public read published pages" on public.pages for select to anon, authenticated using (status = 'published');
create policy "public read published news" on public.news for select to anon, authenticated using (status = 'published');
create policy "public read published programmes" on public.programmes for select to anon, authenticated using (status = 'published');
create policy "public read active slides" on public.slides for select to anon, authenticated using (is_active = true);
create policy "public read public settings" on public.site_settings for select to anon, authenticated using (setting_key in ('public_contact','social_links','school_address'));

-- Authenticated staff can read their own profile; super admins manage all profiles.
create policy "staff read own profile" on public.profiles for select to authenticated using (id = (select auth.uid()) or public.has_admin_role(array['super_admin']::public.admin_role[]));
create policy "super admins manage profiles" on public.profiles for all to authenticated using (public.has_admin_role(array['super_admin']::public.admin_role[])) with check (public.has_admin_role(array['super_admin']::public.admin_role[]));

-- Website editors and super admins manage pages, news and programmes.
create policy "editors manage pages" on public.pages for all to authenticated
using (public.has_admin_role(array['super_admin','website_editor']::public.admin_role[]))
with check (public.has_admin_role(array['super_admin','website_editor']::public.admin_role[]));
create policy "editors manage news" on public.news for all to authenticated
using (public.has_admin_role(array['super_admin','website_editor']::public.admin_role[]))
with check (public.has_admin_role(array['super_admin','website_editor']::public.admin_role[]));
create policy "editors manage programmes" on public.programmes for all to authenticated
using (public.has_admin_role(array['super_admin','website_editor']::public.admin_role[]))
with check (public.has_admin_role(array['super_admin','website_editor']::public.admin_role[]));

-- Media managers, editors and super admins manage media and slides.
create policy "media staff manage media" on public.media for all to authenticated
using (public.has_admin_role(array['super_admin','website_editor','media_manager']::public.admin_role[]))
with check (public.has_admin_role(array['super_admin','website_editor','media_manager']::public.admin_role[]));
create policy "media staff manage slides" on public.slides for all to authenticated
using (public.has_admin_role(array['super_admin','website_editor','media_manager']::public.admin_role[]))
with check (public.has_admin_role(array['super_admin','website_editor','media_manager']::public.admin_role[]));

-- Enquiries and applications are private to admissions staff and super admins.
create policy "admissions staff read enquiries" on public.enquiries for select to authenticated
using (public.has_admin_role(array['super_admin','admissions_officer']::public.admin_role[]));
create policy "admissions staff update enquiries" on public.enquiries for update to authenticated
using (public.has_admin_role(array['super_admin','admissions_officer']::public.admin_role[]))
with check (public.has_admin_role(array['super_admin','admissions_officer']::public.admin_role[]));
create policy "admissions staff read applications" on public.applications for select to authenticated
using (public.has_admin_role(array['super_admin','admissions_officer']::public.admin_role[]));
create policy "admissions staff update applications" on public.applications for update to authenticated
using (public.has_admin_role(array['super_admin','admissions_officer']::public.admin_role[]))
with check (public.has_admin_role(array['super_admin','admissions_officer']::public.admin_role[]));

create policy "super admins manage site settings" on public.site_settings for all to authenticated
using (public.has_admin_role(array['super_admin']::public.admin_role[]))
with check (public.has_admin_role(array['super_admin']::public.admin_role[]));
create policy "super admins read activity logs" on public.activity_logs for select to authenticated
using (public.has_admin_role(array['super_admin']::public.admin_role[]));

-- Explicit grants: RLS policies still determine which rows are accessible.
grant select on public.pages, public.news, public.programmes, public.slides, public.site_settings to anon, authenticated;
grant select, insert, update, delete on public.profiles, public.pages, public.media, public.slides, public.news, public.programmes, public.site_settings to authenticated;
grant select, update on public.enquiries, public.applications to authenticated;
grant select on public.activity_logs to authenticated;

-- Create the first administrator's Auth account in Authentication > Users.
-- Then replace the UUID below and run this separately to assign the first super admin:
-- insert into public.profiles (id, display_name, role, active)
-- values ('AUTH-USER-UUID-HERE', 'School Super Administrator', 'super_admin', true)
-- on conflict (id) do update set role = 'super_admin', active = true;
