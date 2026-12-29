-- Search finds verified beers and breweries by name, in pages of 30
-- (R-CAT-14, R-CAT-32, R-CAT-33, R-CAT-38, R-CAT-53, R-CAT-56).
-- LIKE and substring search cannot use the ignore_case_and_accents collation,
-- so matching compares slices with that collation. %, _ and quotes stay text.

create function public.catalog_text_equals(p_left text, p_right text)
returns boolean
language sql
immutable
set search_path = ''
as $$
  select p_left is not null
    and p_right is not null
    and p_left collate public.ignore_case_and_accents
      = p_right collate public.ignore_case_and_accents;
$$;

create function public.catalog_text_starts_with(p_text text, p_query text)
returns boolean
language sql
immutable
set search_path = ''
as $$
  select p_text is not null
    and p_query is not null
    and char_length(p_query) > 0
    and char_length(p_text) >= char_length(p_query)
    and public.catalog_text_equals(
      substr(p_text, 1, char_length(p_query)),
      p_query
    );
$$;

create function public.catalog_text_contains(p_text text, p_query text)
returns boolean
language plpgsql
immutable
set search_path = ''
as $$
declare
  v_query_length integer;
  v_text_length integer;
  v_start integer;
begin
  if p_text is null or p_query is null or char_length(p_query) = 0 then
    return false;
  end if;
  v_query_length := char_length(p_query);
  v_text_length := char_length(p_text);
  if v_query_length > v_text_length then
    return false;
  end if;
  for v_start in 1..(v_text_length - v_query_length + 1) loop
    if public.catalog_text_equals(substr(p_text, v_start, v_query_length), p_query) then
      return true;
    end if;
  end loop;
  return false;
end;
$$;

create function public.catalog_name_match_rank(p_name text, p_query text)
returns integer
language sql
immutable
set search_path = ''
as $$
  select case
    when public.catalog_text_equals(p_name, p_query) then 0
    when public.catalog_text_starts_with(p_name, p_query) then 1
    when public.catalog_text_contains(p_name, p_query) then 2
    else null
  end;
$$;

create function public.catalog_best_alias_rank(p_aliases text[], p_query text)
returns integer
language sql
immutable
set search_path = ''
as $$
  select min(public.catalog_name_match_rank(alias, p_query))
  from unnest(coalesce(p_aliases, '{}'::text[])) as alias;
$$;

create function public.catalog_brewery_match_rank(
  p_display_name text,
  p_original_name text,
  p_aliases text[],
  p_query text
)
returns integer
language sql
immutable
set search_path = ''
as $$
  select min(rank)
  from (
    values
      (public.catalog_name_match_rank(p_display_name, p_query)),
      (public.catalog_name_match_rank(p_original_name, p_query) + 3),
      (public.catalog_best_alias_rank(p_aliases, p_query) + 6)
  ) as ranks(rank);
$$;

create function public.search_verified_beers(
  p_query text,
  p_after_rank integer default null,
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
  image_name text,
  match_rank integer
)
language sql
stable
security invoker
set search_path = ''
as $$
  with query as (
    select btrim(coalesce(p_query, '')) as text
  ),
  matched as (
    select
      beers.id,
      beers.display_name,
      breweries.display_name as brewery_name,
      styles.name_en as style_name_en,
      styles.name_pt as style_name_pt,
      families.name_en as family_name_en,
      families.name_pt as family_name_pt,
      beers.abv,
      countries.code as country_code,
      countries.name_en as country_name_en,
      countries.name_pt as country_name_pt,
      beers.image_name,
      least(
        public.catalog_name_match_rank(beers.display_name, query.text),
        public.catalog_name_match_rank(beers.original_name, query.text) + 3,
        public.catalog_best_alias_rank(beers.aliases, query.text) + 6,
        public.catalog_brewery_match_rank(
          breweries.display_name,
          breweries.original_name,
          breweries.aliases,
          query.text
        ) + 9,
        (
          select min(
            public.catalog_brewery_match_rank(
              collaborators.display_name,
              collaborators.original_name,
              collaborators.aliases,
              query.text
            ) + 9
          )
          from public.beer_collaborators
          join public.breweries as collaborators
            on collaborators.id = beer_collaborators.brewery_id
          where beer_collaborators.beer_id = beers.id
        )
      ) as match_rank
    from public.beers
    join public.breweries on breweries.id = beers.brewery_id
    join public.families on families.id = beers.family_id
    left join public.styles on styles.id = beers.style_id
    join public.countries on countries.id = beers.country_id
    cross join query
    where beers.status = 'verified'
      and query.text <> ''
  )
  select
    matched.id,
    matched.display_name,
    matched.brewery_name,
    matched.style_name_en,
    matched.style_name_pt,
    matched.family_name_en,
    matched.family_name_pt,
    matched.abv,
    matched.country_code,
    matched.country_name_en,
    matched.country_name_pt,
    matched.image_name,
    matched.match_rank
  from matched
  where matched.match_rank is not null
    and (
      p_after_rank is null
      or p_after_name is null
      or p_after_id is null
      or (
        matched.match_rank,
        matched.display_name collate public.ignore_case_and_accents,
        matched.id
      ) > (
        p_after_rank,
        p_after_name collate public.ignore_case_and_accents,
        p_after_id
      )
    )
  order by
    matched.match_rank,
    matched.display_name collate public.ignore_case_and_accents,
    matched.id
  limit least(greatest(coalesce(p_limit, 30), 1), 30);
$$;

