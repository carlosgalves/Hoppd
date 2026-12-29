-- Home lists verified beers by name, in pages of 30 (R-CAT-14, R-CAT-33, R-CAT-38).
-- PostgREST cannot order by the ignore_case_and_accents collation, so paging
-- is a read function. It runs with the caller's rights and still asks only
-- for verified beers: a User can already read their own pending ones.

create index beers_verified_display_name_id_idx
  on public.beers (
    display_name collate public.ignore_case_and_accents,
    id
  )
  where status = 'verified';

create function public.list_verified_beers(
  p_after_name text default null,
  p_after_id uuid default null,
  p_limit integer default 30
)
returns table (
  id uuid,
  display_name text,
  brewery_name text,
  style_name_en text,
  style_name_pt text,
  family_name_en text,
  family_name_pt text,
  abv numeric,
  country_code text,
  country_name_en text,
  country_name_pt text,
  image_name text
)
language sql
stable
security invoker
set search_path = ''
as $$
  select
    beers.id,
    beers.display_name,
    breweries.display_name,
    styles.name_en,
    styles.name_pt,
    families.name_en,
    families.name_pt,
    beers.abv,
    countries.code,
    countries.name_en,
    countries.name_pt,
    beers.image_name
  from public.beers
  join public.breweries on breweries.id = beers.brewery_id
  join public.families on families.id = beers.family_id
  left join public.styles on styles.id = beers.style_id
  join public.countries on countries.id = beers.country_id
  where beers.status = 'verified'
    and (
      p_after_name is null
      or p_after_id is null
      or (
        beers.display_name collate public.ignore_case_and_accents,
        beers.id
      ) > (
        p_after_name collate public.ignore_case_and_accents,
        p_after_id
      )
    )
  order by
    beers.display_name collate public.ignore_case_and_accents,
    beers.id
  limit least(greatest(coalesce(p_limit, 30), 1), 30);
$$;

create function public.count_verified_beers()
returns bigint
language sql
stable
security invoker
set search_path = ''
as $$
  select count(*)::bigint
  from public.beers
  where beers.status = 'verified';
$$;

revoke all on function public.list_verified_beers(text, uuid, integer)
  from public, anon, authenticated, service_role;
grant execute on function public.list_verified_beers(text, uuid, integer)
  to anon, authenticated, service_role;

revoke all on function public.count_verified_beers()
  from public, anon, authenticated, service_role;
grant execute on function public.count_verified_beers()
  to anon, authenticated, service_role;
