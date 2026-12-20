// Shared authentication and role guard for the private admin area.
window.SAKAdmin = (() => {
  const client = () => {
    if (!window.sakSupabase) throw new Error("Supabase client is not ready.");
    return window.sakSupabase;
  };

  async function signIn(email, password) {
    const { data, error } = await client().auth.signInWithPassword({ email, password });
    if (error) throw error;
    const { data: profile, error: profileError } = await client()
      .from("admin_profiles")
      .select("user_id, full_name, role, is_active")
      .eq("user_id", data.user.id)
      .maybeSingle();
    if (profileError) {
      await client().auth.signOut();
      throw profileError;
    }
    if (!profile || !profile.is_active) {
      await client().auth.signOut();
      throw new Error("This account does not have an active school administrator profile.");
    }
    return profile;
  }

  async function requireAdmin(allowedRoles = ["super_admin", "content_editor", "admissions_officer"]) {
    const { data: { session }, error } = await client().auth.getSession();
    if (error) throw error;
    if (!session) {
      location.replace("admin-login.html");
      return null;
    }
    const { data: profile, error: profileError } = await client()
      .from("admin_profiles")
      .select("user_id, full_name, role, is_active")
      .eq("user_id", session.user.id)
      .maybeSingle();
    if (profileError) throw profileError;
    if (!profile || !profile.is_active || !allowedRoles.includes(profile.role)) {
      await client().auth.signOut();
      location.replace("admin-login.html?reason=unauthorized");
      return null;
    }
    return { session, profile };
  }

  async function signOut() {
    const { error } = await client().auth.signOut();
    if (error) throw error;
    location.replace("admin-login.html");
  }

  return { signIn, requireAdmin, signOut };
})();
