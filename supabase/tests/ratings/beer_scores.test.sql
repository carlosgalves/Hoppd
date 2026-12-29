-- A beer's averages: each person counts once, vessels, and who may read them
-- (R-RAT-03 to R-RAT-05, R-RAT-07, R-RAT-08, R-RAT-14, R-RAT-24, NFR-01).

begin;
select plan(20);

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

create function pg_temp.become(p_caller text)
returns void
language plpgsql
set search_path = ''
as $$
declare
  v_id uuid := case p_caller
    when 'Ana' then '18720000-0000-4000-8000-000000000001'
    when 'Rui' then '18720000-0000-4000-8000-000000000002'
    when 'Marta' then '18720000-0000-4000-8000-000000000003'
  end;
  v_role text := case p_caller
    when 'a visitor' then 'anon'
    else 'authenticated'
  end;
begin
  perform set_config(
    'request.jwt.claims',
    json_build_object('sub', v_id, 'role', v_role, 'app_metadata', json_build_object())::text,
    true
  );
  perform set_config('request.jwt.claim.sub', coalesce(v_id::text, ''), true);
  execute format('set local role %I', v_role);
end
$$;

create function pg_temp.rate(
  p_rating_id uuid,
  p_beer_id uuid,
  p_aroma numeric,
  p_taste numeric,
  p_aftertaste numeric,
  p_vessel_id uuid default null
)
returns void
language sql
set search_path = ''
as $$
  select public.rate_beer(
    p_rating_id => p_rating_id,
    p_beer_id => p_beer_id,
    p_aroma => p_aroma,
    p_taste => p_taste,
    p_aftertaste => p_aftertaste,
    p_tasted_on => '2026-12-26'::date,
    p_today => '2026-12-26'::date,
    p_change_id => p_rating_id,
    p_vessel_id => p_vessel_id
  );
$$;

grant execute on function pg_temp.rate(uuid, uuid, numeric, numeric, numeric, uuid)
  to authenticated;

select pg_temp.add_auth_user(
  '18720000-0000-4000-8000-000000000001', 'ana-scores@example.com', 'Ana_Scores'
);
select pg_temp.add_auth_user(
  '18720000-0000-4000-8000-000000000002', 'rui-scores@example.com', 'rui_scores'
);
select pg_temp.add_auth_user(
  '18720000-0000-4000-8000-000000000003', 'marta-scores@example.com', 'Marta_Scores'
);

update public.account_settings
set profile_visibility = 'private'
where user_id = '18720000-0000-4000-8000-000000000003';

insert into public.breweries (id, display_name, country_id, status)
select '18720000-0000-4000-8000-0000000000b0', 'Invented Scores Brewery', countries.id, 'verified'
from public.countries
where countries.code = 'PT';

insert into public.beers (
  id, display_name, brewery_id, family_id, country_id, abv, status, submitted_by
)
select
  beer.id, beer.display_name, '18720000-0000-4000-8000-0000000000b0',
  families.id, countries.id, 5, beer.status::public.submission_status, beer.submitted_by
from (
  values
    ('18720000-0000-4000-8000-0000000000c1'::uuid, 'Worked Example', 'verified', null::uuid),
    ('18720000-0000-4000-8000-0000000000c2'::uuid, 'One Rating', 'verified', null::uuid),
    ('18720000-0000-4000-8000-0000000000c3'::uuid, 'Unrated', 'verified', null::uuid),
    ('18720000-0000-4000-8000-0000000000c4'::uuid, 'Pending Beer', 'pending', '18720000-0000-4000-8000-000000000001'::uuid),
    ('18720000-0000-4000-8000-0000000000c5'::uuid, 'Rejected Beer', 'rejected', '18720000-0000-4000-8000-000000000001'::uuid),
    ('18720000-0000-4000-8000-0000000000c6'::uuid, 'Private And Unspecified', 'verified', null::uuid)
) as beer(id, display_name, status, submitted_by)
cross join public.families
cross join public.countries
where families.name_en = 'Pale Lager'
  and countries.code = 'PT';

-- The worked example: Ana twice, Rui once.
select pg_temp.become('Ana');
select pg_temp.rate(
  '18720000-0000-4000-8000-000000000011',
  '18720000-0000-4000-8000-0000000000c1',
  4, 4.5, 4,
  (select id from public.vessels where name_en = 'Bottle')
);
select pg_temp.rate(
  '18720000-0000-4000-8000-000000000012',
  '18720000-0000-4000-8000-0000000000c1',
  3, 3.5, 3,
  (select id from public.vessels where name_en = 'Can')
);
reset role;
select pg_temp.become('Rui');
select pg_temp.rate(
  '18720000-0000-4000-8000-000000000013',
  '18720000-0000-4000-8000-0000000000c1',
  5, 4, 4.5,
  (select id from public.vessels where name_en = 'Bottle')
);

