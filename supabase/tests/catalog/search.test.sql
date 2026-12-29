-- Search finds verified beers and breweries by name (R-CAT-32, R-CAT-33).

begin;
select plan(35);

create function pg_temp.add_auth_user(
  p_id uuid,
  p_email text,
  p_username text
)
returns void
language plpgsql
set search_path = ''
as $$
begin
  insert into auth.users (
    instance_id, id, aud, role, email, encrypted_password, email_confirmed_at,
    raw_app_meta_data, raw_user_meta_data, created_at, updated_at,
    confirmation_token, recovery_token, email_change, email_change_token_new
  )
  values (
    '00000000-0000-0000-0000-000000000000',
    p_id,
    'authenticated',
    'authenticated',
    p_email,
    extensions.crypt('password1', extensions.gen_salt('bf')),
    now(),
    '{"provider": "email", "providers": ["email"]}'::jsonb,
    jsonb_build_object('username', p_username, 'is_adult', true),
    now(),
    now(),
    '', '', '', ''
  );
end
$$;

create function pg_temp.as_visitor()
returns void
language plpgsql
set search_path = ''
as $$
begin
  perform set_config('request.jwt.claims', '{"role":"anon"}', true);
  perform set_config('request.jwt.claim.sub', '', true);
  execute 'set local role anon';
end
$$;

create function pg_temp.as_user(p_id uuid)
returns void
language plpgsql
set search_path = ''
as $$
begin
  perform set_config(
    'request.jwt.claims',
    json_build_object(
      'sub', p_id::text,
      'role', 'authenticated',
      'aud', 'authenticated',
      'app_metadata', json_build_object()
    )::text,
    true
  );
  perform set_config('request.jwt.claim.sub', p_id::text, true);
  execute 'set local role authenticated';
end
$$;

select pg_temp.add_auth_user(
  '15000000-0000-4000-8000-000000000001',
  'ana-search@example.com',
  'Ana_Search'
);
select pg_temp.add_auth_user(
  '15000000-0000-4000-8000-000000000002',
  'rui-search@example.com',
  'rui_search'
);

insert into public.breweries (
  id, display_name, original_name, aliases, country_id, status, submitted_by
)
select
  brewery.id,
  brewery.display_name,
  brewery.original_name,
  brewery.aliases,
  countries.id,
  brewery.status::public.submission_status,
  brewery.submitted_by
from (
  values
    (
      '21000000-0000-4000-8000-000000000001'::uuid,
      'North Pier Search',
      null,
      '{}'::text[],
      'verified',
      null::uuid
    ),
    (
      '21000000-0000-4000-8000-000000000002'::uuid,
      'Hill Farm Search',
      'Quinta Search',
      array['Farmhouse Alias'],
      'verified',
      null::uuid
    ),
    (
      '21000000-0000-4000-8000-000000000003'::uuid,
      'Žatecký House',
      'Zatecky Original',
      array['Hop Alias'],
      'verified',
      null::uuid
    ),
    (
      '21000000-0000-4000-8000-000000000004'::uuid,
      'Bock Search Brewery',
      null,
      '{}'::text[],
      'verified',
      null::uuid
    ),
    (
      '21000000-0000-4000-8000-000000000005'::uuid,
      'Ana Pending Search Brewery',
      null,
      '{}'::text[],
      'pending',
      '15000000-0000-4000-8000-000000000001'::uuid
    ),
    (
      '21000000-0000-4000-8000-000000000006'::uuid,
      'Rui Pending Search Brewery',
      null,
      '{}'::text[],
      'pending',
      '15000000-0000-4000-8000-000000000002'::uuid
    ),
    (
      '21000000-0000-4000-8000-000000000007'::uuid,
      'Ana Rejected Search Brewery',
      null,
      '{}'::text[],
      'rejected',
      '15000000-0000-4000-8000-000000000001'::uuid
    ),
    (
      '21000000-0000-4000-8000-000000000008'::uuid,
      'Percent_Brewery',
      null,
      '{}'::text[],
      'verified',
      null::uuid
    ),
    (
      '21000000-0000-4000-8000-000000000009'::uuid,
      'Page Search Brewery',
      null,
      '{}'::text[],
      'verified',
      null::uuid
    )
) as brewery(id, display_name, original_name, aliases, status, submitted_by)
cross join public.countries
where countries.code = 'PT';

