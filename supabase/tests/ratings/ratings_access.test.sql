-- What a rating can hold, and who reads and writes ratings and applied changes
-- (R-RAT-01, R-RAT-02, R-RAT-09, R-RAT-46, NFR-01).

begin;
select plan(52);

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
    when 'Ana' then '18600000-0000-4000-8000-000000000001'
    when 'Rui' then '18600000-0000-4000-8000-000000000002'
    when 'an unfinished account' then '18600000-0000-4000-8000-000000000003'
    when 'an Admin' then '18600000-0000-4000-8000-000000000099'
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
  '18600000-0000-4000-8000-000000000001', 'ana-186@example.com', 'Ana_186'
);
select pg_temp.add_auth_user(
  '18600000-0000-4000-8000-000000000002', 'rui-186@example.com', 'rui_186'
);
select pg_temp.add_auth_user(
  '18600000-0000-4000-8000-000000000003', 'unfinished-186@example.com', null
);
select pg_temp.add_auth_user(
  '18600000-0000-4000-8000-000000000099', 'admin-186@example.com', null, 'admin'
);

insert into public.breweries (id, display_name, country_id, status)
select '18600000-0000-4000-8000-0000000000b0', 'Invented Rating Brewery', countries.id, 'verified'
from public.countries
where countries.code = 'PT';

insert into public.beers (
  id, display_name, brewery_id, family_id, country_id, abv, status, submitted_by
)
select
  beer.id, beer.display_name, '18600000-0000-4000-8000-0000000000b0',
  families.id, countries.id, 5, beer.status::public.submission_status, beer.submitted_by
from (
  values
    ('18600000-0000-4000-8000-0000000000c1'::uuid, 'Invented Verified', 'verified', null::uuid),
    ('18600000-0000-4000-8000-0000000000c2'::uuid, 'Ana''s Pending', 'pending', '18600000-0000-4000-8000-000000000001'::uuid),
    ('18600000-0000-4000-8000-0000000000c3'::uuid, 'Ana''s Rejected', 'rejected', '18600000-0000-4000-8000-000000000001'::uuid)
) as beer(id, display_name, status, submitted_by)
cross join public.families
cross join public.countries
where families.name_en = 'Pale Lager'
  and countries.code = 'PT';

create function pg_temp.add_rating(
  p_aroma numeric default 4,
  p_taste numeric default 4,
  p_aftertaste numeric default 4,
  p_user_id uuid default '18600000-0000-4000-8000-000000000001',
  p_tasted_on date default '2026-12-26',
  p_created_at timestamptz default now(),
  p_anonymous_key uuid default null,
  p_vessel_id uuid default null
)
returns uuid
language sql
set search_path = ''
as $$
  insert into public.ratings (
    id, beer_id, user_id, aroma, taste, aftertaste, tasted_on, created_at, anonymous_key, vessel_id
  )
  values (
    gen_random_uuid(), '18600000-0000-4000-8000-0000000000c1', p_user_id,
    p_aroma, p_taste, p_aftertaste, p_tasted_on, p_created_at, p_anonymous_key, p_vessel_id
  )
  returning id;
$$;

-- What a rating can hold

select lives_ok(
  format('select pg_temp.add_rating(p_aroma => %s)', score),
  'R-RAT-01: an aroma of ' || score || ' is stored'
) from unnest(array[0.5, 5]) as allowed(score);

select throws_ok(
  format('select pg_temp.add_rating(p_aroma => %s)', score),
  '23514', null, 'R-RAT-01: an aroma of ' || score || ' is refused'
) from unnest(array['0', '5.5', '2.3', '''NaN''']) as refused(score);
select throws_ok(
  'select pg_temp.add_rating(p_taste => 5.5)', '23514', null, 'R-RAT-01: a taste of 5.5 is refused'
);
select throws_ok(
  'select pg_temp.add_rating(p_aftertaste => 2.3)', '23514', null,
  'R-RAT-01: an aftertaste of 2.3 is refused'
);
select throws_ok(
  format('select pg_temp.add_rating(p_%s => null)', score),
  '23502', null, 'R-RAT-01: a rating without ' || score || ' is refused'
) from unnest(array['aroma', 'taste', 'aftertaste']) as missing(score);

