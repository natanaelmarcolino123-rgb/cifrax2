-- O catálogo público não recebe composições fictícias.
-- Registros reais exigem metadados verificados e direitos confirmados.
create unique index if not exists songs_artist_normalized_title_uidx
  on public.songs(artist_id, normalized_title);
create unique index if not exists chord_sheets_song_title_uidx
  on public.chord_sheets(song_id, title);
