-- Who may read Catalog rows, hidden columns, and that apps cannot write.

begin;
select plan(25);

create function pg_temp.add_auth_user(
  p_id uuid,
  p_email text,
  p_username text,
  p_role text default null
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
    case
      when p_role is null then '{"provider": "email", "providers": ["email"]}'::jsonb
      else jsonb_build_object('provider', 'email', 'providers', jsonb_build_array('email'), 'role', p_role)
    end,
    case
      when p_role = 'admin' then '{}'::jsonb
      else jsonb_build_object('username', p_username, 'is_adult', true)
    end,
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

create function pg_temp.as_user(p_id uuid, p_admin boolean default false)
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
      'app_metadata', case
        when p_admin then json_build_object('role', 'admin')
        else json_build_object()
      end
    )::text,
    true
  );
  perform set_config('request.jwt.claim.sub', p_id::text, true);
  execute 'set local role authenticated';
end
$$;

select pg_temp.add_auth_user(
  '13000000-0000-4000-8000-000000000001',
  'ana-catalog@example.com',
  'Ana_Catalog'
);
select pg_temp.add_auth_user(
  '13000000-0000-4000-8000-000000000002',
  'rui-catalog@example.com',
  'rui_catalog'
);
select pg_temp.add_auth_user(
  '13000000-0000-4000-8000-000000000099',
  'admin-catalog@example.com',
  'unused_admin',
  'admin'
);

insert into public.breweries (
  id, display_name, country_id, status, submitted_by
)
select
  brewery.id,
  brewery.display_name,
  countries.id,
  brewery.status::public.submission_status,
  brewery.submitted_by
from (
  values
    ('23000000-0000-4000-8000-000000000001'::uuid, 'Public Brewery', 'verified', null::uuid),
    ('23000000-0000-4000-8000-000000000002'::uuid, 'Ana Pending Brewery', 'pending', '13000000-0000-4000-8000-000000000001'::uuid),
    ('23000000-0000-4000-8000-000000000003'::uuid, 'Ana Rejected Brewery', 'rejected', '13000000-0000-4000-8000-000000000001'::uuid)
) as brewery(id, display_name, status, submitted_by)
cross join public.countries
where countries.code = 'PT';

insert into public.beers (
  id, display_name, brewery_id, family_id, country_id, abv, status, submitted_by
)
select
  beer.id,
  beer.display_name,
  beer.brewery_id,
  families.id,
  countries.id,
  5.0,
  beer.status::public.submission_status,
  beer.submitted_by
from (
  values
    (
      '33000000-0000-4000-8000-000000000001'::uuid,
      'Public Beer',
      '23000000-0000-4000-8000-000000000001'::uuid,
      'verified',
      null::uuid
    ),
    (
      '33000000-0000-4000-8000-000000000002'::uuid,
      'Ana Pending Beer',
      '23000000-0000-4000-8000-000000000001'::uuid,
      'pending',
      '13000000-0000-4000-8000-000000000001'::uuid
    ),
    (
      '33000000-0000-4000-8000-000000000003'::uuid,
      'Ana Rejected Beer',
      '23000000-0000-4000-8000-000000000001'::uuid,
      'rejected',
      '13000000-0000-4000-8000-000000000001'::uuid
    )
) as beer(id, display_name, brewery_id, status, submitted_by)
cross join public.families
cross join public.countries
where families.name_en = 'Pale Lager'
  and countries.code = 'PT';

insert into public.beer_vessels (beer_id, vessel_id)
select beer.id, vessels.id
from (
  values
    ('33000000-0000-4000-8000-000000000001'::uuid),
    ('33000000-0000-4000-8000-000000000002'::uuid)
) as beer(id)
cross join public.vessels
where vessels.name_en = 'Bottle';

insert into public.beer_property_tags (beer_id, tag_id)
select '33000000-0000-4000-8000-000000000002', id
from public.tags
where name_en = 'Smoked';

insert into public.beer_collaborators (beer_id, brewery_id)
values (
  '33000000-0000-4000-8000-000000000002',
  '23000000-0000-4000-8000-000000000002'
);

insert into public.barcodes (id, number, beer_id, status, linked_by)
values
  (
    '43000000-0000-4000-8000-000000000001',
    '11111111',
    '33000000-0000-4000-8000-000000000001',
    'approved',
    '13000000-0000-4000-8000-000000000001'
  ),
  (
    '43000000-0000-4000-8000-000000000002',
    '22222222',
    '33000000-0000-4000-8000-000000000001',
    'pending',
    '13000000-0000-4000-8000-000000000001'
  );

select pg_temp.as_visitor();

select ok(
  exists (select 1 from public.beers where id = '33000000-0000-4000-8000-000000000001'),
  'R-CAT-14: a visitor reads verified beers'
);

select ok(
  exists (select 1 from public.breweries where id = '23000000-0000-4000-8000-000000000001'),
  'R-CAT-14: a visitor reads verified breweries'
);

select is_empty(
  $$ select id from public.beers where display_name = 'Ana Pending Beer' $$,
  'R-CAT-15: a visitor cannot read a pending beer'
);

