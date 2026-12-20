-- Sir Apollo Kaggwa Vocational Secondary School
-- LIVE SCHEMA REFERENCE SNAPSHOT
-- Project ref: ycssfypcjetippwofbjm
-- Project URL: https://ycssfypcjetippwofbjm.supabase.co
-- Prepared from the live schema metadata supplied by the project owner on 2026-12-20.
--
-- IMPORTANT:
-- This is a documentation / recovery reference, NOT a migration to run blindly
-- against the already-existing live project. It records the public tables,
-- constraints, helper functions, indexes and RLS policies reported by Supabase.
-- It does not contain table data, Auth users, secrets, Storage objects, or
-- complete event-trigger attachment metadata.
--
-- Existing public schema contains 14 tables. All 14 have RLS enabled according
-- to the policy inventory. Supabase Storage currently has no buckets.
-- No public-schema triggers were returned by information_schema.triggers.
-- The function rls_auto_enable exists as an event-trigger function; the exact
-- event-trigger registration/name was not included in the metadata export.

CREATE EXTENSION IF NOT EXISTS pgcrypto;

-- ---------------------------------------------------------------------------
-- TABLES
-- ---------------------------------------------------------------------------

CREATE TABLE public.admin_activity_logs (
    id uuid NOT NULL DEFAULT gen_random_uuid(),
    admin_user_id uuid,
    action text NOT NULL,
    affected_table text,
    affected_record_id text,
    details jsonb NOT NULL DEFAULT '{}'::jsonb,
    created_at timestamptz NOT NULL DEFAULT now(),
    CONSTRAINT admin_activity_logs_pkey PRIMARY KEY (id),
    CONSTRAINT admin_activity_logs_admin_user_id_fkey
      FOREIGN KEY (admin_user_id) REFERENCES auth.users(id) ON DELETE SET NULL
);

CREATE TABLE public.admin_profiles (
    user_id uuid NOT NULL,
    full_name text NOT NULL,
    role text NOT NULL,
    is_active boolean NOT NULL DEFAULT true,
    created_at timestamptz NOT NULL DEFAULT now(),
    updated_at timestamptz NOT NULL DEFAULT now(),
    CONSTRAINT admin_profiles_pkey PRIMARY KEY (user_id),
    CONSTRAINT admin_profiles_role_check
      CHECK (role = ANY (ARRAY['super_admin'::text, 'content_editor'::text, 'admissions_officer'::text])),
    CONSTRAINT admin_profiles_user_id_fkey
      FOREIGN KEY (user_id) REFERENCES auth.users(id) ON DELETE CASCADE
);

CREATE TABLE public.admissions_applications (
    id uuid NOT NULL DEFAULT gen_random_uuid(),
    reference_number text NOT NULL,
    student_full_name text NOT NULL,
    date_of_birth date,
    gender text,
    class_applying_for text NOT NULL,
    previous_school text,
    previous_class text,
    parent_guardian_name text NOT NULL,
    parent_guardian_phone text NOT NULL,
    parent_guardian_email text,
    home_address text,
    day_boarding_preference text,
    passport_photo_path text,
    academic_results_path text,
    status text NOT NULL DEFAULT 'Received'::text,
    admissions_notes text,
    reviewed_by uuid,
    submitted_at timestamptz NOT NULL DEFAULT now(),
    updated_at timestamptz NOT NULL DEFAULT now(),
    CONSTRAINT admissions_applications_pkey PRIMARY KEY (id),
    CONSTRAINT admissions_applications_reference_number_key UNIQUE (reference_number),
    CONSTRAINT admissions_applications_class_applying_for_check
      CHECK (class_applying_for = ANY (ARRAY['S1'::text, 'S5'::text])),
    CONSTRAINT admissions_applications_day_boarding_preference_check
      CHECK (day_boarding_preference = ANY (ARRAY['Day'::text, 'Boarding'::text])),
    CONSTRAINT admissions_applications_status_check
      CHECK (status = ANY (ARRAY['Received'::text, 'Under Review'::text, 'Accepted'::text, 'Not Accepted'::text])),
    CONSTRAINT admissions_applications_reviewed_by_fkey
      FOREIGN KEY (reviewed_by) REFERENCES auth.users(id) ON DELETE SET NULL
);

CREATE TABLE public.application_reference_counter (
    id integer NOT NULL DEFAULT 1,
    last_number bigint NOT NULL DEFAULT 0,
    CONSTRAINT application_reference_counter_pkey PRIMARY KEY (id),
    CONSTRAINT application_reference_counter_id_check CHECK (id = 1)
);

