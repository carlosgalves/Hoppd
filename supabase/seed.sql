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

-- Five invented Users, all with the password "local-user-only". The README says what each
-- is for. The trigger users_create_profile gives them a profile, details and settings.
with new_users as (
  insert into auth.users (
    instance_id, id, aud, role, email, encrypted_password, email_confirmed_at,
    raw_app_meta_data, raw_user_meta_data, created_at, updated_at,
    confirmation_token, recovery_token, email_change, email_change_token_new
  )
  select
    '00000000-0000-0000-0000-000000000000',
    new_user.id,
    'authenticated',
    'authenticated',
    new_user.email,
    extensions.crypt('local-user-only', extensions.gen_salt('bf')),
    new_user.signed_up_at,
    '{"provider": "email", "providers": ["email"], "created_by": "sign_up"}',
    jsonb_build_object('username', new_user.username, 'is_adult', true),
    new_user.signed_up_at,
    new_user.signed_up_at,
    '', '', '', ''
  from (
    values
      ('40000000-0000-4000-8000-000000000001'::uuid, 'ana-local@example.com', 'Ana_Local', '2026-09-01 18:00+00'::timestamptz),
      ('40000000-0000-4000-8000-000000000002'::uuid, 'rui-local@example.com', 'rui.local', '2026-09-03 19:30+00'::timestamptz),
      ('40000000-0000-4000-8000-000000000003'::uuid, 'marta-local@example.com', 'Marta_Local', '2026-09-10 20:15+00'::timestamptz),
      -- The widest letter, as many times as R-ACC-05 allows.
      ('40000000-0000-4000-8000-000000000004'::uuid, 'long-local@example.com', repeat('W', 20), '2026-09-12 17:45+00'::timestamptz),
      ('40000000-0000-4000-8000-000000000005'::uuid, 'nuno-local@example.com', 'Nuno_Local', '2026-12-01 21:00+00'::timestamptz)
  ) as new_user(id, email, username, signed_up_at)
  returning id, email, created_at
)
insert into auth.identities (
  provider_id, user_id, provider, identity_data, last_sign_in_at, created_at, updated_at
)
select
  id::text, id, 'email',
  jsonb_build_object('sub', id::text, 'email', email, 'email_verified', true),
  created_at, created_at, created_at
from new_users;

-- The trigger writes now(), which would be after their ratings.
update public.account_settings
set
  signed_up_at = users.created_at,
  adult_declared_at = users.created_at
from auth.users
where users.id = account_settings.user_id;

-- Rui and Nuno keep "friends only", as every new account has.
update public.account_settings
set profile_visibility = changed.visibility::public.visibility
from (
  values
    ('40000000-0000-4000-8000-000000000001'::uuid, 'public'),
    ('40000000-0000-4000-8000-000000000003'::uuid, 'private'),
    ('40000000-0000-4000-8000-000000000004'::uuid, 'public')
) as changed(user_id, visibility)
where changed.user_id = account_settings.user_id;

-- As long as a bio can be, and shown as plain text (NFR-05).
update public.profile_details
set bio =
  '<b>Not bold</b> & <script>alert("hi")</script> ''single'' "double" 🍺'
  || E'\n'
  || 'À procura de cerveja com limão, maçã e pão. بيرة باردة من فضلك! '
  || 'A pint by the harbour, then a slow walk home along the river at dusk.'
where user_id = '40000000-0000-4000-8000-000000000004';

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


-- Invented ratings. The dates are fixed, so that every reset gives the same data. A rating
-- without its beer or User is refused, so a misspelled name here stops the reset.
insert into public.ratings (
  id, beer_id, user_id, aroma, taste, aftertaste, vessel_id, tasted_on, created_at
)
select
  rating.id, beers.id, profiles.id,
  rating.aroma, rating.taste, rating.aftertaste,
  vessels.id, rating.tasted_on, rating.created_at