select is_empty(
  $$ select id from public.beers where display_name = 'Ana Rejected Beer' $$,
  'R-CAT-16: a visitor cannot read a rejected beer'
);

select is_empty(
  $$ select id from public.breweries where display_name like 'Ana %' $$,
  'R-CAT-15, R-CAT-16: a visitor cannot read pending or rejected breweries'
);

select is_empty(
  $$ select beer_id from public.beer_vessels where beer_id = '33000000-0000-4000-8000-000000000002' $$,
  'R-CAT-15: a visitor cannot read vessels of a pending beer'
);

select is_empty(
  $$ select beer_id from public.beer_property_tags where beer_id = '33000000-0000-4000-8000-000000000002' $$,
  'R-CAT-15: a visitor cannot read tags of a pending beer'
);

select is_empty(
  $$ select beer_id from public.beer_collaborators where beer_id = '33000000-0000-4000-8000-000000000002' $$,
  'R-CAT-15: a visitor cannot read collaborators of a pending beer'
);

select throws_ok(
  $$ select submitted_by from public.beers $$,
  '42501',
  null,
  'R-CAT-15: a visitor cannot read who submitted a beer'
);

select throws_ok(
  $$ select submitted_by from public.breweries $$,
  '42501',
  null,
  'R-CAT-15: a visitor cannot read who submitted a brewery'
);

select throws_ok(
  $$ select linked_by from public.barcodes $$,
  '42501',
  null,
  'R-CAT-15: a visitor cannot read who linked a barcode'
);

select results_eq(
  $$ select number from public.barcodes where number = '11111111' $$,
  $$ values ('11111111') $$,
  'R-CAT-29: a visitor reads an approved barcode'
);

select is_empty(
  $$ select number from public.barcodes where number = '22222222' $$,
  'R-CAT-29: a visitor cannot read a pending barcode link'
);

select throws_ok(
  $$ insert into public.families (name_en) values ('Hacked') $$,
  '42501',
  null,
  'NFR-01: a visitor cannot add a family'
);

reset role;
select pg_temp.as_user('13000000-0000-4000-8000-000000000002');

select is_empty(
  $$ select id from public.beers where display_name = 'Ana Pending Beer' $$,
  'R-CAT-15: another User cannot read a pending beer'
);

select throws_ok(
  $$ update public.beers set display_name = 'Stolen' where display_name = 'Public Beer' $$,
  '42501',
  null,
  'NFR-01: a User cannot change a beer'
);

select throws_ok(
  $$ delete from public.breweries where display_name = 'Public Brewery' $$,
  '42501',
  null,
  'NFR-01: a User cannot delete a brewery'
);

reset role;
select pg_temp.as_user('13000000-0000-4000-8000-000000000001');

select results_eq(
  $$
    select display_name from public.beers
    where display_name in ('Ana Pending Beer', 'Ana Rejected Beer')
    order by display_name
  $$,
  $$ values ('Ana Pending Beer'), ('Ana Rejected Beer') $$,
  'R-CAT-15, R-CAT-16: the submitter reads their pending and rejected beers'
);

select results_eq(
  $$ select beer_id from public.beer_vessels where beer_id = '33000000-0000-4000-8000-000000000002' $$,
  $$ values ('33000000-0000-4000-8000-000000000002'::uuid) $$,
  'R-CAT-15: the submitter reads vessels of their pending beer'
);

select results_eq(
  $$ select number from public.barcodes where number = '22222222' $$,
  $$ values ('22222222') $$,
  'R-CAT-29: who linked a pending barcode reads it'
);

select throws_ok(
  $$ select submitted_by from public.beers where id = '33000000-0000-4000-8000-000000000002' $$,
  '42501',
  null,
  'R-CAT-15: the submitter still cannot read submitted_by'
);

reset role;
select pg_temp.as_user('13000000-0000-4000-8000-000000000099', true);

select results_eq(
  $$
    select display_name from public.beers
    where display_name in ('Ana Pending Beer', 'Ana Rejected Beer')
    order by display_name
  $$,
  $$ values ('Ana Pending Beer'), ('Ana Rejected Beer') $$,
  'R-CAT-15, R-CAT-16: an Admin reads pending and rejected beers'
);

select results_eq(
  $$ select number from public.barcodes where number = '22222222' $$,
  $$ values ('22222222') $$,
  'R-CAT-29: an Admin reads a pending barcode link'
);

select throws_ok(
  $$ insert into public.beers (
       display_name, brewery_id, family_id, country_id, abv, status
     ) values (
       'Admin Write',
       '23000000-0000-4000-8000-000000000001',
       (select id from public.families where name_en = 'Pale Lager'),
       (select id from public.countries where code = 'PT'),
       5.0,
       'verified'
     ) $$,
  '42501',
  null,
  'NFR-01: an Admin cannot write a beer through the API role'
);

select throws_ok(
  $$ select submitted_by from public.beers $$,
  '42501',
  null,
  'R-CAT-15: an Admin cannot read submitted_by through the table'
);

reset role;

select * from finish();
rollback;