CREATE TABLE public.downloadable_documents (
    id uuid NOT NULL DEFAULT gen_random_uuid(),
    title text NOT NULL,
    description text,
    category text,
    file_path text NOT NULL,
    is_published boolean NOT NULL DEFAULT false,
    uploaded_by uuid,
    created_at timestamptz NOT NULL DEFAULT now(),
    updated_at timestamptz NOT NULL DEFAULT now(),
    CONSTRAINT downloadable_documents_pkey PRIMARY KEY (id),
    CONSTRAINT downloadable_documents_uploaded_by_fkey
      FOREIGN KEY (uploaded_by) REFERENCES auth.users(id) ON DELETE SET NULL
);

CREATE TABLE public.enquiries (
    id uuid NOT NULL DEFAULT gen_random_uuid(),
    full_name text NOT NULL,
    phone text NOT NULL,
    email text,
    category text NOT NULL,
    message text NOT NULL,
    status text NOT NULL DEFAULT 'New'::text,
    assigned_to uuid,
    created_at timestamptz NOT NULL DEFAULT now(),
    updated_at timestamptz NOT NULL DEFAULT now(),
    CONSTRAINT enquiries_pkey PRIMARY KEY (id),
    CONSTRAINT enquiries_status_check
      CHECK (status = ANY (ARRAY['New'::text, 'In Progress'::text, 'Resolved'::text])),
    CONSTRAINT enquiries_assigned_to_fkey
      FOREIGN KEY (assigned_to) REFERENCES auth.users(id) ON DELETE SET NULL
);

CREATE TABLE public.gallery_albums (
    id uuid NOT NULL DEFAULT gen_random_uuid(),
    title text NOT NULL,
    slug text NOT NULL,
    description text,
    cover_image_url text,
    is_published boolean NOT NULL DEFAULT false,
    sort_order integer NOT NULL DEFAULT 0,
    created_by uuid,
    created_at timestamptz NOT NULL DEFAULT now(),
    updated_at timestamptz NOT NULL DEFAULT now(),
    CONSTRAINT gallery_albums_pkey PRIMARY KEY (id),
    CONSTRAINT gallery_albums_slug_key UNIQUE (slug),
    CONSTRAINT gallery_albums_created_by_fkey
      FOREIGN KEY (created_by) REFERENCES auth.users(id) ON DELETE SET NULL
);

CREATE TABLE public.gallery_photos (
    id uuid NOT NULL DEFAULT gen_random_uuid(),
    album_id uuid NOT NULL,
    image_url text NOT NULL,
    caption text,
    alt_text text,
    sort_order integer NOT NULL DEFAULT 0,
    is_published boolean NOT NULL DEFAULT false,
    created_at timestamptz NOT NULL DEFAULT now(),
    CONSTRAINT gallery_photos_pkey PRIMARY KEY (id),
    CONSTRAINT gallery_photos_album_id_fkey
      FOREIGN KEY (album_id) REFERENCES public.gallery_albums(id) ON DELETE CASCADE
);

CREATE TABLE public.news_events (
    id uuid NOT NULL DEFAULT gen_random_uuid(),
    title text NOT NULL,
    slug text NOT NULL,
    summary text,
    body text,
    cover_image_url text,
    event_date timestamptz,
    status text NOT NULL DEFAULT 'draft'::text,
    published_at timestamptz,
    author_id uuid,
    created_at timestamptz NOT NULL DEFAULT now(),
    updated_at timestamptz NOT NULL DEFAULT now(),
    CONSTRAINT news_events_pkey PRIMARY KEY (id),
    CONSTRAINT news_events_slug_key UNIQUE (slug),
    CONSTRAINT news_events_status_check
      CHECK (status = ANY (ARRAY['draft'::text, 'published'::text])),
    CONSTRAINT news_events_author_id_fkey
      FOREIGN KEY (author_id) REFERENCES auth.users(id) ON DELETE SET NULL
);

CREATE TABLE public.pages (
    id uuid NOT NULL DEFAULT gen_random_uuid(),
    slug text NOT NULL,
    title text NOT NULL,
    content jsonb NOT NULL DEFAULT '{}'::jsonb,
    seo_title text,
    seo_description text,
    status text NOT NULL DEFAULT 'draft'::text,
    created_by uuid,
    updated_at timestamptz NOT NULL DEFAULT now(),
    created_at timestamptz NOT NULL DEFAULT now(),
    CONSTRAINT pages_pkey PRIMARY KEY (id),
    CONSTRAINT pages_slug_key UNIQUE (slug),
    CONSTRAINT pages_status_check
      CHECK (status = ANY (ARRAY['draft'::text, 'published'::text])),
    CONSTRAINT pages_created_by_fkey
      FOREIGN KEY (created_by) REFERENCES auth.users(id) ON DELETE SET NULL
);

