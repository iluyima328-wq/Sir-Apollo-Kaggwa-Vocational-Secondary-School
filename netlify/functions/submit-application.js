// Netlify Function: secure admissions submission using Supabase service-role key.
// Configure SUPABASE_URL and SUPABASE_SERVICE_ROLE_KEY in Netlify environment variables.
// Never put the service-role key in browser JavaScript or GitHub.
exports.handler = async (event) => {
  const headers = {
    "Content-Type": "application/json",
    "Access-Control-Allow-Origin": process.env.PUBLIC_SITE_ORIGIN || "*",
    "Access-Control-Allow-Headers": "Content-Type",
    "Access-Control-Allow-Methods": "POST, OPTIONS"
  };
  if (event.httpMethod === "OPTIONS") return { statusCode: 204, headers, body: "" };
  if (event.httpMethod !== "POST") return { statusCode: 405, headers, body: JSON.stringify({ error: "Method not allowed" }) };

  const url = process.env.SUPABASE_URL;
  const serviceKey = process.env.SUPABASE_SERVICE_ROLE_KEY;
  if (!url || !serviceKey) return { statusCode: 500, headers, body: JSON.stringify({ error: "Server configuration is incomplete." }) };

  try {
    const input = JSON.parse(event.body || "{}");
    const required = ["student_full_name", "class_applying_for", "parent_guardian_name", "parent_guardian_phone"];
    for (const key of required) {
      if (typeof input[key] !== "string" || !input[key].trim()) {
        return { statusCode: 400, headers, body: JSON.stringify({ error: `Missing required field: ${key}` }) };
      }
    }
    if (!["S1", "S5"].includes(input.class_applying_for)) {
      return { statusCode: 400, headers, body: JSON.stringify({ error: "Applications are currently accepted for S1 and S5 only." }) };
    }
    if (input.day_boarding_preference && !["Day", "Boarding"].includes(input.day_boarding_preference)) {
      return { statusCode: 400, headers, body: JSON.stringify({ error: "Choose Day or Boarding." }) };
    }
    const allowed = [
      "student_full_name", "date_of_birth", "gender", "class_applying_for",
      "previous_school", "previous_class", "parent_guardian_name",
      "parent_guardian_phone", "parent_guardian_email", "home_address",
      "day_boarding_preference"
    ];
    const row = {};
    for (const key of allowed) {
      if (input[key] !== undefined && input[key] !== "") row[key] = input[key];
    }
    row.reference_number = `SAKV-${new Date().toISOString().slice(0,10).replaceAll("-","")}-${Math.random().toString(36).slice(2,8).toUpperCase()}`;
    row.status = "Received";

    const response = await fetch(`${url.replace(/\/$/, "")}/rest/v1/admissions_applications`, {
      method: "POST",
      headers: {
        "apikey": serviceKey,
        "Authorization": `Bearer ${serviceKey}`,
        "Content-Type": "application/json",
        "Prefer": "return=representation"
      },
      body: JSON.stringify(row)
    });
    const result = await response.json().catch(() => ({}));
    if (!response.ok) return { statusCode: 400, headers, body: JSON.stringify({ error: "The application could not be saved.", detail: result.message || result.code || "Database rejected the request." }) };
    return { statusCode: 201, headers, body: JSON.stringify({ success: true, reference_number: row.reference_number }) };
  } catch (error) {
    return { statusCode: 400, headers, body: JSON.stringify({ error: "Invalid submission." }) };
  }
};
