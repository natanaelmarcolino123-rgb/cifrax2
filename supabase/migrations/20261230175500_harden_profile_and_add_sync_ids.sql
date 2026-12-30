-- Hardening and stable client IDs for CifraX cloud sync.
-- The same changes were applied to the hosted project and are idempotent.

create schema if not exists private;

drop trigger if exists on_auth_user_created on auth.users;
drop function if exists public.handle_new_user();

create or replace function private.handle_new_user()
returns trigger
language plpgsql
security definer
set search_path = ''
as $$
begin
  insert into public.profiles (id, display_name)
  values (new.id, coalesce(new.raw_user_meta_data ->> 'display_name', ''))
  on conflict (id) do nothing;
  return new;
end;
$$;

revoke all on function private.handle_new_user() from public;
revoke all on function private.handle_new_user() from anon;
revoke all on function private.handle_new_user() from authenticated;
grant execute on function private.handle_new_user() to postgres;

create trigger on_auth_user_created
after insert on auth.users
for each row execute function private.handle_new_user();

alter table public.user_repertoires
  add column if not exists client_id text;
update public.user_repertoires set client_id = id::text where client_id is null;
alter table public.user_repertoires alter column client_id set not null;
create unique index if not exists user_repertoires_user_client_uidx
  on public.user_repertoires(user_id, client_id);

alter table public.user_custom_songs
  add column if not exists client_id text;
update public.user_custom_songs set client_id = id::text where client_id is null;
alter table public.user_custom_songs alter column client_id set not null;
create unique index if not exists user_custom_songs_user_client_uidx
  on public.user_custom_songs(user_id, client_id);

drop extension if exists unaccent;

create index if not exists chord_sheets_submitted_by_idx
  on public.chord_sheets(submitted_by);
create index if not exists songs_album_id_idx
  on public.songs(album_id);
create index if not exists user_repertoire_songs_song_idx
  on public.user_repertoire_songs(song_id);
create index if not exists user_favorites_song_idx
  on public.user_favorites(song_id);

drop policy if exists profiles_select_own on public.profiles;
create policy profiles_select_own on public.profiles
for select to authenticated using ((select auth.uid()) = id);

drop policy if exists profiles_update_own on public.profiles;
create policy profiles_update_own on public.profiles
for update to authenticated using ((select auth.uid()) = id)
with check ((select auth.uid()) = id);

drop policy if exists favorites_manage_own on public.user_favorites;
create policy favorites_manage_own on public.user_favorites
for all to authenticated using ((select auth.uid()) = user_id)
with check ((select auth.uid()) = user_id);

drop policy if exists repertoires_manage_own on public.user_repertoires;
create policy repertoires_manage_own on public.user_repertoires
for all to authenticated using ((select auth.uid()) = user_id)
with check ((select auth.uid()) = user_id);

drop policy if exists repertoire_songs_manage_own on public.user_repertoire_songs;
create policy repertoire_songs_manage_own on public.user_repertoire_songs
for all to authenticated
using (exists (
  select 1 from public.user_repertoires r
  where r.id = repertoire_id and r.user_id = (select auth.uid())
))
with check (exists (
  select 1 from public.user_repertoires r
  where r.id = repertoire_id and r.user_id = (select auth.uid())
));

drop policy if exists custom_songs_manage_own on public.user_custom_songs;
create policy custom_songs_manage_own on public.user_custom_songs
for all to authenticated using ((select auth.uid()) = user_id)
with check ((select auth.uid()) = user_id);