CREATE TABLE public.school_calendar (
    id uuid NOT NULL DEFAULT gen_random_uuid(),
    title text NOT NULL,
    description text,
    event_type text,
    start_date timestamptz NOT NULL,
    end_date timestamptz,
    is_published boolean NOT NULL DEFAULT false,
    created_at timestamptz NOT NULL DEFAULT now(),
    updated_at timestamptz NOT NULL DEFAULT now(),
    CONSTRAINT school_calendar_pkey PRIMARY KEY (id)
);

CREATE TABLE public.site_settings (
    setting_key text NOT NULL,
    setting_value jsonb NOT NULL DEFAULT '{}'::jsonb,
    updated_at timestamptz NOT NULL DEFAULT now(),
    CONSTRAINT site_settings_pkey PRIMARY KEY (setting_key)
);

CREATE TABLE public.visitation_requests (
    id uuid NOT NULL DEFAULT gen_random_uuid(),
    visitor_name text NOT NULL,
    phone text NOT NULL,
    email text,
    preferred_date date NOT NULL,
    preferred_time text,
    purpose text,
    status text NOT NULL DEFAULT 'Pending'::text,
    confirmed_date date,
    confirmed_time text,
    staff_notes text,
    reviewed_by uuid,
    created_at timestamptz NOT NULL DEFAULT now(),
    updated_at timestamptz NOT NULL DEFAULT now(),
    CONSTRAINT visitation_requests_pkey PRIMARY KEY (id),
    CONSTRAINT visitation_requests_status_check
      CHECK (status = ANY (ARRAY['Pending'::text, 'Approved'::text, 'Rescheduled'::text, 'Declined'::text])),
    CONSTRAINT visitation_requests_reviewed_by_fkey
      FOREIGN KEY (reviewed_by) REFERENCES auth.users(id) ON DELETE SET NULL
);

CREATE TABLE public.vocational_courses (
    id uuid NOT NULL DEFAULT gen_random_uuid(),
    course_name text NOT NULL,
    description text,
    image_url text,
    is_published boolean NOT NULL DEFAULT false,
    sort_order integer NOT NULL DEFAULT 0,
    created_at timestamptz NOT NULL DEFAULT now(),
    updated_at timestamptz NOT NULL DEFAULT now(),
    CONSTRAINT vocational_courses_pkey PRIMARY KEY (id),
    CONSTRAINT vocational_courses_course_name_key UNIQUE (course_name)
);

-- ---------------------------------------------------------------------------
-- HELPER FUNCTIONS
-- ---------------------------------------------------------------------------

CREATE OR REPLACE FUNCTION public.has_admin_role(allowed_roles text[])
RETURNS boolean
LANGUAGE sql
STABLE
SECURITY DEFINER
SET search_path TO 'public'
AS $function$
    SELECT EXISTS (
        SELECT 1
        FROM public.admin_profiles
        WHERE user_id = (SELECT auth.uid())
          AND is_active = TRUE
          AND role = ANY(allowed_roles)
    );
$function$;

-- Existing event-trigger function body as reported by information_schema.
-- The event-trigger registration/name itself was not included in the export.
CREATE OR REPLACE FUNCTION public.rls_auto_enable()
RETURNS event_trigger
LANGUAGE plpgsql
AS $function$
DECLARE
  cmd record;
  tbl name;
BEGIN
  FOR cmd IN
    SELECT *
    FROM pg_event_trigger_ddl_commands()
    WHERE command_tag IN ('CREATE TABLE', 'CREATE TABLE AS', 'SELECT INTO')
      AND object_type IN ('table','partitioned table')
  LOOP
     IF cmd.schema_name IS NOT NULL AND cmd.schema_name IN ('public') AND cmd.schema_name NOT IN ('pg_catalog','information_schema') AND cmd.schema_name NOT LIKE 'pg_toast%' AND cmd.schema_name NOT LIKE 'pg_temp%' THEN
      BEGIN
        SELECT c.relname INTO tbl FROM pg_catalog.pg_class c WHERE c.oid = cmd.objid;
        EXECUTE format('alter table if exists %I.%I enable row level security', cmd.schema_name, tbl);
        RAISE LOG 'rls_auto_enable: enabled RLS on %', cmd.object_identity;
      EXCEPTION
        WHEN OTHERS THEN
          RAISE LOG 'rls_auto_enable: failed to enable RLS on %', cmd.object_identity;
      END;
     ELSE
        RAISE LOG 'rls_auto_enable: skip % (either system schema or not in enforced list: %.)', cmd.object_identity, cmd.schema_name;
     END IF;
  END LOOP;
