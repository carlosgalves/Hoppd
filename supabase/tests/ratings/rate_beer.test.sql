-- Rating a beer: who may, which scores, dates and vessels, and that a change is
-- applied once (R-RAT-01, R-RAT-02, R-RAT-09 to R-RAT-11, R-RAT-14, NFR-01, NFR-22, NFR-24).

begin;
select plan(38);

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
      when p_username is null then '{}'::jsonb
      else jsonb_build_object('username', p_username, 'is_adult', true)
    end,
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
    when 'Ana' then '18700000-0000-4000-8000-000000000001'
    when 'Rui' then '18700000-0000-4000-8000-000000000002'
    when 'an unfinished account' then '18700000-0000-4000-8000-000000000003'
    when 'an Admin' then '18700000-0000-4000-8000-000000000099'
  end;
  v_role text := case p_caller
    when 'a visitor' then 'anon'
    when 'the server' then 'service_role'
    else 'authenticated'
  end;
begin
  perform set_config(
    'request.jwt.claims',
    json_build_object(
      'sub', v_id,
      'role', v_role,
      'app_metadata', case
        when p_caller = 'an Admin' then json_build_object('role', 'admin')
        else json_build_object()
      end
    )::text,
    true
  );
  perform set_config('request.jwt.claim.sub', coalesce(v_id::text, ''), true);
  execute format('set local role %I', v_role);
end
$$;

select pg_temp.add_auth_user(
  '18700000-0000-4000-8000-000000000001', 'ana-187@example.com', 'Ana_187'
);
select pg_temp.add_auth_user(
  '18700000-0000-4000-8000-000000000002', 'rui-187@example.com', 'rui_187'
);
select pg_temp.add_auth_user(
  '18700000-0000-4000-8000-000000000003', 'unfinished-187@example.com', null
);
select pg_temp.add_auth_user(
  '18700000-0000-4000-8000-000000000099', 'admin-187@example.com', null, 'admin'
);

insert into public.breweries (id, display_name, country_id, status)
select '18700000-0000-4000-8000-0000000000b0', 'Invented Rating Brewery', countries.id, 'verified'
from public.countries
where countries.code = 'PT';

insert into public.beers (
  id, display_name, brewery_id, family_id, country_id, abv, status, submitted_by
)
select
  beer.id, beer.display_name, '18700000-0000-4000-8000-0000000000b0',
  families.id, countries.id, 5, beer.status::public.submission_status, beer.submitted_by
from (
  values
    ('18700000-0000-4000-8000-0000000000c1'::uuid, 'Invented Verified', 'verified', null::uuid),
    ('18700000-0000-4000-8000-0000000000c2'::uuid, 'Ana''s Pending', 'pending', '18700000-0000-4000-8000-000000000001'::uuid),
    ('18700000-0000-4000-8000-0000000000c3'::uuid, 'Ana''s Rejected', 'rejected', '18700000-0000-4000-8000-000000000001'::uuid)
) as beer(id, display_name, status, submitted_by)
cross join public.families
cross join public.countries
where families.name_en = 'Pale Lager'
  and countries.code = 'PT';

create function pg_temp.rate(
  p_rating_id uuid default gen_random_uuid(),
  p_beer_id uuid default '18700000-0000-4000-8000-0000000000c1',
  p_aroma numeric default 4,
  p_taste numeric default 4.5,
  p_aftertaste numeric default 4,
  p_tasted_on date default '2026-12-26',
  p_today date default '2026-12-26',
  p_change_id uuid default gen_random_uuid(),
  p_vessel_id uuid default null
)
returns void
language sql
set search_path = ''
as $$
  select public.rate_beer(
    p_rating_id => p_rating_id, p_beer_id => p_beer_id,
    p_aroma => p_aroma, p_taste => p_taste, p_aftertaste => p_aftertaste,
    p_tasted_on => p_tasted_on, p_today => p_today, p_change_id => p_change_id,
    p_vessel_id => p_vessel_id
  );
$$;

