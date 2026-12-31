-- Griffradar: Bestand mit Rollen (Leser und Admin)
-- Einmal im Supabase-Projekt unter "SQL Editor" ausführen.
-- Neuheiten, Demnächst, Angebote und Quellen liegen nicht hier, sondern als Dateien im Repository.

create table if not exists public.profiles (
  id uuid primary key references auth.users(id) on delete cascade,
  email text,
  role text not null default 'leser' check (role in ('leser', 'admin')),
  created_at timestamptz not null default now()
);

create table if not exists public.inventory (
  id text primary key default gen_random_uuid()::text,
  data jsonb not null,
  updated_at timestamptz not null default now()
);

-- Rechte für angemeldete Nutzer. Neuere Supabase-Projekte vergeben sie nicht automatisch.
-- Was jemand wirklich darf, entscheiden die Regeln weiter unten.
grant usage on schema public to authenticated;
grant select, update on public.profiles to authenticated;
grant select, insert, update, delete on public.inventory to authenticated;
revoke all on public.profiles, public.inventory from anon;

alter table public.profiles enable row level security;
alter table public.inventory enable row level security;

-- Rolle des angemeldeten Nutzers, ohne Rekursion in den Regeln
create or replace function public.my_role() returns text
language sql stable security definer set search_path = public
as $$ select role from public.profiles where id = auth.uid() $$;
revoke all on function public.my_role() from public, anon;
grant execute on function public.my_role() to authenticated;

-- Wer sich zum ersten Mal anmeldet, bekommt automatisch die Rolle "leser"
create or replace function public.handle_new_user() returns trigger
language plpgsql security definer set search_path = public
as $$ begin
  insert into public.profiles (id, email) values (new.id, new.email) on conflict (id) do nothing;
  return new;
end $$;
drop trigger if exists on_auth_user_created on auth.users;
create trigger on_auth_user_created after insert on auth.users
  for each row execute function public.handle_new_user();

-- Profile: jeder sieht sein eigenes, der Admin alle; nur der Admin ändert Rollen
drop policy if exists "Profil lesen" on public.profiles;
create policy "Profil lesen" on public.profiles for select to authenticated
  using (id = auth.uid() or public.my_role() = 'admin');
drop policy if exists "Rollen ändern" on public.profiles;
create policy "Rollen ändern" on public.profiles for update to authenticated
  using (public.my_role() = 'admin') with check (public.my_role() = 'admin');

-- Bestand: Leser und Admin lesen, nur der Admin schreibt
drop policy if exists "Bestand lesen" on public.inventory;
create policy "Bestand lesen" on public.inventory for select to authenticated
  using (public.my_role() in ('leser', 'admin'));
drop policy if exists "Bestand anlegen" on public.inventory;
create policy "Bestand anlegen" on public.inventory for insert to authenticated
  with check (public.my_role() = 'admin');
drop policy if exists "Bestand ändern" on public.inventory;
create policy "Bestand ändern" on public.inventory for update to authenticated
  using (public.my_role() = 'admin') with check (public.my_role() = 'admin');
drop policy if exists "Bestand löschen" on public.inventory;
create policy "Bestand löschen" on public.inventory for delete to authenticated
  using (public.my_role() = 'admin');

-- Fotos: privater Speicher "fotos", höchstens 3 MB je Bild
insert into storage.buckets (id, name, public, file_size_limit, allowed_mime_types)
values ('fotos', 'fotos', false, 3145728, array['image/jpeg', 'image/png', 'image/webp'])
on conflict (id) do nothing;
drop policy if exists "Fotos sehen" on storage.objects;
create policy "Fotos sehen" on storage.objects for select to authenticated
  using (bucket_id = 'fotos' and public.my_role() in ('leser', 'admin'));
drop policy if exists "Fotos hochladen" on storage.objects;
create policy "Fotos hochladen" on storage.objects for insert to authenticated
  with check (bucket_id = 'fotos' and public.my_role() = 'admin');
drop policy if exists "Fotos löschen" on storage.objects;
create policy "Fotos löschen" on storage.objects for delete to authenticated
  using (bucket_id = 'fotos' and public.my_role() = 'admin');
