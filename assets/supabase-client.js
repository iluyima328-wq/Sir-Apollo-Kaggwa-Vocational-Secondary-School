// Public browser configuration for Sir Apollo Kaggwa Vocational Secondary School.
// The publishable/anon key is designed for browser use; RLS remains the security boundary.
// NEVER add a Supabase service_role key to this file.
(() => {
  const SUPABASE_URL = "https://ycssfypcjetippwofbjm.supabase.co";
  const SUPABASE_PUBLISHABLE_KEY = "sb_publishable_gWJaWtn_O3vnWPx6H5fnpA_eETNWhPU";

  if (!window.supabase || typeof window.supabase.createClient !== "function") {
    console.error("Supabase JS library did not load.");
    return;
  }

  window.sakSupabase = window.supabase.createClient(
    SUPABASE_URL,
    SUPABASE_PUBLISHABLE_KEY,
    {
      auth: {
        persistSession: true,
        autoRefreshToken: true,
        detectSessionInUrl: true
      }
    }
  );
})();
