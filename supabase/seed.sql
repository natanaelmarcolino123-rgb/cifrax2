-- CifraX Original: catalog seed for development and first deployment.
-- All three songs and chord sheets below are original demo content.
-- Re-running this file updates the same records without creating duplicates.

create unique index if not exists songs_artist_normalized_title_uidx
  on public.songs(artist_id, normalized_title);
create unique index if not exists chord_sheets_song_title_uidx
  on public.chord_sheets(song_id, title);

with artist as (
  insert into public.artists(name, biography, website_url, is_published)
  values (
    'CifraX Original',
    'Projeto demonstrativo do CifraX, com canções originais criadas para testar cifras, transposição e leitura no aplicativo.',
    'https://github.com/natanaelmarcolino123-rgb/cifrax2',
    true
  )
  on conflict (normalized_name) do update
    set biography = excluded.biography,
        website_url = excluded.website_url,
        is_published = true
  returning id
),
album as (
  insert into public.albums(artist_id, title, release_year, is_published)
  select id, 'Sessão de Estudo', 2026, true from artist
  on conflict (artist_id, title) do update
    set is_published = true
  returning id, artist_id
),
song_data(title, key_name, content) as (
  values
  (
    'Luz no Caminho',
    'G',
    '[Intro] G  D  Em  C

[Verso 1]
G                 D
Quando a noite vem chegar
Em                C
Uma nova luz vai me guiar

[Refrão]
G              D
Vou seguir, vou caminhar
Em                 C
Com esperança para recomeçar

[Final] G  D  Em  C'
  ),
  (
    'Passos de Fé',
    'C',
    '[Intro] C  G  Am  F

[Verso 1]
C                 G
Cada passo traz coragem
Am                F
Cada dia, uma canção

[Refrão]
C              G
Vou em frente sem parar
Am               F
Com a música no coração

[Final] C  G  Am  F'
  ),
  (
    'Manhã Serena',
    'D',
    '[Intro] D  A  Bm  G

[Verso 1]
D                 A
O sol desperta devagar
Bm                G
E o dia começa a florescer

[Refrão]
D              A
Há novos sonhos para buscar
Bm                 G
E tantos caminhos para percorrer

[Final] D  A  Bm  G'
  )
),
inserted_songs as (
  insert into public.songs(artist_id, album_id, title, is_published)
  select a.id, al.id, sd.title, true
  from artist a
  join album al on al.artist_id = a.id
  cross join song_data sd
  on conflict (artist_id, normalized_title) do update
    set album_id = excluded.album_id,
        is_published = true
  returning id, title
)
insert into public.chord_sheets(
  song_id, title, key_name, capo, content, source_name,
  rights_status, is_published, reviewed_at
)
select s.id, 'Cifra original', sd.key_name, 0, sd.content,
       'CifraX Original', 'authorized', true, now()
from inserted_songs s
join song_data sd on sd.title = s.title
on conflict (song_id, title) do update
  set key_name = excluded.key_name,
      content = excluded.content,
      rights_status = 'authorized',
      is_published = true,
      reviewed_at = now();