-- One rating, so the counts use the singular.
reset role;
select pg_temp.become('Ana');
select pg_temp.rate(
  '18720000-0000-4000-8000-000000000021',
  '18720000-0000-4000-8000-0000000000c2',
  4, 4, 4,
  (select id from public.vessels where name_en = 'Bottle')
);

-- Pending and rejected beers the submitter rated.
select pg_temp.rate(
  '18720000-0000-4000-8000-000000000031',
  '18720000-0000-4000-8000-0000000000c4',
  5, 5, 5, null
);
select pg_temp.rate(
  '18720000-0000-4000-8000-000000000032',
  '18720000-0000-4000-8000-0000000000c5',
  1, 1, 1, null
);

-- A private profile, and a rating without a vessel.
reset role;
select pg_temp.become('Marta');
select pg_temp.rate(
  '18720000-0000-4000-8000-000000000041',
  '18720000-0000-4000-8000-0000000000c6',
  2, 2, 2,
  null
);
reset role;
select pg_temp.become('Rui');
select pg_temp.rate(
  '18720000-0000-4000-8000-000000000042',
  '18720000-0000-4000-8000-0000000000c6',
  4, 4, 4,
  (select id from public.vessels where name_en = 'Bottle')
);

reset role;

-- Ana's two overalls are 12.5/3 and 9.5/3. Each person counts once, so the
-- beer is (3.666... + 4.5) / 2 = 4.083..., shown as 4.08. Averaging the three
-- ratings directly would give 3.94.
select results_eq(
  $$
    select round(overall, 2), ratings_count, raters_count
    from public.beer_scores
    where beer_id = '18720000-0000-4000-8000-0000000000c1'
  $$,
  $$ values (4.08::numeric, 3, 2) $$,
  'R-RAT-04, R-RAT-08: the worked example gives 4.08 from 3 ratings by 2 people'
);

select isnt(
  (
    select round(overall, 2)
    from public.beer_scores
    where beer_id = '18720000-0000-4000-8000-0000000000c1'
  ),
  (
    select round(avg(overall), 2)
    from public.ratings
    where beer_id = '18720000-0000-4000-8000-0000000000c1'
  ),
  'R-RAT-04: averaging the three ratings directly is not used'
);

select is(
  (
    select overall
    from public.beer_scores
    where beer_id = '18720000-0000-4000-8000-0000000000c1'
  ),
  (((12.5::numeric / 3) + (9.5::numeric / 3)) / 2 + 4.5) / 2,
  'R-RAT-07: the overall stays exact until it is shown'
);

select results_eq(
  $$
    select round(aroma, 2), round(taste, 2), round(aftertaste, 2)
    from public.beer_scores
    where beer_id = '18720000-0000-4000-8000-0000000000c1'
  $$,
  $$ values (4.25::numeric, 4.00::numeric, 4.00::numeric) $$,
  'R-RAT-04: aroma, taste and aftertaste of the worked example are 4.25, 4.00 and 4.00'
);

select results_eq(
  $$
    select
      coalesce(vessels.name_en, 'Not specified'),
      round(scores.overall, 2),
      scores.ratings_count,
      scores.raters_count
    from public.get_beer_vessel_scores('18720000-0000-4000-8000-0000000000c1') as scores
    left join public.vessels on vessels.id = scores.vessel_id
    order by scores.vessel_id is null, vessels.name_en
  $$,
  $$
    values
      ('Bottle', 4.33::numeric, 2, 2),
      ('Can', 3.17::numeric, 1, 1)
  $$,
  'R-RAT-05, R-RAT-08: for bottles 4.33 and for cans 3.17'
);

select results_eq(
  $$
    select
      coalesce(vessels.name_en, 'Not specified'),
      round(scores.overall, 2),
      scores.ratings_count,
      scores.raters_count
    from public.get_beer_vessel_scores('18720000-0000-4000-8000-0000000000c6') as scores
    left join public.vessels on vessels.id = scores.vessel_id
    order by scores.vessel_id is null, vessels.name_en
  $$,
  $$
    values
      ('Bottle', 4.00::numeric, 1, 1),
      ('Not specified', 2.00::numeric, 1, 1)
  $$,
  'R-RAT-05: Not specified is last, with its own counts'
);

