-- Retira composições demonstrativas do catálogo público.
-- Não remove músicas pessoais nem dados de usuários.
update public.chord_sheets
set is_published = false
where source_name = 'CifraX Original';

update public.songs
set is_published = false
where artist_id in (
  select id from public.artists where name = 'CifraX Original'
);

update public.artists
set is_published = false
where name = 'CifraX Original';
