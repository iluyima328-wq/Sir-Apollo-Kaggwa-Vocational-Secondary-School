
// Loads published homepage content from the existing Supabase pages table.
// Existing HTML content remains visible if the database request fails.

(async function loadHomepageContent() {
  "use strict";

  const fallbackMessage = "The website is currently showing its default homepage content.";

  try {
    if (!window.sakSupabase) {
      console.warn("Homepage content: Supabase client is not available.");
      return;
    }

    const { data, error } = await window.sakSupabase
      .from("pages")
      .select("title, content, seo_title, seo_description")
      .eq("slug", "home")
      .eq("status", "published")
      .maybeSingle();

    if (error) {
      console.error("Could not load published homepage content:", error);
      return;
    }

    if (!data) {
      console.info("No published homepage content found. Default content remains visible.");
      return;
    }

    const content = data.content || {};

    // Update text safely without interpreting database content as HTML.
    const fieldNames = [
      "heroTitle",
      "heroSubtitle",
      "introHeading",
      "introText",
      "welcomeHeading",
      "welcomeText",
      "headteacherName"
    ];

    fieldNames.forEach((fieldName) => {
      const element = document.querySelector(`[data-home="${fieldName}"]`);
      const value = content[fieldName];

      if (element && typeof value === "string" && value.trim() !== "") {
        element.textContent = value;
      }
    });

    // Update the browser title when an SEO title has been published.
    if (typeof data.seo_title === "string" && data.seo_title.trim()) {
      document.title = data.seo_title.trim();
    }

    // Update the search-engine description when supplied.
    if (
      typeof data.seo_description === "string" &&
      data.seo_description.trim()
    ) {
      const description = document.querySelector('meta[name="description"]');

      if (description) {
        description.setAttribute("content", data.seo_description.trim());
      }
    }

    console.info("Published homepage content loaded successfully.");

  } catch (error) {
    console.error(fallbackMessage, error);
  }
})();
