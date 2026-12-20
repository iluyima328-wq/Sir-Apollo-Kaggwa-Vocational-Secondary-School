# Sir Apollo Kaggwa Vocational Secondary School website package

This package contains the static website files and a separate first-draft Supabase database setup script.

## Website files
- The nine HTML pages are in this folder. `index.html` is the homepage.
- `assets/styles.css` contains the styling.
- `assets/site.js` contains the website interactions.
- `assets/photos/` contains the website photographs.
- `assets/school-badge.webp` is the badge image used by the site.

## Preview the website
1. Extract the ZIP file.
2. Open `index.html` in a modern browser, or upload the extracted folder contents to the root of your Netlify site.
3. Keep the `assets` folder beside the HTML files. Do not upload only the HTML files.

## Supabase setup file
The file `supabase/sir_apollo_kaggwa_supabase_setup.sql` is a database schema and Row Level Security starting point. It is not a completed website-to-Supabase integration, and it has not been run against your project or production-audited.

Before using it on a live project:
1. Review the SQL and run it in a test project first.
2. Configure Supabase Auth and create administrator accounts privately.
3. Review and test every Row Level Security policy.
4. Create and secure the required Storage buckets and policies separately.
5. Add server-side Netlify Functions for protected operations. Never put a Supabase secret/service-role key in browser JavaScript or share it in chat.

The public website currently remains a static HTML/CSS/JavaScript website. Including the SQL file does not automatically add a working admin dashboard, database-backed admissions, or media uploads.

## Deployment note
Upload the extracted website folder contents (the HTML files and `assets` folder) to the root of your existing Netlify site. Keep a backup of the current deployed site before replacing anything. Do not upload the outer ZIP itself as the site contents.

## Supabase integration files (added 20 December 2026)

- `supabase/current_schema.sql` is a reference snapshot of the live public schema and RLS policies supplied from the Sir Apollo Kaggwa Supabase project. It is **not** a migration to run against the existing live project.
- `supabase/legacy_first_draft_NOT_FOR_CURRENT_PROJECT.sql` preserves the earlier draft for reference only. Do not run it on the live project; its table names and roles do not match the current schema.
- `assets/supabase-client.js` configures the public Supabase browser client with the project URL and publishable key. RLS must remain enabled.
- `assets/admin-auth.js`, `admin-login.html`, and `admin-dashboard.html` provide administrator sign-in, role verification and an initial dashboard showing counts and recent applications where the role permits.
- `netlify/functions/submit-application.js` is a server-side admissions submission starter. It requires `SUPABASE_URL` and `SUPABASE_SERVICE_ROLE_KEY` as Netlify environment variables. Never put the service-role key in browser code or GitHub.
- `netlify.toml` configures the Netlify Functions directory and submission route.

### Important setup and limitations
1. The existing Supabase project is `ycssfypcjetippwofbjm`. Do not substitute credentials from another school project.
2. No Storage buckets existed when the project metadata was checked. Photo/document uploads will remain unavailable until buckets and carefully scoped Storage policies are created.
3. The live RLS policy inventory has no public INSERT policies for admissions applications, enquiries or visitation requests. The admissions function uses a server-side service key; configure its environment variables before testing.
4. The admin dashboard is an initial authenticated dashboard, not yet the complete page editor, gallery manager, news editor, file uploader or admissions workflow described in the project plan.
5. Public registration remains disabled. Create administrator Auth users privately, then add their matching `admin_profiles` rows.
6. The schema snapshot does not contain private records, Auth passwords, service-role keys, Storage objects or complete event-trigger registration metadata.
7. Back up the current Netlify deployment before uploading this package. Test the new admin login and function on a preview deploy before publishing.