END;
$function$;

-- ---------------------------------------------------------------------------
-- ROW LEVEL SECURITY
-- ---------------------------------------------------------------------------

ALTER TABLE public.admin_activity_logs ENABLE ROW LEVEL SECURITY;
ALTER TABLE public.admin_profiles ENABLE ROW LEVEL SECURITY;
ALTER TABLE public.admissions_applications ENABLE ROW LEVEL SECURITY;
ALTER TABLE public.application_reference_counter ENABLE ROW LEVEL SECURITY;
ALTER TABLE public.downloadable_documents ENABLE ROW LEVEL SECURITY;
ALTER TABLE public.enquiries ENABLE ROW LEVEL SECURITY;
ALTER TABLE public.gallery_albums ENABLE ROW LEVEL SECURITY;
ALTER TABLE public.gallery_photos ENABLE ROW LEVEL SECURITY;
ALTER TABLE public.news_events ENABLE ROW LEVEL SECURITY;
ALTER TABLE public.pages ENABLE ROW LEVEL SECURITY;
ALTER TABLE public.school_calendar ENABLE ROW LEVEL SECURITY;
ALTER TABLE public.site_settings ENABLE ROW LEVEL SECURITY;
ALTER TABLE public.visitation_requests ENABLE ROW LEVEL SECURITY;
ALTER TABLE public.vocational_courses ENABLE ROW LEVEL SECURITY;

-- Policies below reproduce the policy inventory supplied by the owner.
-- Remove/review existing policies before applying these to a fresh project;
-- PostgreSQL does not support CREATE POLICY IF NOT EXISTS.

CREATE POLICY "Super admins can insert activity logs"
ON public.admin_activity_logs FOR INSERT TO authenticated
WITH CHECK (public.has_admin_role(ARRAY['super_admin'::text]));

CREATE POLICY "Super admins can view activity logs"
ON public.admin_activity_logs FOR SELECT TO authenticated
USING (public.has_admin_role(ARRAY['super_admin'::text]));

CREATE POLICY "Admins can view their own profile"
ON public.admin_profiles FOR SELECT TO authenticated
USING ((user_id = (SELECT auth.uid())) OR public.has_admin_role(ARRAY['super_admin'::text]));

CREATE POLICY "Super admins can manage admin profiles"
ON public.admin_profiles FOR ALL TO authenticated
USING (public.has_admin_role(ARRAY['super_admin'::text]))
WITH CHECK (public.has_admin_role(ARRAY['super_admin'::text]));

CREATE POLICY "Admissions staff can manage applications"
ON public.admissions_applications FOR ALL TO authenticated
USING (public.has_admin_role(ARRAY['super_admin'::text, 'admissions_officer'::text]))
WITH CHECK (public.has_admin_role(ARRAY['super_admin'::text, 'admissions_officer'::text]));

CREATE POLICY "Editors can manage documents"
ON public.downloadable_documents FOR ALL TO authenticated
USING (public.has_admin_role(ARRAY['super_admin'::text, 'content_editor'::text]))
WITH CHECK (public.has_admin_role(ARRAY['super_admin'::text, 'content_editor'::text]));

CREATE POLICY "Public can view published documents"
ON public.downloadable_documents FOR SELECT TO anon, authenticated
USING (is_published = true);

CREATE POLICY "Admissions staff can manage enquiries"
ON public.enquiries FOR ALL TO authenticated
USING (public.has_admin_role(ARRAY['super_admin'::text, 'admissions_officer'::text]))
WITH CHECK (public.has_admin_role(ARRAY['super_admin'::text, 'admissions_officer'::text]));

CREATE POLICY "Editors can manage albums"
ON public.gallery_albums FOR ALL TO authenticated
USING (public.has_admin_role(ARRAY['super_admin'::text, 'content_editor'::text]))
WITH CHECK (public.has_admin_role(ARRAY['super_admin'::text, 'content_editor'::text]));

CREATE POLICY "Public can read published albums"
ON public.gallery_albums FOR SELECT TO anon, authenticated
USING (is_published = true);