-- What Ana has, whoever is calling.
create function pg_temp.count_ratings()
returns integer
language sql
security definer
set search_path = ''
as $$ select count(*)::integer from public.ratings $$;

create function pg_temp.count_applied_changes()
returns integer
language sql
security definer
set search_path = ''
as $$ select count(*)::integer from public.applied_changes $$;

grant execute on function pg_temp.rate(uuid, uuid, numeric, numeric, numeric, date, date, uuid, uuid)
  to anon, authenticated;
grant execute on function pg_temp.count_ratings() to authenticated;
grant execute on function pg_temp.count_applied_changes() to authenticated;

create temporary table before_test as
select pg_temp.count_ratings() as ratings, pg_temp.count_applied_changes() as changes;
grant select on before_test to anon, authenticated;

-- Refusals first: afterwards, nothing may have been saved.

select pg_temp.become('a visitor');
select throws_ok('select pg_temp.rate()', 'PT401', 'signed_out', 'NFR-01: a visitor cannot rate');
reset role;
select pg_temp.become('an unfinished account');
select throws_ok(
  'select pg_temp.rate()', 'PT401', 'signed_out', 'R-ACC-12, NFR-01: an unfinished account cannot rate'
);
reset role;
select pg_temp.become('an Admin');
select throws_ok('select pg_temp.rate()', 'PT401', 'signed_out', 'NFR-01: an Admin cannot rate');
reset role;

select pg_temp.become('Rui');
select throws_ok(
  $$select pg_temp.rate(p_beer_id => '18700000-0000-4000-8000-0000000000c2')$$,
  'PT404', 'not_found', 'R-RAT-14: another User cannot rate a pending beer'
);
select throws_ok(
  $$select pg_temp.rate(p_beer_id => '18700000-0000-4000-8000-0000000000c3')$$,
  'PT404', 'not_found', 'R-RAT-14: another User cannot rate a rejected beer'
);
reset role;

select pg_temp.become('Ana');
select throws_ok(
  'select pg_temp.rate(p_beer_id => gen_random_uuid())',
  'PT404', 'not_found', 'UC-RAT-01, 6c: a beer that is gone is not found'
);
select throws_ok(
  format('select pg_temp.rate(p_aroma => %s)', score),
  'PT422', 'score_not_allowed', 'R-RAT-01: an aroma of ' || score || ' is refused'
) from unnest(array['0', '5.5', '2.3', '''NaN''']) as refused(score);
select throws_ok(
  format('select pg_temp.rate(p_%s => null)', score),
  'PT422', 'score_not_allowed', 'R-RAT-01: a missing ' || score || ' is refused'
) from unnest(array['aroma', 'taste', 'aftertaste']) as missing(score);
select throws_ok(
  'select pg_temp.rate(p_taste => 0.4)', 'PT422', 'score_not_allowed', 'R-RAT-01: a taste of 0.4 is refused'
);
select throws_ok(
  'select pg_temp.rate(p_aftertaste => 5.1)', 'PT422', 'score_not_allowed',
  'R-RAT-01: an aftertaste of 5.1 is refused'
);
select throws_ok(
  $$select pg_temp.rate(p_tasted_on => '2026-12-27')$$,
  'PT422', 'tasted_on_in_future', 'R-RAT-10: the day after the device''s today is refused'
);
select throws_ok(
  'select pg_temp.rate(p_vessel_id => gen_random_uuid())',
  'PT422', 'vessel_not_found', 'R-RAT-11: a vessel that doesn''t exist is refused'
);
select throws_ok(
  format('select pg_temp.rate(p_%s => null)', name),
  'PT400', 'invalid_request', 'a rating without ' || name || ' is refused'
) from unnest(array['rating_id', 'tasted_on', 'today', 'change_id']) as required(name);
select throws_ok(
  $$select pg_temp.rate(p_tasted_on => '-infinity')$$,
  'PT400', 'invalid_request', 'a tasting date that isn''t a day is refused'
);

