-- Barcode uniqueness and pending links.

begin;
select plan(8);

insert into public.breweries (id, display_name, country_id, status)
select
  '22000000-0000-4000-8000-000000000001',
  'Barcode Brewery',
  id,
  'verified'
from public.countries
where code = 'PT';

insert into public.beers (
  id, display_name, brewery_id, family_id, country_id, abv, status
)
select
  beer.id,
  beer.display_name,
  '22000000-0000-4000-8000-000000000001',
  families.id,
  countries.id,
  5.0,
  'verified'
from (
  values
    ('32000000-0000-4000-8000-000000000001'::uuid, 'First Beer'),
    ('32000000-0000-4000-8000-000000000002'::uuid, 'Second Beer')
) as beer(id, display_name)
cross join public.families
cross join public.countries
where families.name_en = 'Pale Lager'
  and countries.code = 'PT';

create function pg_temp.add_auth_user(p_id uuid, p_email text, p_username text)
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
    '{"provider": "email", "providers": ["email"]}',
    jsonb_build_object('username', p_username, 'is_adult', true),
    now(),
    now(),
    '', '', '', ''
  );
end
$$;

select pg_temp.add_auth_user(
  '12000000-0000-4000-8000-000000000001',
  'ana-barcode@example.com',
  'Ana_Code'
);
select pg_temp.add_auth_user(
  '12000000-0000-4000-8000-000000000002',
  'rui-barcode@example.com',
  'rui_code'
);

insert into public.barcodes (number, beer_id, status)
values ('1234567890123', '32000000-0000-4000-8000-000000000001', 'approved');

select throws_ok(
  $$
    insert into public.barcodes (number, beer_id, status)
    values ('1234567890123', '32000000-0000-4000-8000-000000000002', 'approved')
  $$,
  '23505',
  null,
  'R-CAT-27: an approved barcode leads to one beer only'
);

insert into public.barcodes (number, beer_id, status, linked_by)
values
  ('12345678', '32000000-0000-4000-8000-000000000001', 'pending', '12000000-0000-4000-8000-000000000001'),
  ('12345678', '32000000-0000-4000-8000-000000000002', 'pending', '12000000-0000-4000-8000-000000000002');

select is(
  (select count(*)::integer from public.barcodes where number = '12345678' and status = 'pending'),
  2,
  'R-CAT-27: two Users can each have a pending link for the same number'
);

select throws_ok(
  $$
    insert into public.barcodes (number, beer_id, status, linked_by)
    values (
      '12345678',
      '32000000-0000-4000-8000-000000000002',
      'pending',
      '12000000-0000-4000-8000-000000000001'
    )
  $$,
  '23505',
  null,
  'R-CAT-27: one User cannot have two pending links for the same number'
);

select lives_ok(
  $$
    insert into public.barcodes (number, beer_id, status)
    values ('123456789012', '32000000-0000-4000-8000-000000000001', 'approved')
  $$,
  'a 12-digit barcode is accepted'
);

select throws_ok(
  $$
    insert into public.barcodes (number, beer_id, status)
    values ('1234567', '32000000-0000-4000-8000-000000000001', 'approved')
  $$,
  '23514',
  null,
  'a barcode that is not 8, 12 or 13 digits is refused'
);

select throws_ok(
  $$
    insert into public.barcodes (number, beer_id, status)
    values ('1234567A', '32000000-0000-4000-8000-000000000001', 'approved')
  $$,
  '23514',
  null,
  'a barcode with a letter is refused'
);

select lives_ok(
  $$
    insert into public.barcodes (number, beer_id, status)
    values ('87654321', '32000000-0000-4000-8000-000000000002', 'approved')
  $$,
  'R-CAT-28: EAN-8, UPC-A and EAN-13 lengths are accepted'
);

select is(
  (select beer_id from public.barcodes where number = '1234567890123'),
  '32000000-0000-4000-8000-000000000001'::uuid,
  'R-CAT-27: the approved barcode still leads to the first beer'
);

select * from finish();
rollback;