create function public.search_verified_breweries(
  p_query text,
  p_after_rank integer default null,
  p_after_name text default null,
  p_after_id uuid default null,
  p_limit integer default 30
)
returns table (
  id uuid,
  display_name text,
  country_code text,
  country_name_en text,
  country_name_pt text,
  image_name text,
  beer_count integer,
  match_rank integer
)
language sql
stable
security invoker
set search_path = ''
as $$
  with query as (
    select btrim(coalesce(p_query, '')) as text
  ),
  matched as (
    select
      breweries.id,
      breweries.display_name,
      countries.code as country_code,
      countries.name_en as country_name_en,
      countries.name_pt as country_name_pt,
      breweries.image_name,
      (
        select count(*)::integer
        from public.beers
        where beers.brewery_id = breweries.id
          and beers.status = 'verified'
      ) as beer_count,
      public.catalog_brewery_match_rank(
        breweries.display_name,
        breweries.original_name,
        breweries.aliases,
        query.text
      ) as match_rank
    from public.breweries
    join public.countries on countries.id = breweries.country_id
    cross join query
    where breweries.status = 'verified'
      and query.text <> ''
  )
  select
    matched.id,
    matched.display_name,
    matched.country_code,
    matched.country_name_en,
    matched.country_name_pt,
    matched.image_name,
    matched.beer_count,
    matched.match_rank
  from matched
  where matched.match_rank is not null
    and (
      p_after_rank is null
      or p_after_name is null
      or p_after_id is null
      or (
        matched.match_rank,
        matched.display_name collate public.ignore_case_and_accents,
        matched.id
      ) > (
        p_after_rank,
        p_after_name collate public.ignore_case_and_accents,
        p_after_id
      )
    )
  order by
    matched.match_rank,
    matched.display_name collate public.ignore_case_and_accents,
    matched.id
  limit least(greatest(coalesce(p_limit, 30), 1), 30);
$$;

create function public.count_matching_verified_beers(p_query text)
returns bigint
language sql
stable
security invoker
set search_path = ''
as $$
  select count(*)::bigint
  from public.beers
  join public.breweries on breweries.id = beers.brewery_id
  where beers.status = 'verified'
    and btrim(coalesce(p_query, '')) <> ''
    and least(
      public.catalog_name_match_rank(beers.display_name, btrim(p_query)),
      public.catalog_name_match_rank(beers.original_name, btrim(p_query)) + 3,
      public.catalog_best_alias_rank(beers.aliases, btrim(p_query)) + 6,
      public.catalog_brewery_match_rank(
        breweries.display_name,
        breweries.original_name,
        breweries.aliases,
        btrim(p_query)
      ) + 9,
      (
        select min(
          public.catalog_brewery_match_rank(
            collaborators.display_name,
            collaborators.original_name,
            collaborators.aliases,
            btrim(p_query)
          ) + 9
        )
        from public.beer_collaborators
        join public.breweries as collaborators
          on collaborators.id = beer_collaborators.brewery_id
        where beer_collaborators.beer_id = beers.id
      )
    ) is not null;
$$;

create function public.count_matching_verified_breweries(p_query text)
returns bigint
language sql
stable
security invoker
set search_path = ''
as $$
  select count(*)::bigint
  from public.breweries
  where breweries.status = 'verified'
    and btrim(coalesce(p_query, '')) <> ''
    and public.catalog_brewery_match_rank(
      breweries.display_name,
      breweries.original_name,
      breweries.aliases,
      btrim(p_query)
    ) is not null;
$$;

revoke all on function public.catalog_text_equals(text, text)
  from public, anon, authenticated, service_role;
revoke all on function public.catalog_text_starts_with(text, text)
  from public, anon, authenticated, service_role;
revoke all on function public.catalog_text_contains(text, text)
  from public, anon, authenticated, service_role;
revoke all on function public.catalog_name_match_rank(text, text)
  from public, anon, authenticated, service_role;
revoke all on function public.catalog_best_alias_rank(text[], text)
  from public, anon, authenticated, service_role;
revoke all on function public.catalog_brewery_match_rank(text, text, text[], text)
  from public, anon, authenticated, service_role;

grant execute on function public.catalog_text_equals(text, text)
  to anon, authenticated, service_role;
grant execute on function public.catalog_text_starts_with(text, text)
  to anon, authenticated, service_role;
grant execute on function public.catalog_text_contains(text, text)
  to anon, authenticated, service_role;
grant execute on function public.catalog_name_match_rank(text, text)
  to anon, authenticated, service_role;
grant execute on function public.catalog_best_alias_rank(text[], text)
  to anon, authenticated, service_role;
grant execute on function public.catalog_brewery_match_rank(text, text, text[], text)
  to anon, authenticated, service_role;

revoke all on function public.search_verified_beers(text, integer, text, uuid, integer)
  from public, anon, authenticated, service_role;
grant execute on function public.search_verified_beers(text, integer, text, uuid, integer)
  to anon, authenticated, service_role;

revoke all on function public.search_verified_breweries(text, integer, text, uuid, integer)
  from public, anon, authenticated, service_role;
grant execute on function public.search_verified_breweries(text, integer, text, uuid, integer)
  to anon, authenticated, service_role;

revoke all on function public.count_matching_verified_beers(text)
  from public, anon, authenticated, service_role;
grant execute on function public.count_matching_verified_beers(text)
  to anon, authenticated, service_role;

revoke all on function public.count_matching_verified_breweries(text)
  from public, anon, authenticated, service_role;
grant execute on function public.count_matching_verified_breweries(text)
  to anon, authenticated, service_role;