from (
  values
    -- The worked example of R-RAT-04: 4.08, from 3 ratings by 2 people. Add no others.
    ('50000000-0000-4000-8000-000000000001'::uuid, 'Shared Saison', 'Ana_Local', 4, 4.5, 4, 'Bottle', '2026-09-05'::date, '2026-09-05 20:10+00'::timestamptz),
    ('50000000-0000-4000-8000-000000000002'::uuid, 'Shared Saison', 'Ana_Local', 3, 3.5, 3, 'Can', '2026-10-09'::date, '2026-10-09 21:25+00'::timestamptz),
    ('50000000-0000-4000-8000-000000000003'::uuid, 'Shared Saison', 'rui.local', 5, 4, 4.5, 'Bottle', '2026-09-19'::date, '2026-09-19 19:40+00'::timestamptz),

    -- Many ratings, for a list that scrolls.
    ('50000000-0000-4000-8000-000000000004'::uuid, 'Pier Pils', 'Ana_Local', 3.5, 4, 3.5, 'Bottle', '2026-09-08'::date, '2026-09-08 19:05+00'::timestamptz),
    ('50000000-0000-4000-8000-000000000005'::uuid, 'Pier Pils', 'Ana_Local', 4, 4, 3.5, 'Draft', '2026-09-20'::date, '2026-09-20 22:15+00'::timestamptz),
    ('50000000-0000-4000-8000-000000000006'::uuid, 'Pier Pils', 'Ana_Local', 3, 3.5, 3, 'Can', '2026-10-03'::date, '2026-10-03 18:30+00'::timestamptz),
    ('50000000-0000-4000-8000-000000000007'::uuid, 'Pier Pils', 'Ana_Local', 4.5, 4.5, 4, 'Draft', '2026-10-17'::date, '2026-10-17 21:50+00'::timestamptz),
    -- Tasted before the one above, but added after it, so that a wrong order shows.
    ('50000000-0000-4000-8000-000000000008'::uuid, 'Pier Pils', 'Ana_Local', 2.5, 3, 2, null, '2026-10-11'::date, '2026-10-20 08:45+00'::timestamptz),
    ('50000000-0000-4000-8000-000000000009'::uuid, 'Pier Pils', 'Ana_Local', 4, 4.5, 4, 'Bottle', '2026-11-07'::date, '2026-11-07 20:20+00'::timestamptz),
    ('50000000-0000-4000-8000-000000000010'::uuid, 'Pier Pils', 'Ana_Local', 3.5, 3.5, 4, null, '2026-11-28'::date, '2026-11-28 23:10+00'::timestamptz),
    ('50000000-0000-4000-8000-000000000011'::uuid, 'Pier Pils', 'Ana_Local', 4.5, 5, 4.5, 'Draft', '2026-12-19'::date, '2026-12-19 21:35+00'::timestamptz),
    ('50000000-0000-4000-8000-000000000012'::uuid, 'Pier Pils', 'rui.local', 4, 3.5, 3, 'Can', '2026-09-26'::date, '2026-09-26 17:55+00'::timestamptz),
    ('50000000-0000-4000-8000-000000000013'::uuid, 'Pier Pils', 'rui.local', 3.5, 4, 4, 'Draft', '2026-11-14'::date, '2026-11-14 22:40+00'::timestamptz),
    ('50000000-0000-4000-8000-000000000014'::uuid, 'Pier Pils', 'Marta_Local', 3, 2.5, 3, 'Bottle', '2026-10-24'::date, '2026-10-24 19:15+00'::timestamptz),
    -- The lowest scores.
    ('50000000-0000-4000-8000-000000000015'::uuid, 'Pier Pils', 'WWWWWWWWWWWWWWWWWWWW', 0.5, 0.5, 0.5, null, '2026-10-31'::date, '2026-10-31 20:55+00'::timestamptz),

    -- The only rating of this beer, by someone whose profile is private.
    ('50000000-0000-4000-8000-000000000016'::uuid, 'Clear Morning', 'Marta_Local', 3.5, 3, 3.5, null, '2026-11-21'::date, '2026-11-21 12:30+00'::timestamptz),

    -- The highest scores, and the longest names together.
    ('50000000-0000-4000-8000-000000000017'::uuid, 'The Very Long Invented Beer Name Used Only To Fill Space On Cards', 'WWWWWWWWWWWWWWWWWWWW', 5, 5, 5, 'Bottle', '2026-12-05'::date, '2026-12-05 18:05+00'::timestamptz)
) as rating(
  id, beer_name, username, aroma, taste, aftertaste, vessel_en, tasted_on, created_at
)
left join public.beers on beers.display_name = rating.beer_name
left join public.profiles on profiles.username = rating.username
left join public.vessels on vessels.name_en = rating.vessel_en;
