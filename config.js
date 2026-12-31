// Zugang zu Supabase für den Bestand. Beide Werte stehen im Supabase-Projekt unter
// Project Settings > API: "Project URL" und der Schlüssel "anon" bzw. "publishable".
// Dieser Schlüssel darf öffentlich sein, der Schutz kommt aus den Regeln in supabase/schema.sql.
// Niemals den Schlüssel "service_role" oder "secret" hier eintragen.
window.GRIFFRADAR = {
  supabaseUrl: "",
  supabaseKey: ""
};
