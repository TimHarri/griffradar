# Griffradar

Neu erschienene und angekündigte Klettergriffe, Makros und Volumen, die für Deutschland relevant sind, dazu Angebote der Shops. Läuft als Web-App auf GitHub Pages und lässt sich auf dem Handy über „Zum Home-Bildschirm“ wie eine App ablegen.

## Aufbau

- **Neuheiten, Demnächst, Angebote, Ohne Datum, Quellen** sind öffentlich. Die Daten liegen in `data/*.json` und werden zweimal pro Woche (Montag und Donnerstag gegen 7:40 Uhr) automatisch aktualisiert.
- **Bestand** liegt nicht im Repository, sondern in Supabase. Ihn sehen nur angemeldete Mitglieder.
  - **Leser** sehen den Bestand.
  - **Admin** sieht ihn und kann Sets anlegen, ändern, löschen und Fotos hochladen.
- Anmeldung per E-Mail-Link, ohne Passwort. Neue Konten legt nur der Admin an.

## Einrichten

### 1. GitHub Pages einschalten

Repository > Settings > Pages > „Deploy from a branch“, Branch `main`, Ordner `/ (root)`. Nach etwa einer Minute ist die App unter `https://<benutzername>.github.io/griffradar/` erreichbar.

### 2. Supabase-Projekt anlegen

1. Auf supabase.com ein kostenloses Projekt anlegen, Region am besten „Central EU (Frankfurt)“.
2. **SQL Editor** öffnen, den Inhalt von `supabase/schema.sql` einfügen und ausführen. Das legt die Tabellen, die Rollen, die Regeln und den Fotospeicher `fotos` an.
3. **Authentication > Sign In / Providers**: „Allow new users to sign up“ ausschalten. So kann sich niemand selbst registrieren.
4. **Authentication > URL Configuration**: Als „Site URL“ und unter „Redirect URLs“ die Adresse der App eintragen, also `https://<benutzername>.github.io/griffradar/`.
5. **Authentication > Emails > Magic Link**: In den Text der E-Mail den Code einfügen, zum Beispiel `<p>Oder gib diesen Code in der App ein: <strong>{{ .Token }}</strong></p>`. So klappt die Anmeldung auch in der installierten App, wenn sich der Link im Browser öffnet.
6. **Project Settings > API**: „Project URL“ und den öffentlichen Schlüssel („anon“ oder „publishable“) in `config.js` eintragen. Niemals den Schlüssel „service_role“ oder „secret“ verwenden.

### 3. Admin und Leser anlegen

1. **Authentication > Users > Add user > Send invitation** mit deiner eigenen E-Mail-Adresse. Die Einladung annehmen.
2. Im SQL Editor dich selbst zum Admin machen:
   ```sql
   update public.profiles set role = 'admin' where email = 'deine@adresse.de';
   ```
3. Kollegen genauso einladen. Sie bekommen automatisch die Rolle `leser`.
4. Jemandem den Zugang entziehen: unter Authentication > Users den Nutzer löschen.

### 4. Bisherigen Bestand übernehmen (einmalig)

Die Datei `bestand-import.sql` und die Fotos liegen nicht im Repository, weil das Repository öffentlich ist.

1. `bestand-import.sql` im SQL Editor ausführen.
2. **Storage > fotos** öffnen und die fünf Fotodateien hochladen. Die Dateinamen nicht ändern, sie sind die Kennungen der Fotos.

## Aktualisierung

Eine geplante Aufgabe in Claude liest die Shops, schreibt die Ergebnisse und legt danach die Dateien in `data/` neu an (`tools/export.py`). Der Bestand wird dabei nie exportiert.

## Rückgängig machen

Die vorherigen Grautöne (mit leichtem Grünstich) stehen als Kommentar über den Farbwerten in `index.html`.
