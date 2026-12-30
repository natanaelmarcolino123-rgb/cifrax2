-- Register Harpa Cristã as a dedicated public catalog collection.
-- Hymn texts and chord sheets are not copied or seeded by this migration.
insert into public.artists (
  name,
  biography,
  website_url,
  is_published
)
values (
  'Harpa Cristã',
  'Hinário cristão. O CifraX exibe apenas metadados, letras e cifras com autorização adequada.',
  'https://www.harpacrista.com.br/',
  true
)
on conflict (normalized_name) do update
set biography = excluded.biography,
    website_url = excluded.website_url,
    is_published = true;
