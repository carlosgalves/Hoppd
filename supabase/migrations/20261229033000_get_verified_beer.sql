-- A beer's page reads one verified beer, with the details it shows.
-- The function asks only for verified beers: a User can already read their
-- own pending and rejected ones, and until submissions those still answer as
-- missing. It runs with the caller's rights.

create function public.get_verified_beer(p_beer_id uuid)
returns table (
  id uuid,
  display_name text,
  original_name text,
  brewery_id uuid,
  brewery_name text,
  collaborators jsonb,
  family_name_en text,
  family_name_pt text,
  style_name_en text,
  style_name_pt text,
  country_code text,
  country_name_en text,
  country_name_pt text,
  abv numeric,
  ibu numeric,
  vessels jsonb,
  property_tags jsonb,
  description_en text,
  description_pt text,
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
    beers.original_name,
    breweries.id,
    breweries.display_name,
    coalesce(
      (
        select jsonb_agg(
          jsonb_build_object(
            'id', collaborators.id,
            'display_name', collaborators.display_name
          )
          order by collaborators.display_name, collaborators.id
        )
        from public.beer_collaborators
        join public.breweries as collaborators
          on collaborators.id = beer_collaborators.brewery_id
        where beer_collaborators.beer_id = beers.id
      ),
      '[]'::jsonb
    ),
    families.name_en,
    families.name_pt,
    styles.name_en,
    styles.name_pt,
    countries.code,
    countries.name_en,
    countries.name_pt,
    beers.abv,
    beers.ibu,
    coalesce(
      (
        select jsonb_agg(
          jsonb_build_object(
            'name_en', vessels.name_en,
            'name_pt', vessels.name_pt
          )
          order by vessels.name_en, vessels.id
        )
        from public.beer_vessels
        join public.vessels on vessels.id = beer_vessels.vessel_id
        where beer_vessels.beer_id = beers.id
      ),
      '[]'::jsonb
    ),
    coalesce(
      (
        select jsonb_agg(
          jsonb_build_object(
            'name_en', tags.name_en,
            'name_pt', tags.name_pt
          )
          order by tags.name_en, tags.id
        )
        from public.beer_property_tags
        join public.tags on tags.id = beer_property_tags.tag_id
        where beer_property_tags.beer_id = beers.id
      ),
      '[]'::jsonb
    ),
    beers.description_en,
    beers.description_pt,
    beers.image_name
  from public.beers
  join public.breweries on breweries.id = beers.brewery_id
  join public.families on families.id = beers.family_id
  left join public.styles on styles.id = beers.style_id
  join public.countries on countries.id = beers.country_id
  where beers.id = p_beer_id
    and beers.status = 'verified';
$$;

revoke all on function public.get_verified_beer(uuid)
  from public, anon, authenticated, service_role;
grant execute on function public.get_verified_beer(uuid)
  to anon, authenticated, service_role;