insert into public.beers (
  id, display_name, original_name, aliases, brewery_id, family_id, country_id,
  abv, status, submitted_by
)
select
  beer.id,
  beer.display_name,
  beer.original_name,
  beer.aliases,
  beer.brewery_id,
  families.id,
  countries.id,
  5.0,
  beer.status::public.submission_status,
  beer.submitted_by
from (
  values
    (
      '35000000-0000-4000-8000-000000000001'::uuid,
      'Pier Search Pils',
      null,
      '{}'::text[],
      '21000000-0000-4000-8000-000000000001'::uuid,
      'verified',
      null::uuid
    ),
    (
      '35000000-0000-4000-8000-000000000002'::uuid,
      'Shared Search Saison',
      'Saison Commune Search',
      array['Farmhouse Beer Alias'],
      '21000000-0000-4000-8000-000000000002'::uuid,
      'verified',
      null::uuid
    ),
    (
      '35000000-0000-4000-8000-000000000003'::uuid,
      'Display Search Beer',
      'Žatecký Gus',
      array['Gus Alias'],
      '21000000-0000-4000-8000-000000000003'::uuid,
      'verified',
      null::uuid
    ),
    (
      '35000000-0000-4000-8000-000000000004'::uuid,
      'Bock Search Beer',
      null,
      '{}'::text[],
      '21000000-0000-4000-8000-000000000004'::uuid,
      'verified',
      null::uuid
    ),
    (
      '35000000-0000-4000-8000-000000000005'::uuid,
      'Exact Match',
      null,
      '{}'::text[],
      '21000000-0000-4000-8000-000000000001'::uuid,
      'verified',
      null::uuid
    ),
    (
      '35000000-0000-4000-8000-000000000006'::uuid,
      'Exact Match Extra',
      null,
      '{}'::text[],
      '21000000-0000-4000-8000-000000000001'::uuid,
      'verified',
      null::uuid
    ),
    (
      '35000000-0000-4000-8000-000000000007'::uuid,
      'Contains Exact Match',
      null,
      '{}'::text[],
      '21000000-0000-4000-8000-000000000001'::uuid,
      'verified',
      null::uuid
    ),
    (
      '35000000-0000-4000-8000-000000000008'::uuid,
      'Same Search Name',
      null,
      '{}'::text[],
      '21000000-0000-4000-8000-000000000001'::uuid,
      'verified',
      null::uuid
    ),
    (
      '35000000-0000-4000-8000-000000000009'::uuid,
      'Same Search Name',
      null,
      '{}'::text[],
      '21000000-0000-4000-8000-000000000001'::uuid,
      'verified',
      null::uuid
    ),
    (
      '35000000-0000-4000-8000-000000000010'::uuid,
      'Quote "Beer" 100%',
      null,
      '{}'::text[],
      '21000000-0000-4000-8000-000000000008'::uuid,
      'verified',
      null::uuid
    ),
    (
      '35000000-0000-4000-8000-000000000011'::uuid,
      'Ana Pending Search Beer',
      null,
      '{}'::text[],
      '21000000-0000-4000-8000-000000000001'::uuid,
      'pending',
      '15000000-0000-4000-8000-000000000001'::uuid
    ),
    (
      '35000000-0000-4000-8000-000000000012'::uuid,
      'Rui Pending Search Beer',
      null,
      '{}'::text[],
      '21000000-0000-4000-8000-000000000001'::uuid,
      'pending',
      '15000000-0000-4000-8000-000000000002'::uuid
    ),
    (
      '35000000-0000-4000-8000-000000000013'::uuid,
      'Ana Rejected Search Beer',
      null,
      '{}'::text[],
      '21000000-0000-4000-8000-000000000001'::uuid,
      'rejected',
      '15000000-0000-4000-8000-000000000001'::uuid
    ),
    (
      '35000000-0000-4000-8000-000000000014'::uuid,
      'Collaboration Only Beer',
      null,
      '{}'::text[],
      '21000000-0000-4000-8000-000000000001'::uuid,
      'verified',
      null::uuid
    )
) as beer(id, display_name, original_name, aliases, brewery_id, status, submitted_by)
cross join public.families
cross join public.countries
where families.name_en = 'Pale Lager'
  and countries.code = 'PT';

