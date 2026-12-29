-- Invented local data only.

-- The local Admin: admin@example.com, with the password "local-admin-only". Production has its own,
-- made by hand (ADR 0006). Auth can't read these text columns when they are null.
with new_admin as (
  insert into auth.users (
    instance_id, id, aud, role, email, encrypted_password, email_confirmed_at,
    raw_app_meta_data, raw_user_meta_data, created_at, updated_at,
    confirmation_token, recovery_token, email_change, email_change_token_new
  )
  values (
    '00000000-0000-0000-0000-000000000000',
    '00000000-0000-4000-8000-000000000001',
    'authenticated',
    'authenticated',
    'admin@example.com',
    extensions.crypt('local-admin-only', extensions.gen_salt('bf')),
    now(),
    '{"provider": "email", "providers": ["email"], "role": "admin"}',
    '{}',
    now(),
    now(),
    '', '', '', ''
  )
  returning id, email
)
insert into auth.identities (
  provider_id, user_id, provider, identity_data, last_sign_in_at, created_at, updated_at
)
select
  id::text, id, 'email',
  jsonb_build_object('sub', id::text, 'email', email, 'email_verified', true),
  now(), now(), now()
from new_admin;

-- Invented Catalog rows for development. Production starts without beers.
insert into public.breweries (
  id, display_name, country_id, city, website, description_en, description_pt, status
)
select
  brewery.id,
  brewery.display_name,
  countries.id,
  brewery.city,
  brewery.website,
  brewery.description_en,
  brewery.description_pt,
  'verified'
from (
  values
    (
      '20000000-0000-4000-8000-000000000001'::uuid,
      'North Pier Brewing',
      'PT',
      'Porto',
      'https://north-pier.example',
      'A harbour brewery that makes pale lagers.',
      'Uma cervejeira do porto que faz lagers claras.'
    ),
    (
      '20000000-0000-4000-8000-000000000002'::uuid,
      'Hill Farmhouse',
      'BE',
      'Namur',
      'https://hill-farmhouse.example',
      'A farmhouse that brews saisons with neighbours.',
      null
    ),
    (
      '20000000-0000-4000-8000-000000000003'::uuid,
      'Zero Line',
      'DE',
      'Hamburg',
      null,
      null,
      'Cervejas sem álcool.'
    )
) as brewery(id, display_name, country_code, city, website, description_en, description_pt)
join public.countries on countries.code = brewery.country_code;

insert into public.beers (
  id, display_name, original_name, brewery_id, family_id, style_id, country_id,
  abv, ibu, description_en, description_pt, status
)
select
  beer.id,
  beer.display_name,
  beer.original_name,
  beer.brewery_id,
  families.id,
  styles.id,
  countries.id,
  beer.abv,
  beer.ibu,
  beer.description_en,
  beer.description_pt,
  'verified'
from (
  values
    (
      '30000000-0000-4000-8000-000000000001'::uuid,
      'Pier Pils',
      null,
      '20000000-0000-4000-8000-000000000001'::uuid,
      'Pale Lager',
      'Pilsner',
      'PT',
      5.2,
      32,
      'A dry pilsner with a firm bitterness.',
      'Uma pilsner seca, com amargor firme.'
    ),
    (
      '30000000-0000-4000-8000-000000000002'::uuid,
      'Harbour Lager',
      null,
      '20000000-0000-4000-8000-000000000001'::uuid,
      'Pale Lager',
      null,
      'PT',
      4.8,
      null,
      null,
      null
    ),
    (
      '30000000-0000-4000-8000-000000000003'::uuid,
      'Shared Saison',
      'Saison Commune',
      '20000000-0000-4000-8000-000000000002'::uuid,
      'Belgian Ale',
      'Saison',
      'BE',
      6.1,
      24,
      'Brewed together by two farmhouses.',
      null
    ),
    (
      '30000000-0000-4000-8000-000000000004'::uuid,
      'Clear Morning',
      null,
      '20000000-0000-4000-8000-000000000003'::uuid,
      'Pale Lager',
      'Helles',
      'DE',
      0,
      18,
      null,
      'Uma helles sem álcool, leve e maltada.'
    ),
    (
      '30000000-0000-4000-8000-000000000005'::uuid,
      'The Very Long Invented Beer Name Used Only To Fill Space On Cards',
      null,
      '20000000-0000-4000-8000-000000000001'::uuid,
      'Stout',
      'Dry Stout',
      'IE',
      4.2,
      40,
      'A stout whose name is long on purpose.',
      null
    )
) as beer(
  id, display_name, original_name, brewery_id, family_en, style_en, country_code,
  abv, ibu, description_en, description_pt
)
join public.families on families.name_en = beer.family_en
left join public.styles on styles.name_en = beer.style_en
join public.countries on countries.code = beer.country_code;

-- R-CAT-06: search may use this alias; the beer page never shows it.
update public.beers
set aliases = array['Farmhouse Twin']
where id = '30000000-0000-4000-8000-000000000003';

-- Hidden from the beer page: pending and rejected beers answer as missing.
insert into public.beers (
  id, display_name, brewery_id, family_id, style_id, country_id, abv, status
)
select
  beer.id,
  beer.display_name,
  verified.brewery_id,
  verified.family_id,
  verified.style_id,
  verified.country_id,
  5,
  beer.status::public.submission_status
from (
  values
    (
      '30000000-0000-4000-8000-000000000006'::uuid,
      'Pending Seed Beer',
      'pending'
    ),
    (
      '30000000-0000-4000-8000-000000000007'::uuid,
      'Rejected Seed Beer',
      'rejected'
    )
) as beer(id, display_name, status)
cross join public.beers as verified
where verified.id = '30000000-0000-4000-8000-000000000001';

insert into public.beer_collaborators (beer_id, brewery_id)
values (
  '30000000-0000-4000-8000-000000000003',
  '20000000-0000-4000-8000-000000000001'
);

insert into public.beer_vessels (beer_id, vessel_id)
select beer.id, vessels.id
from (
  values
    ('30000000-0000-4000-8000-000000000001'::uuid, 'Bottle'),
    ('30000000-0000-4000-8000-000000000001'::uuid, 'Draft'),
    ('30000000-0000-4000-8000-000000000002'::uuid, 'Can'),
    ('30000000-0000-4000-8000-000000000003'::uuid, 'Bottle'),
    ('30000000-0000-4000-8000-000000000004'::uuid, 'Can'),
    ('30000000-0000-4000-8000-000000000005'::uuid, 'Bottle')
) as beer(id, vessel_en)
join public.vessels on vessels.name_en = beer.vessel_en;

insert into public.beer_property_tags (beer_id, tag_id)
select '30000000-0000-4000-8000-000000000005', tags.id
from public.tags
where tags.name_en = 'Unfiltered';

