-- CifraX online foundation. Public chord sheets require explicit authorization.
create extension if not exists pgcrypto;
create extension if not exists unaccent;

create table public.profiles (
 id uuid primary key references auth.users(id) on delete cascade,
 display_name text, avatar_url text,
 created_at timestamptz not null default now(),
 updated_at timestamptz not null default now()
);
create or replace function public.handle_new_user()
returns trigger language plpgsql security definer set search_path = ''
as $$
begin
 insert into public.profiles(id,display_name)
 values(new.id,coalesce(new.raw_user_meta_data->>'display_name',''))
 on conflict(id) do nothing;
 return new;
end;
$$;
create trigger on_auth_user_created after insert on auth.users
for each row execute procedure public.handle_new_user();

create table public.artists (
 id uuid primary key default gen_random_uuid(),
 name text not null,
 normalized_name text generated always as(lower(name)) stored,
 biography text, image_url text, website_url text,
 is_published boolean not null default false,
 created_at timestamptz not null default now(),
 updated_at timestamptz not null default now()
);
create unique index artists_normalized_name_uidx on public.artists(normalized_name);
create index artists_name_search_idx on public.artists using gin(to_tsvector('simple',name));

create table public.albums (
 id uuid primary key default gen_random_uuid(),
 artist_id uuid not null references public.artists(id) on delete cascade,
 title text not null,
 release_year integer check(release_year is null or release_year between 1900 and 2200),
 cover_url text, is_published boolean not null default false,
 created_at timestamptz not null default now(),
 unique(artist_id,title)
);
create table public.songs (
 id uuid primary key default gen_random_uuid(),
 artist_id uuid not null references public.artists(id) on delete cascade,
 album_id uuid references public.albums(id) on delete set null,
 title text not null,
 normalized_title text generated always as(lower(title)) stored,
 duration_seconds integer check(duration_seconds is null or duration_seconds > 0),
 external_url text, is_published boolean not null default false,
 created_at timestamptz not null default now(),
 updated_at timestamptz not null default now()
);
create index songs_artist_idx on public.songs(artist_id);
create index songs_title_search_idx on public.songs using gin(to_tsvector('simple',title));

create table public.chord_sheets (
 id uuid primary key default gen_random_uuid(),
 song_id uuid not null references public.songs(id) on delete cascade,
 title text not null, key_name text,
 capo integer not null default 0 check(capo between 0 and 12),
 content text not null, source_name text, source_url text,
 rights_status text not null default 'pending'
  check(rights_status in('pending','authorized','user_submitted','rejected')),
 is_published boolean not null default false,
 submitted_by uuid references auth.users(id) on delete set null,
 reviewed_at timestamptz,
 created_at timestamptz not null default now(),
 updated_at timestamptz not null default now(),
 check(not is_published or rights_status='authorized')
);
create index chord_sheets_song_idx on public.chord_sheets(song_id);

create table public.user_favorites (
 user_id uuid not null references auth.users(id) on delete cascade,
 song_id uuid not null references public.songs(id) on delete cascade,
 created_at timestamptz not null default now(),
 primary key(user_id,song_id)
);
create table public.user_repertoires (
 id uuid primary key default gen_random_uuid(),
 user_id uuid not null references auth.users(id) on delete cascade,
 name text not null check(length(trim(name)) between 1 and 80),
 created_at timestamptz not null default now(),
 updated_at timestamptz not null default now()
);
create index user_repertoires_user_idx on public.user_repertoires(user_id);
create table public.user_repertoire_songs (
 repertoire_id uuid not null references public.user_repertoires(id) on delete cascade,
 song_id uuid not null references public.songs(id) on delete cascade,
 position integer not null default 0,
 created_at timestamptz not null default now(),
 primary key(repertoire_id,song_id)
);
create table public.user_custom_songs (
 id uuid primary key default gen_random_uuid(),
 user_id uuid not null references auth.users(id) on delete cascade,
 title text not null check(length(trim(title)) between 1 and 160),
 artist_name text not null default '', key_name text,
 capo integer not null default 0 check(capo between 0 and 12),
 content text not null,
 created_at timestamptz not null default now(),
 updated_at timestamptz not null default now()
);
create index user_custom_songs_user_idx on public.user_custom_songs(user_id);

alter table public.profiles enable row level security;
alter table public.artists enable row level security;
alter table public.albums enable row level security;
alter table public.songs enable row level security;
alter table public.chord_sheets enable row level security;
alter table public.user_favorites enable row level security;
alter table public.user_repertoires enable row level security;
alter table public.user_repertoire_songs enable row level security;
alter table public.user_custom_songs enable row level security;

create policy profiles_select_own on public.profiles for select to authenticated using(auth.uid()=id);
create policy profiles_update_own on public.profiles for update to authenticated using(auth.uid()=id) with check(auth.uid()=id);
create policy artists_read_published on public.artists for select to anon,authenticated using(is_published);
create policy albums_read_published on public.albums for select to anon,authenticated using(
 is_published and exists(select 1 from public.artists a where a.id=artist_id and a.is_published));
create policy songs_read_published on public.songs for select to anon,authenticated using(
 is_published and exists(select 1 from public.artists a where a.id=artist_id and a.is_published));
create policy chord_sheets_read_authorized on public.chord_sheets for select to anon,authenticated using(
 is_published and rights_status='authorized'
 and exists(select 1 from public.songs s where s.id=song_id and s.is_published));
create policy favorites_manage_own on public.user_favorites for all to authenticated
 using(auth.uid()=user_id) with check(auth.uid()=user_id);
create policy repertoires_manage_own on public.user_repertoires for all to authenticated
 using(auth.uid()=user_id) with check(auth.uid()=user_id);
create policy repertoire_songs_manage_own on public.user_repertoire_songs for all to authenticated
 using(exists(select 1 from public.user_repertoires r where r.id=repertoire_id and r.user_id=auth.uid()))
 with check(exists(select 1 from public.user_repertoires r where r.id=repertoire_id and r.user_id=auth.uid()));
create policy custom_songs_manage_own on public.user_custom_songs for all to authenticated
 using(auth.uid()=user_id) with check(auth.uid()=user_id);

grant select on public.artists,public.albums,public.songs,public.chord_sheets to anon,authenticated;
grant select,update on public.profiles to authenticated;
grant select,insert,update,delete on public.user_favorites,public.user_repertoires,
 public.user_repertoire_songs,public.user_custom_songs to authenticated;
comment on table public.chord_sheets is
 'Public chord sheets require explicit authorization; user-submitted content remains private until reviewed.';