CREATE POLICY "Editors can manage photos"
ON public.gallery_photos FOR ALL TO authenticated
USING (public.has_admin_role(ARRAY['super_admin'::text, 'content_editor'::text]))
WITH CHECK (public.has_admin_role(ARRAY['super_admin'::text, 'content_editor'::text]));

CREATE POLICY "Public can read published photos"
ON public.gallery_photos FOR SELECT TO anon, authenticated
USING (
  is_published = true
  AND EXISTS (
    SELECT 1 FROM public.gallery_albums
    WHERE gallery_albums.id = gallery_photos.album_id
      AND gallery_albums.is_published = true
  )
);

CREATE POLICY "Editors can manage news"
ON public.news_events FOR ALL TO authenticated
USING (public.has_admin_role(ARRAY['super_admin'::text, 'content_editor'::text]))
WITH CHECK (public.has_admin_role(ARRAY['super_admin'::text, 'content_editor'::text]));

CREATE POLICY "Public can read published news"
ON public.news_events FOR SELECT TO anon, authenticated
USING (status = 'published'::text);

CREATE POLICY "Editors can manage pages"
ON public.pages FOR ALL TO authenticated
USING (public.has_admin_role(ARRAY['super_admin'::text, 'content_editor'::text]))
WITH CHECK (public.has_admin_role(ARRAY['super_admin'::text, 'content_editor'::text]));

CREATE POLICY "Public can read published pages"
ON public.pages FOR SELECT TO anon, authenticated
USING (status = 'published'::text);

CREATE POLICY "Editors can manage calendar"
ON public.school_calendar FOR ALL TO authenticated
USING (public.has_admin_role(ARRAY['super_admin'::text, 'content_editor'::text]))
WITH CHECK (public.has_admin_role(ARRAY['super_admin'::text, 'content_editor'::text]));

CREATE POLICY "Public can view published calendar events"
ON public.school_calendar FOR SELECT TO anon, authenticated
USING (is_published = true);

CREATE POLICY "Editors can manage website settings"
ON public.site_settings FOR ALL TO authenticated
USING (public.has_admin_role(ARRAY['super_admin'::text, 'content_editor'::text]))
WITH CHECK (public.has_admin_role(ARRAY['super_admin'::text, 'content_editor'::text]));

CREATE POLICY "Public can read website settings"
ON public.site_settings FOR SELECT TO anon, authenticated
USING (true);

CREATE POLICY "Admissions staff can manage visitation requests"
ON public.visitation_requests FOR ALL TO authenticated
USING (public.has_admin_role(ARRAY['super_admin'::text, 'admissions_officer'::text]))
WITH CHECK (public.has_admin_role(ARRAY['super_admin'::text, 'admissions_officer'::text]));

CREATE POLICY "Editors can manage courses"
ON public.vocational_courses FOR ALL TO authenticated
USING (public.has_admin_role(ARRAY['super_admin'::text, 'content_editor'::text]))
WITH CHECK (public.has_admin_role(ARRAY['super_admin'::text, 'content_editor'::text]));

CREATE POLICY "Public can view published courses"
ON public.vocational_courses FOR SELECT TO anon, authenticated
USING (is_published = true);

-- ---------------------------------------------------------------------------
-- INDEXES
-- ---------------------------------------------------------------------------
-- The supplied pg_indexes output showed only the following unique indexes:
-- primary-key backing indexes on each table, plus UNIQUE constraint indexes:
-- admissions_applications(reference_number)
-- gallery_albums(slug)
-- news_events(slug)
-- pages(slug)
-- site_settings(setting_key)
-- vocational_courses(course_name)
-- These indexes are automatically created by the PRIMARY KEY / UNIQUE
-- constraints above. Do not issue separate CREATE INDEX statements here,
-- because that would attempt to create duplicate indexes.
--
-- ---------------------------------------------------------------------------
-- IMPORTANT SECURITY / RESTORATION NOTES
-- ---------------------------------------------------------------------------
-- 1. The live policies contain no anon/public INSERT policy for admissions_applications,
--    enquiries or visitation_requests. A public form needs a protected server-side
--    submission route or a separately reviewed policy; do not weaken RLS casually.
-- 2. The live project currently has no Storage buckets. No bucket policies are included.
-- 3. Auth users and their passwords are not represented in this schema snapshot.
-- 4. The live super_admin profile is tied to an Auth UUID; create/confirm the Auth
--    user first, then insert the matching admin_profiles row through a trusted route.
-- 5. Do not place a service_role key in browser code or commit it to GitHub.
-- 6. This file contains no INSERT statements for live school records.