insert into public.beer_collaborators (beer_id, brewery_id)
values
  (
    '35000000-0000-4000-8000-000000000002',
    '21000000-0000-4000-8000-000000000001'
  ),
  (
    '35000000-0000-4000-8000-000000000014',
    '21000000-0000-4000-8000-000000000004'
  );

-- Extra verified beers so paging has more than one page of this search.
insert into public.beers (
  id, display_name, brewery_id, family_id, country_id, abv, status
)
select
  ('35000000-0000-4000-8000-' || lpad(n::text, 12, '0'))::uuid,
  -- Two share each name, so that a page can end between them.
  'Page Search Beer ' || lpad(((n + 1) / 2)::text, 2, '0'),
  '21000000-0000-4000-8000-000000000009'::uuid,
  families.id,
  countries.id,
  5.0,
  'verified'
from generate_series(15, 50) as n
cross join public.families
cross join public.countries
where families.name_en = 'Pale Lager'
  and countries.code = 'PT';

select pg_temp.as_visitor();

select bag_eq(
  $$
    select display_name
    from public.search_verified_beers(p_query => 'zatecky')
  $$,
  $$
    values
      ('Display Search Beer')
  $$,
  'R-CAT-32: a beer is found by part of its original name, ignoring case and accents'
);

select bag_eq(
  $$
    select display_name
    from public.search_verified_beers(p_query => 'gus alias')
  $$,
  $$
    values
      ('Display Search Beer')
  $$,
  'R-CAT-32: a beer is found by part of an alias'
);

select bag_eq(
  $$
    select display_name
    from public.search_verified_beers(p_query => 'pier search')
    where display_name = 'Pier Search Pils'
  $$,
  $$
    values
      ('Pier Search Pils')
  $$,
  'R-CAT-32: a beer is found by part of its display name'
);

select bag_eq(
  $$
    select display_name
    from public.search_verified_beers(p_query => 'north pier search')
    where display_name in ('Pier Search Pils', 'Shared Search Saison')
  $$,
  $$
    values
      ('Pier Search Pils'),
      ('Shared Search Saison')
  $$,
  'R-CAT-32: a beer is found by its brewery, including a collaborating brewery'
);

select bag_eq(
  $$
    select display_name
    from public.search_verified_beers(p_query => 'bock search brewery')
    where display_name = 'Collaboration Only Beer'
  $$,
  $$
    values
      ('Collaboration Only Beer')
  $$,
  'R-CAT-32: a beer is found by a collaborating brewery''s name'
);

select bag_eq(
  $$
    select display_name
    from public.search_verified_breweries(p_query => 'zatecky')
  $$,
  $$
    values
      ('Žatecký House')
  $$,
  'R-CAT-32: a brewery is found by part of its display name, ignoring accents'
);

select bag_eq(
  $$
    select display_name
    from public.search_verified_breweries(p_query => 'quinta search')
  $$,
  $$
    values
      ('Hill Farm Search')
  $$,
  'R-CAT-32: a brewery is found by part of its original name'
);

select bag_eq(
  $$
    select display_name
    from public.search_verified_breweries(p_query => 'farmhouse alias')
  $$,
  $$
    values
      ('Hill Farm Search')
  $$,
  'R-CAT-32: a brewery is found by part of an alias'
);

select bag_eq(
  $$
    select display_name
    from public.search_verified_beers(p_query => 'pending search')
  $$,
  $$
    select null::text
    where false
  $$,
  'R-CAT-33, R-CAT-14: a visitor receives only verified beers from search'
);