select is(
  pg_temp.count_ratings(), (select ratings from before_test),
  'NFR-22: a refused rating isn''t saved'
);
select is(
  pg_temp.count_applied_changes(), (select changes from before_test),
  'NFR-22: a refusal isn''t stored, so its change ID can be sent again'
);

-- Saving

select lives_ok(
  $$select pg_temp.rate(
    p_rating_id => '18700000-0000-4000-8000-0000000000d1',
    p_change_id => '18700000-0000-4000-8000-0000000000e1'
  )$$,
  'R-RAT-11: a User rates a verified beer, without a vessel'
);
select results_eq(
  $$
    select user_id, beer_id, round(overall, 2), tasted_on, vessel_id
    from public.ratings where id = '18700000-0000-4000-8000-0000000000d1'
  $$,
  $$
    values (
      '18700000-0000-4000-8000-000000000001'::uuid, '18700000-0000-4000-8000-0000000000c1'::uuid,
      4.17, '2026-12-26'::date, null::uuid
    )
  $$,
  'R-RAT-02, NFR-01: it is stored for the caller and the beer, with 4.17 overall'
);

select lives_ok(
  $$select pg_temp.rate(
    p_rating_id => '18700000-0000-4000-8000-0000000000d1', p_aroma => 1,
    p_change_id => '18700000-0000-4000-8000-0000000000e1'
  )$$,
  'NFR-24: the same change ID is accepted again'
);
select is(
  pg_temp.count_ratings(), (select ratings + 1 from before_test), 'NFR-24: there is still one rating'
);
select is(
  (select aroma from public.ratings where id = '18700000-0000-4000-8000-0000000000d1'), 4::numeric,
  'NFR-24: a repeated change ID changes nothing'
);

select throws_ok(
  $$select pg_temp.rate(p_rating_id => '18700000-0000-4000-8000-0000000000d1')$$,
  'PT400', 'invalid_request', 'another change can''t reuse a rating''s ID'
);

select lives_ok(
  $$select pg_temp.rate(
    p_rating_id => '18700000-0000-4000-8000-0000000000d2', p_aroma => 3, p_taste => 3.5,
    p_aftertaste => 3, p_tasted_on => '2026-12-20',
    p_vessel_id => (select id from public.vessels where name_en = 'Can')
  )$$,
  'R-RAT-09: the same beer can be rated again, and an earlier date is accepted'
);
select results_eq(
  $$
    select round(ratings.overall, 2), ratings.tasted_on, vessels.name_en
    from public.ratings
    left join public.vessels on vessels.id = ratings.vessel_id
    where ratings.beer_id = '18700000-0000-4000-8000-0000000000c1'
    order by ratings.tasted_on
  $$,
  $$ values (3.17, '2026-12-20'::date, 'Can'), (4.17, '2026-12-26'::date, null) $$,
  'R-RAT-09: each rating has its own date and vessel, and the first is unchanged'
);
select lives_ok(
  $$select pg_temp.rate(p_beer_id => '18700000-0000-4000-8000-0000000000c2')$$,
  'R-RAT-14: the submitter rates their pending beer'
);
select lives_ok(
  $$select pg_temp.rate(p_beer_id => '18700000-0000-4000-8000-0000000000c3')$$,
  'R-RAT-14: the submitter rates their rejected beer'
);

reset role;
select pg_temp.become('Rui');
select lives_ok(
  $$select pg_temp.rate(p_change_id => '18700000-0000-4000-8000-0000000000e1')$$,
  'NFR-24: another User''s change can have the same ID'
);
select is(
  (select count(*)::integer from public.ratings), 1,
  'NFR-01: it is stored for that User, who reads only their own'
);
reset role;

select is(
  pg_temp.count_applied_changes(), (select changes + 5 from before_test),
  'NFR-22: each saved rating has its change ID'
);

select ok(
  not exists (
    select 1 from pg_proc, unnest(proargnames) as argument(name)
    where proname = 'rate_beer' and argument.name like '%user%'
  ),
  'NFR-01: nobody can say who the rating is for'
);

select * from finish();
rollback;