select results_eq(
  $$
    select round(overall, 2), ratings_count, raters_count
    from public.beer_scores
    where beer_id = '18720000-0000-4000-8000-0000000000c6'
  $$,
  $$ values (3.00::numeric, 2, 2) $$,
  'R-RAT-05, R-RAT-24: a rating without a vessel, and a private profile, still count in the overall figures'
);

select results_eq(
  $$
    select ratings_count, raters_count
    from public.beer_scores
    where beer_id = '18720000-0000-4000-8000-0000000000c2'
  $$,
  $$ values (1, 1) $$,
  'R-RAT-08: one rating from one person'
);

select is_empty(
  $$
    select beer_id from public.beer_scores
    where beer_id in (
      '18720000-0000-4000-8000-0000000000c3',
      '18720000-0000-4000-8000-0000000000c4',
      '18720000-0000-4000-8000-0000000000c5'
    )
  $$,
  'R-RAT-14: a beer nobody rated, and a pending or rejected beer, have no row'
);

select is(
  pg_get_function_result('public.get_beer_vessel_scores(uuid)'::regprocedure),
  'TABLE(vessel_id uuid, overall numeric, aroma numeric, taste numeric, aftertaste numeric, ratings_count integer, raters_count integer)',
  'the vessel-averages function returns totals and counts, never names or user IDs'
);

select pg_temp.become('a visitor');

select results_eq(
  $$
    select round(overall, 2)
    from public.beer_scores
    where beer_id = '18720000-0000-4000-8000-0000000000c6'
  $$,
  $$ values (3.00::numeric) $$,
  'R-RAT-24: a visitor sees the private profile in the average'
);

select throws_ok(
  $$
    select id from public.ratings
    where user_id = '18720000-0000-4000-8000-000000000003'
  $$,
  '42501',
  null,
  'R-RAT-24, NFR-01: a visitor does not read the private profile''s rating as a row'
);

select throws_ok(
  $$
    insert into public.beer_scores (
      beer_id, overall, aroma, taste, aftertaste, ratings_count, raters_count
    )
    values (
      '18720000-0000-4000-8000-0000000000c3', 1, 1, 1, 1, 1, 1
    )
  $$,
  '42501',
  null,
  'NFR-01: a visitor cannot write beer_scores'
);

select lives_ok(
  $$ select * from public.get_beer_vessel_scores('18720000-0000-4000-8000-0000000000c1') $$,
  'NFR-01: a visitor can read the averages per vessel'
);

select results_eq(
  $$
    select beer_id from public.beer_scores
    where beer_id = '18720000-0000-4000-8000-0000000000c1'
  $$,
  $$ values ('18720000-0000-4000-8000-0000000000c1'::uuid) $$,
  'NFR-01: a visitor reads beer_scores of a verified beer'
);

reset role;
select pg_temp.become('Rui');

select results_eq(
  $$
    select beer_id from public.beer_scores
    where beer_id = '18720000-0000-4000-8000-0000000000c2'
  $$,
  $$ values ('18720000-0000-4000-8000-0000000000c2'::uuid) $$,
  'NFR-01: a User reads beer_scores of a verified beer'
);

select is_empty(
  $$
    select id from public.ratings
    where user_id = '18720000-0000-4000-8000-000000000001'
  $$,
  'NFR-01: a User still does not read another person''s rating as a row'
);

select throws_ok(
  $$
    update public.beer_scores set overall = 1
    where beer_id = '18720000-0000-4000-8000-0000000000c1'
  $$,
  '42501',
  null,
  'NFR-01: a User cannot write beer_scores'
);

reset role;

-- Changing a rating keeps the row in step. Ana's bottle rating becomes 5, 5, 5.
update public.ratings
set aroma = 5, taste = 5, aftertaste = 5
where id = '18720000-0000-4000-8000-000000000011';

select results_eq(
  $$
    select round(overall, 2)
    from public.get_beer_vessel_scores('18720000-0000-4000-8000-0000000000c1')
    where vessel_id = (select id from public.vessels where name_en = 'Bottle')
  $$,
  $$ values (round((5::numeric + 4.5) / 2, 2)) $$,
  'changing a rating updates the averages'
);

delete from public.ratings
where beer_id = '18720000-0000-4000-8000-0000000000c2';

select is_empty(
  $$
    select beer_id from public.beer_scores
    where beer_id = '18720000-0000-4000-8000-0000000000c2'
  $$,
  'deleting the last rating that counts removes the row'
);

select * from finish();
rollback;