select bag_eq(
  $$
    select display_name
    from public.search_verified_breweries(p_query => 'pending search')
  $$,
  $$
    select null::text
    where false
  $$,
  'R-CAT-33, R-CAT-14: a visitor receives only verified breweries from search'
);

select is_empty(
  $$
    select id
    from public.beers
    where id in (
      '35000000-0000-4000-8000-000000000011',
      '35000000-0000-4000-8000-000000000012',
      '35000000-0000-4000-8000-000000000013'
    )
  $$,
  'R-CAT-15, R-CAT-16, NFR-01: a visitor is refused pending and rejected beers'
);

select is_empty(
  $$
    select id
    from public.breweries
    where id in (
      '21000000-0000-4000-8000-000000000005',
      '21000000-0000-4000-8000-000000000006',
      '21000000-0000-4000-8000-000000000007'
    )
  $$,
  'R-CAT-15, R-CAT-16, NFR-01: a visitor is refused pending and rejected breweries'
);

select is_empty(
  $$ select id from public.search_verified_beers(p_query => 'Ana Rejected Search Beer') $$,
  'R-CAT-16: a visitor never finds a rejected beer'
);

select is_empty(
  $$ select id from public.search_verified_breweries(p_query => 'Ana Rejected Search Brewery') $$,
  'R-CAT-16: a visitor never finds a rejected brewery'
);

reset role;
select pg_temp.as_user('15000000-0000-4000-8000-000000000001');

select is_empty(
  $$ select id from public.search_verified_beers(p_query => 'Ana Rejected Search Beer') $$,
  'R-CAT-16: a User never finds their own rejected beer'
);

select is_empty(
  $$ select id from public.search_verified_breweries(p_query => 'Ana Rejected Search Brewery') $$,
  'R-CAT-16: a User never finds their own rejected brewery'
);

select is(
  (
    select count(*)::integer
    from public.search_verified_beers(p_query => 'Ana Pending Search Beer')
  ),
  0,
  'R-CAT-33: a User''s own pending beer is not in search'
);

select is(
  (
    select count(*)::integer
    from public.search_verified_breweries(p_query => 'Ana Pending Search Brewery')
  ),
  0,
  'R-CAT-33: a User''s own pending brewery is not in search'
);

select is_empty(
  $$
    select id
    from public.beers
    where id = '35000000-0000-4000-8000-000000000012'
  $$,
  'R-CAT-15, R-CAT-16, NFR-01: a User is refused another person''s pending beer'
);

select results_eq(
  $$
    select display_name
    from public.search_verified_beers(p_query => 'exact match')
    where display_name in (
      'Exact Match',
      'Exact Match Extra',
      'Contains Exact Match'
    )
  $$,
  $$
    values
      ('Exact Match'),
      ('Exact Match Extra'),
      ('Contains Exact Match')
  $$,
  'R-CAT-38, R-CAT-55: the best match comes first; two with the same rank come by name, then ID'
);

select results_eq(
  $$
    select id
    from public.search_verified_beers(p_query => 'same search name')
  $$,
  $$
    values
      ('35000000-0000-4000-8000-000000000008'::uuid),
      ('35000000-0000-4000-8000-000000000009'::uuid)
  $$,
  'R-CAT-38: two beers with the same rank and name come by ID'
);

select is(
  (select public.count_matching_verified_beers(p_query => 'page search beer')),
  36::bigint,
  'R-CAT-53: the beer count is the number of matching verified beers'
);

select is(
  (select public.count_matching_verified_breweries(p_query => 'search')),
  4::bigint,
  'R-CAT-53: the brewery count is the number of matching verified breweries'
);

select is(
  (
    select beer_count
    from public.search_verified_breweries(p_query => 'north pier search')
  ),
  (
    select count(*)::integer
    from public.beers
    where brewery_id = '21000000-0000-4000-8000-000000000001'
      and status = 'verified'
  ),
  'R-CAT-56: a brewery''s number of beers leaves out collaborations'
);

