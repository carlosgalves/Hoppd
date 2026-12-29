-- Profiles, details and settings: uniqueness, reserved names, and who may read them.

begin;
select plan(23);

create function pg_temp.add_auth_user(
  p_id uuid,
  p_email text,
  p_username text,
  p_is_adult boolean default true,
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
    jsonb_build_object('username', p_username, 'is_adult', p_is_adult),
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
    json_build_object('sub', p_id::text, 'role', 'authenticated', 'aud', 'authenticated')::text,
    true
  );
  perform set_config('request.jwt.claim.sub', p_id::text, true);
  execute 'set local role authenticated';
end
$$;

select pg_temp.add_auth_user(
  '10000000-0000-4000-8000-000000000001',
  'ana@example.com',
  'Ana_Porto'
);
select pg_temp.add_auth_user(
  '10000000-0000-4000-8000-000000000002',
  'rui@example.com',
  'rui_costa'
);

select is(
  (select username from public.profiles where id = '10000000-0000-4000-8000-000000000001'),
  'Ana_Porto',
  'R-ACC-05: the username is shown as the User typed it'
);

select throws_ok(
  $$
    select pg_temp.add_auth_user(
      '10000000-0000-4000-8000-000000000003',
      'other@example.com',
      'ana_porto'
    )
  $$,
  '23505',
  null,
  'R-ACC-05: a username that differs only in case is taken'
);

select throws_ok(
  $$
    select pg_temp.add_auth_user(
      '10000000-0000-4000-8000-000000000004',
      'admin-name@example.com',
      'admin'
    )
  $$,
  '23514',
  null,
  'R-ACC-32: the username admin is refused'
);

select throws_ok(
  $$
    select pg_temp.add_auth_user(
      '10000000-0000-4000-8000-000000000005',
      'hoppd-name@example.com',
      'Hoppd'
    )
  $$,
  '23514',
  null,
  'R-ACC-32: the username hoppd is refused, ignoring case'
);

select throws_ok(
  $$
    select pg_temp.add_auth_user(
      '10000000-0000-4000-8000-000000000006',
      'short@example.com',
      'abcd'
    )
  $$,
  '23514',
  null,
  'R-ACC-05: a username of 4 characters is refused'
);

select is(
  (select count(*)::integer from public.profiles where id = '10000000-0000-4000-8000-000000000001'),
  1,
  'R-ACC-07: signing up creates the profile with the account'
);
select is(
  (select count(*)::integer from public.profile_details where user_id = '10000000-0000-4000-8000-000000000001'),
  1,
  'R-ACC-07: signing up creates the profile details with the account'
);
select is(
  (select count(*)::integer from public.account_settings where user_id = '10000000-0000-4000-8000-000000000001'),
  1,
  'R-ACC-07: signing up creates the account settings with the account'
);

select is(
  (
    select profile_visibility::text
    from public.account_settings
    where user_id = '10000000-0000-4000-8000-000000000001'
  ),
  'friends_only',
  'R-SOC-01: a new profile is friends only'
);

select ok(
  (
    select adult_declared_at is not null
    from public.account_settings
    where user_id = '10000000-0000-4000-8000-000000000001'
  ),
  'R-ACC-04: the 18+ declaration is stored with the account'
);

-- Make Ana's profile public so a visitor may list it. Rui stays friends only.
update public.account_settings
set profile_visibility = 'public'
where user_id = '10000000-0000-4000-8000-000000000001';

update public.profile_details
set bio = 'Drinks stout'
where user_id = '10000000-0000-4000-8000-000000000001';

update public.profile_details
set bio = 'Hidden bio'
where user_id = '10000000-0000-4000-8000-000000000002';

select pg_temp.as_visitor();

select results_eq(
  $$
    select username from public.profiles
    where id in ('10000000-0000-4000-8000-000000000001', '10000000-0000-4000-8000-000000000002')
    order by username
  $$,
  $$ values ('Ana_Porto') $$,
  'NFR-01: a visitor lists only public profiles'
);

select is_empty(
  $$
    select bio from public.profile_details
    where user_id = '10000000-0000-4000-8000-000000000002'
  $$,
  'NFR-01: a visitor cannot read profile details of a friends-only profile'
);

select results_eq(
  $$
    select bio from public.profile_details
    where user_id = '10000000-0000-4000-8000-000000000001'
  $$,
  $$ values ('Drinks stout') $$,
  'NFR-01: a visitor reads the details of a public profile'
);

select throws_ok(
  $$ select user_id from public.account_settings $$,
  '42501',
  null,
  'NFR-01: a visitor cannot read account settings'
);

select throws_ok(
  $$ update public.profiles set username = 'stolenxx' where id = '10000000-0000-4000-8000-000000000001' $$,
  '42501',
  null,
  'NFR-01: a visitor cannot change a profile'
);

reset role;

select pg_temp.as_user('10000000-0000-4000-8000-000000000002');

select results_eq(
  $$
    select username from public.profiles
    where id in ('10000000-0000-4000-8000-000000000001', '10000000-0000-4000-8000-000000000002')
    order by username
  $$,
  $$ values ('Ana_Porto'), ('rui_costa') $$,
  'NFR-01: a User reads every username'
);

select results_eq(
  $$
    select bio from public.profile_details
    where user_id = '10000000-0000-4000-8000-000000000002'
  $$,
  $$ values ('Hidden bio') $$,
  'NFR-01: a User reads their own profile details'
);

select is_empty(
  $$
    select user_id from public.account_settings
    where user_id = '10000000-0000-4000-8000-000000000001'
  $$,
  'NFR-01: a User cannot read another User''s account settings'
);

select results_eq(
  $$
    select profile_visibility::text from public.account_settings
    where user_id = '10000000-0000-4000-8000-000000000002'
  $$,
  $$ values ('friends_only') $$,
  'NFR-01: a User reads their own account settings'
);

select is_empty(
  $$
    update public.account_settings
    set profile_visibility = 'public'
    where user_id = '10000000-0000-4000-8000-000000000001'
    returning user_id
  $$,
  'NFR-01: a User cannot change another User''s account settings'
);

reset role;

select pg_temp.as_user('10000000-0000-4000-8000-000000000001');

select results_eq(
  $$
    select bio from public.profile_details
    where user_id = '10000000-0000-4000-8000-000000000001'
  $$,
  $$ values ('Drinks stout') $$,
  'NFR-01: the owner reads a public profile''s details'
);

reset role;

-- Another User must not see Rui's friends-only bio.
select pg_temp.as_user('10000000-0000-4000-8000-000000000001');

select is_empty(
  $$
    select bio from public.profile_details
    where user_id = '10000000-0000-4000-8000-000000000002'
  $$,
  'NFR-01: another User cannot read a friends-only profile''s details'
);

reset role;

select is(
  (select count(*)::integer from public.profiles where id = '00000000-0000-4000-8000-000000000001'),
  0,
  'an Admin account has no profile'
);

select * from finish();
rollback;
