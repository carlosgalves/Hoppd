-- Home lists verified beers by name, in pages (R-CAT-14, R-CAT-33, R-CAT-38).

begin;
select plan(16);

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
  '14000000-0000-4000-8000-000000000001',
  'ana-listing@example.com',
  'Ana_Listing'
);
select pg_temp.add_auth_user(
  '14000000-0000-4000-8000-000000000002',
  'rui-listing@example.com',
  'rui_listing'
);

insert into public.breweries (id, display_name, country_id, status)
select '24000000-0000-4000-8000-000000000001', 'Invented Listing Brewery', countries.id, 'verified'
from public.countries
where countries.code = 'PT';

insert into public.beers (
  id, display_name, brewery_id, family_id, country_id, abv, status, submitted_by
)
select
  beer.id,
  beer.display_name,
  '24000000-0000-4000-8000-000000000001'::uuid,
  families.id,
  countries.id,
  5.0,
  beer.status::public.submission_status,
  beer.submitted_by
from (
  values
    (
      '34000000-0000-4000-8000-000000000001'::uuid,
      'Álamo Listing',
      'verified',
      null::uuid
    ),
    (
      '34000000-0000-4000-8000-000000000002'::uuid,
      'alpha listing',
      'verified',
      null::uuid
    ),
    (
      '34000000-0000-4000-8000-000000000003'::uuid,
      'Zebra Listing',
      'verified',
      null::uuid
    ),
    (
      '34000000-0000-4000-8000-000000000004'::uuid,
      'Same Listing Name',
      'verified',
      null::uuid
    ),
    (
      '34000000-0000-4000-8000-000000000005'::uuid,
      'Same Listing Name',
      'verified',
      null::uuid
    ),
    (
      '34000000-0000-4000-8000-000000000006'::uuid,
      'Ana Pending Listing',
      'pending',
      '14000000-0000-4000-8000-000000000001'::uuid
    ),
    (
      '34000000-0000-4000-8000-000000000007'::uuid,
      'Ana Rejected Listing',
      'rejected',
      '14000000-0000-4000-8000-000000000001'::uuid
    ),
    (
      '34000000-0000-4000-8000-000000000008'::uuid,
      'Rui Pending Listing',
      'pending',
      '14000000-0000-4000-8000-000000000002'::uuid
    )
) as beer(id, display_name, status, submitted_by)
cross join public.families
cross join public.countries
where families.name_en = 'Pale Lager'
  and countries.code = 'PT';

select pg_temp.as_visitor();

select bag_eq(
  $$
    select display_name
    from public.list_verified_beers()
    where display_name in (
      'Álamo Listing',
      'alpha listing',
      'Zebra Listing',
      'Same Listing Name',
      'Ana Pending Listing',
      'Ana Rejected Listing',
      'Rui Pending Listing'
    )
  $$,
  $$
    values
      ('Álamo Listing'),
      ('alpha listing'),
      ('Zebra Listing'),
      ('Same Listing Name'),
      ('Same Listing Name')
  $$,
  'R-CAT-33, R-CAT-14: a visitor receives only verified beers'
);

select is_empty(
  $$
    select id
    from public.beers
    where id in (
      '34000000-0000-4000-8000-000000000006',
      '34000000-0000-4000-8000-000000000007',
      '34000000-0000-4000-8000-000000000008'
    )
  $$,
  'R-CAT-15, R-CAT-16, NFR-01: a visitor is refused pending and rejected beers'
);

reset role;
select pg_temp.as_user('14000000-0000-4000-8000-000000000001');

select bag_eq(
  $$
    select display_name
    from public.list_verified_beers()
    where display_name in (
      'Álamo Listing',
      'alpha listing',
      'Zebra Listing',
      'Same Listing Name',
      'Ana Pending Listing',
      'Ana Rejected Listing',
      'Rui Pending Listing'
    )
  $$,
  $$
    values
      ('Álamo Listing'),
      ('alpha listing'),
      ('Zebra Listing'),
      ('Same Listing Name'),
      ('Same Listing Name')
  $$,
  'R-CAT-33, R-CAT-14: a User with a pending beer of their own still receives only verified beers'
);

select is_empty(
  $$
    select id
    from public.beers
    where id = '34000000-0000-4000-8000-000000000008'
  $$,
  'R-CAT-15, R-CAT-16, NFR-01: a User is refused another person''s pending beer'
);

select results_eq(
  $$
    select display_name
    from public.list_verified_beers()
    where display_name in ('Álamo Listing', 'alpha listing', 'Zebra Listing')
  $$,
  $$
    values
      ('Álamo Listing'),
      ('alpha listing'),
      ('Zebra Listing')
  $$,
  'R-CAT-38: without search text beers come by name, ignoring case and accents'
);

select results_eq(
  $$
    select id
    from public.list_verified_beers()
    where display_name = 'Same Listing Name'
  $$,
  $$
    values
      ('34000000-0000-4000-8000-000000000004'::uuid),
      ('34000000-0000-4000-8000-000000000005'::uuid)
  $$,
  'R-CAT-38: two beers with the same name have a stable order by ID'
);

reset role;

create temporary table listing_page_one as
select id, display_name
from public.list_verified_beers(p_limit => 3);

create temporary table listing_page_two as
select listed.id, listed.display_name
from listing_page_one as first_page
cross join lateral public.list_verified_beers(
  p_after_name => first_page.display_name,
  p_after_id => first_page.id,
  p_limit => 3
) as listed
where first_page.id = (
  select id from listing_page_one offset 2 limit 1
);

select is_empty(
  $$
    select id from listing_page_one
    intersect
    select id from listing_page_two
  $$,
  'Loading more neither repeats a beer'
);

select results_eq(
  $$
    select id
    from public.list_verified_beers(p_limit => 6)
  $$,
  $$
    select id from listing_page_one
    union all
    select id from listing_page_two
  $$,
  'Loading more neither skips a beer, including when two beers share a name'
);

select pg_temp.as_visitor();

select is(
  (select public.count_verified_beers()),
  (select count(*)::bigint from public.beers where status = 'verified'),
  'The total count is the number of verified beers'
);

select is(
  (
    select count(*)::integer
    from public.list_verified_beers()
    where display_name like '%Pending%'
       or display_name like '%Rejected%'
  ),
  0,
  'R-CAT-15, R-CAT-16: pending and rejected beers are not in the Home list'
);

reset role;
select pg_temp.as_user('14000000-0000-4000-8000-000000000001');

select is(
  (
    select count(*)::integer
    from public.list_verified_beers()
    where id = '34000000-0000-4000-8000-000000000006'
  ),
  0,
  'R-CAT-33: a User''s own pending beer is not in the Home list'
);

select is(
  (select public.count_verified_beers()),
  (select count(*)::bigint from public.beers where status = 'verified'),
  'A User''s total count leaves out their own pending beer'
);

reset role;

select ok(
  (
    select prosecdef = false
    from pg_proc
    where proname = 'list_verified_beers'
  ),
  'list_verified_beers runs with the caller''s rights'
);

select ok(
  (
    select prosecdef = false
    from pg_proc
    where proname = 'count_verified_beers'
  ),
  'count_verified_beers runs with the caller''s rights'
);

select pg_temp.as_visitor();

select lives_ok(
  $$ select public.list_verified_beers() $$,
  'A visitor can call list_verified_beers'
);

select lives_ok(
  $$ select public.count_verified_beers() $$,
  'A visitor can call count_verified_beers'
);

select * from finish();
rollback;
