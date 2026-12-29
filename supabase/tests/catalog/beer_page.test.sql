-- A beer's page reads one verified beer, with collaborators, vessels and tags
-- (R-CAT-14, R-CAT-15, R-CAT-16, NFR-01).

begin;
select plan(13);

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
  'ana-beer-page@example.com',
  'Ana_BeerPage'
);
select pg_temp.add_auth_user(
  '15000000-0000-4000-8000-000000000002',
  'rui-beer-page@example.com',
  'rui_beer_page'
);

insert into public.breweries (
  id, display_name, country_id, status, submitted_by
)
select
  brewery.id,
  brewery.display_name,
  countries.id,
  'verified',
  null
from (
  values
    ('25000000-0000-4000-8000-000000000001'::uuid, 'Page Main Brewery'),
    ('25000000-0000-4000-8000-000000000002'::uuid, 'Page Collaborator')
) as brewery(id, display_name)
cross join public.countries
where countries.code = 'PT';

insert into public.beers (
  id, display_name, original_name, brewery_id, family_id, style_id, country_id,
  abv, ibu, description_en, description_pt, status, submitted_by
)
select
  beer.id,
  beer.display_name,
  beer.original_name,
  '25000000-0000-4000-8000-000000000001'::uuid,
  families.id,
  styles.id,
  countries.id,
  beer.abv,
  beer.ibu,
  beer.description_en,
  beer.description_pt,
  beer.status::public.submission_status,
  beer.submitted_by
from (
  values
    (
      '35000000-0000-4000-8000-000000000001'::uuid,
      'Page Collaboration',
      'Página Colaboração',
      'verified',
      null::uuid,
      5.5,
      20::numeric,
      'English page description.',
      'Descrição portuguesa.'
    ),
    (
      '35000000-0000-4000-8000-000000000002'::uuid,
      'Ana Pending Page',
      null,
      'pending',
      '15000000-0000-4000-8000-000000000001'::uuid,
      5.0,
      null,
      null,
      null
    ),
    (
      '35000000-0000-4000-8000-000000000003'::uuid,
      'Ana Rejected Page',
      null,
      'rejected',
      '15000000-0000-4000-8000-000000000001'::uuid,
      5.0,
      null,
      null,
      null
    ),
    (
      '35000000-0000-4000-8000-000000000004'::uuid,
      'Rui Pending Page',
      null,
      'pending',
      '15000000-0000-4000-8000-000000000002'::uuid,
      5.0,
      null,
      null,
      null
    )
) as beer(
  id, display_name, original_name, status, submitted_by, abv, ibu,
  description_en, description_pt
)
cross join public.families
cross join public.countries
left join public.styles on styles.name_en = 'Pilsner'
where families.name_en = 'Pale Lager'
  and countries.code = 'PT';

insert into public.beer_collaborators (beer_id, brewery_id)
values (
  '35000000-0000-4000-8000-000000000001',
  '25000000-0000-4000-8000-000000000002'
);

insert into public.beer_vessels (beer_id, vessel_id)
select '35000000-0000-4000-8000-000000000001', vessels.id
from public.vessels
where vessels.name_en = 'Bottle';

insert into public.beer_property_tags (beer_id, tag_id)
select '35000000-0000-4000-8000-000000000001', tags.id
from public.tags
where tags.name_en = 'Unfiltered';

select pg_temp.as_visitor();

select results_eq(
  $$
    select display_name, original_name, brewery_name
    from public.get_verified_beer('35000000-0000-4000-8000-000000000001')
  $$,
  $$ values ('Page Collaboration', 'Página Colaboração', 'Page Main Brewery') $$,
  'R-CAT-14: a visitor reads a verified beer'
);

select results_eq(
  $$
    select collaborators -> 0 ->> 'display_name'
    from public.get_verified_beer('35000000-0000-4000-8000-000000000001')
  $$,
  $$ values ('Page Collaborator') $$,
  'R-CAT-14: a visitor reads a verified beer''s collaborators'
);

select results_eq(
  $$
    select vessels -> 0 ->> 'name_en', property_tags -> 0 ->> 'name_en'
    from public.get_verified_beer('35000000-0000-4000-8000-000000000001')
  $$,
  $$ values ('Bottle', 'Unfiltered') $$,
  'R-CAT-14: a visitor reads a verified beer''s vessels and property tags'
);

select is_empty(
  $$ select id from public.get_verified_beer('35000000-0000-4000-8000-000000000002') $$,
  'R-CAT-15, NFR-01: a pending beer answers as if it didn''t exist to a visitor'
);

select is_empty(
  $$ select id from public.get_verified_beer('35000000-0000-4000-8000-000000000003') $$,
  'R-CAT-16, NFR-01: a rejected beer answers as if it didn''t exist to a visitor'
);

select is_empty(
  $$ select id from public.get_verified_beer('35000000-0000-4000-8000-000000009999') $$,
  'A missing beer returns nothing'
);

reset role;
select pg_temp.as_user('15000000-0000-4000-8000-000000000001');

select results_eq(
  $$
    select display_name
    from public.get_verified_beer('35000000-0000-4000-8000-000000000001')
  $$,
  $$ values ('Page Collaboration') $$,
  'R-CAT-14: a User reads a verified beer'
);

select is_empty(
  $$ select id from public.get_verified_beer('35000000-0000-4000-8000-000000000002') $$,
  'The page''s read of a verified beer returns nothing for a pending one, even to its submitter'
);

select is_empty(
  $$ select id from public.get_verified_beer('35000000-0000-4000-8000-000000000003') $$,
  'The page''s read returns nothing for a rejected beer, even to its submitter'
);

select is_empty(
  $$ select id from public.get_verified_beer('35000000-0000-4000-8000-000000000004') $$,
  'R-CAT-15, NFR-01: a pending beer of someone else answers as if it didn''t exist to another User'
);

reset role;
select pg_temp.as_user('15000000-0000-4000-8000-000000000002');

select is_empty(
  $$ select id from public.get_verified_beer('35000000-0000-4000-8000-000000000002') $$,
  'R-CAT-15, R-CAT-16, NFR-01: another User does not receive a pending beer'
);

reset role;

select ok(
  (
    select prosecdef = false
    from pg_proc
    where proname = 'get_verified_beer'
  ),
  'get_verified_beer runs with the caller''s rights'
);

select pg_temp.as_visitor();

select lives_ok(
  $$ select public.get_verified_beer('35000000-0000-4000-8000-000000000001') $$,
  'A visitor can call get_verified_beer'
);

select * from finish();
rollback;