select is(
  (
    select beer_count
    from public.search_verified_breweries(p_query => 'bock search brewery')
  ),
  1,
  'R-CAT-56: a collaboration is not counted among the brewery''s beers'
);

select bag_eq(
  $$
    select display_name
    from public.search_verified_beers(p_query => '100%')
  $$,
  $$
    values
      ('Quote "Beer" 100%')
  $$,
  'Text with % is searched as text'
);

select bag_eq(
  $$
    select display_name
    from public.search_verified_beers(p_query => 'Quote "Beer"')
  $$,
  $$
    values
      ('Quote "Beer" 100%')
  $$,
  'Text with quotes is searched as text'
);

select bag_eq(
  $$
    select display_name
    from public.search_verified_breweries(p_query => 'Percent_Brewery')
  $$,
  $$
    values
      ('Percent_Brewery')
  $$,
  'Text with _ is searched as text'
);

reset role;

create temporary table search_page_one as
select id, display_name, match_rank
from public.search_verified_beers(p_query => 'page search beer', p_limit => 3);

create temporary table search_page_two as
select listed.id, listed.display_name
from search_page_one as first_page
cross join lateral public.search_verified_beers(
  p_query => 'page search beer',
  p_after_rank => first_page.match_rank,
  p_after_name => first_page.display_name,
  p_after_id => first_page.id,
  p_limit => 3
) as listed
where first_page.id = (
  select id from search_page_one offset 2 limit 1
);

select is_empty(
  $$
    select id from search_page_one
    intersect
    select id from search_page_two
  $$,
  'Loading more doesn''t repeat a beer'
);

select results_eq(
  $$
    select id
    from public.search_verified_beers(p_query => 'page search beer', p_limit => 6)
  $$,
  $$
    select id from search_page_one
    union all
    select id from search_page_two
  $$,
  'Loading more doesn''t skip a beer, including when two share a name'
);

-- Four breweries in pairs that share a name, read in pages of 1.
insert into public.breweries (id, display_name, country_id, status)
select
  ('21000000-0000-4000-8000-' || lpad(n::text, 12, '0'))::uuid,
  'Paged House ' || (n / 2),
  countries.id,
  'verified'
from generate_series(20, 23) as n
cross join public.countries
where countries.code = 'PT';

create temporary table paged_breweries as
with recursive pages as (
  select 1 as page, first_page.*
  from public.search_verified_breweries(
    p_query => 'paged house',
    p_limit => 1
  ) as first_page
  union all
  select pages.page + 1, next_page.*
  from pages
  cross join lateral public.search_verified_breweries(
    p_query => 'paged house',
    p_after_rank => pages.match_rank,
    p_after_name => pages.display_name,
    p_after_id => pages.id,
    p_limit => 1
  ) as next_page
  where pages.page < 10
)
select page, id, display_name from pages;

select results_eq(
  $$ select id from paged_breweries order by page $$,
  $$
    values
      ('21000000-0000-4000-8000-000000000020'::uuid),
      ('21000000-0000-4000-8000-000000000021'::uuid),
      ('21000000-0000-4000-8000-000000000022'::uuid),
      ('21000000-0000-4000-8000-000000000023'::uuid)
  $$,
  'Loading more neither repeats nor skips a brewery, including when two share a name'
);

select is(
  (
    select count(distinct display_name)::integer
    from (
      select display_name from search_page_one where id = (
        select id from search_page_one offset 2 limit 1
      )
      union all
      (select display_name from search_page_two limit 1)
    ) as around_the_break
  ),
  1,
  'The page of beers ends between two that share a name'
);

select ok(
  (
    select prosecdef = false
    from pg_proc
    where proname = 'search_verified_beers'
  ),
  'search_verified_beers runs with the caller''s rights'
);

select pg_temp.as_visitor();

select lives_ok(
  $$ select public.search_verified_beers(p_query => 'pils') $$,
  'A visitor can call search_verified_beers'
);

select lives_ok(
  $$ select public.search_verified_breweries(p_query => 'pils') $$,
  'A visitor can call search_verified_breweries'
);

select * from finish();
rollback;