select isnt(pg_temp.add_rating(4, 4.5, 4), null, 'R-RAT-01: 4, 4.5 and 4 are stored');
select is(
  (
    select round(overall, 2) from public.ratings
    where taste = 4.5 and user_id = '18600000-0000-4000-8000-000000000001'
  ),
  4.17,
  'R-RAT-02: 4, 4.5 and 4 give 4.17 overall'
);
select throws_ok(
  $$update public.ratings set overall = 5$$,
  '428C9', null, 'R-RAT-02: the overall score cannot be written'
);

select throws_ok(
  'select pg_temp.add_rating(p_tasted_on => null)', '23514', null,
  'R-RAT-46: a User''s rating without a tasting date is refused'
);
select throws_ok(
  'select pg_temp.add_rating(p_created_at => null)', '23514', null,
  'R-RAT-46: a User''s rating without the date it was added is refused'
);
select throws_ok(
  'select pg_temp.add_rating(p_anonymous_key => gen_random_uuid())', '23514', null,
  'R-RAT-47: a rating has a User or an anonymous key, never both'
);
select throws_ok(
  'select pg_temp.add_rating(p_user_id => null, p_tasted_on => null, p_created_at => null)',
  '23514', null, 'R-RAT-47: a rating without a User needs an anonymous key'
);
select lives_ok(
  $$select pg_temp.add_rating(
      p_user_id => null, p_tasted_on => null, p_created_at => null,
      p_anonymous_key => gen_random_uuid()
    )$$,
  'R-RAT-46: an anonymised rating keeps its scores without a User or dates'
);
select throws_ok(
  $$delete from public.profiles where id = '18600000-0000-4000-8000-000000000001'$$,
  '23503', null,
  'R-RAT-46: a profile cannot be deleted while ratings still name it'
);

-- Reading

insert into public.applied_changes (user_id, change_id)
values ('18600000-0000-4000-8000-000000000001', '18600000-0000-4000-8000-0000000000e1');

select pg_temp.become('Ana');
select isnt_empty('select id from public.ratings', 'NFR-01: the author reads their own ratings');
select is_empty(
  $$select id from public.ratings where user_id is distinct from '18600000-0000-4000-8000-000000000001'$$,
  'NFR-01: the author reads only their own ratings'
);
select throws_ok(
  'select anonymous_key from public.ratings', '42501', null, 'R-RAT-47: nobody reads an anonymous key'
);
reset role;
select pg_temp.become('Rui');
select is_empty('select id from public.ratings', 'NFR-01: another User reads no rating');
reset role;
select pg_temp.become('an unfinished account');
select is_empty('select id from public.ratings', 'R-ACC-12, NFR-01: an unfinished account reads no rating');
reset role;
select pg_temp.become('an Admin');
select is_empty('select id from public.ratings', 'NFR-01: an Admin reads no rating');
reset role;
select pg_temp.become('a visitor');
select throws_ok('select id from public.ratings', '42501', null, 'NFR-01: a visitor reads no rating');
reset role;

-- Writing directly. Each caller tries every way.

create temporary table refused (what text, statement text);
insert into refused
values
  ('add a rating', $$insert into public.ratings (id, beer_id, user_id, aroma, taste, aftertaste, tasted_on) values (gen_random_uuid(), '18600000-0000-4000-8000-0000000000c1', '18600000-0000-4000-8000-000000000001', 4, 4, 4, '2026-12-26')$$),
  ('edit a rating', $$update public.ratings set aroma = 1$$),
  ('delete a rating', $$delete from public.ratings$$),
  ('read applied changes', $$select change_id from public.applied_changes$$),
  ('add an applied change', $$insert into public.applied_changes (user_id, change_id) values ('18600000-0000-4000-8000-000000000001', gen_random_uuid())$$);
grant select on refused to anon, authenticated, service_role;

select pg_temp.become('Ana');
select throws_ok(statement, '42501', null, 'NFR-01: the author cannot directly ' || what) from refused;
reset role;
select pg_temp.become('Rui');
select throws_ok(statement, '42501', null, 'NFR-01: another User cannot ' || what) from refused;
reset role;
select pg_temp.become('an unfinished account');
select throws_ok(statement, '42501', null, 'NFR-01: an unfinished account cannot ' || what) from refused;
reset role;
select pg_temp.become('an Admin');
select throws_ok(statement, '42501', null, 'NFR-01: an Admin cannot ' || what) from refused;
reset role;
select pg_temp.become('a visitor');
select throws_ok(statement, '42501', null, 'NFR-01: a visitor cannot ' || what) from refused;
reset role;

select * from finish();
rollback;
