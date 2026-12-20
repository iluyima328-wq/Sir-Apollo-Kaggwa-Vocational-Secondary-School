# Sir Apollo Kaggwa Vocational Secondary School website

This package contains a responsive nine-page website with the school's supplied photographs added across the homepage slideshow, page banners, content sections and Gallery.

## Pages
Home, About, Academics, Vocational Studies, Sports & School Life, News & Events, Gallery, Admissions and Contact.

## Features
- Cream and coffee-brown visual theme with light/dark toggle.
- Responsive navigation for mobile and desktop.
- Homepage slideshow using supplied school photographs.
- Supplied school photographs on internal page banners and content sections.
- Gallery with school photographs and captions.
- Floating WhatsApp logo button that opens the enquiry form modal.
- Enquiry form can be closed with the close button, outside click or Escape key.
- Form validates required fields and prepares a WhatsApp message for the visitor to review and send.
- WhatsApp destination number is kept in `assets/site.js`, not printed on the webpage.

## Important limitations
- Enquiries are not stored in a database. Visitors must review and send the prepared message in WhatsApp.
- This package does not yet include a secure administrator dashboard, online admissions database, email notifications or Supabase integration.
- The uploaded school photographs are used as provided; captions describe the visible activity at a general level.
- Confirm all public school details and image permissions before publishing.

## Deploy
Upload the contents of the `Sir_Apollo_Kaggwa_Website` folder to the root of the GitHub repository connected to Netlify. The homepage is `index.html`.


Latest visual update: the shared header and footer have been redesigned in a consistent coffee-brown style, the mobile navigation has been improved, and the homepage slideshow now displays the school photographs without large text overlays. A small heading sits above the photos instead.


Academic resources note: class sections for S1-S6 are prepared, but actual past papers and revision documents must be supplied and approved by the school before upload. No unofficial or invented examination papers are included.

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
