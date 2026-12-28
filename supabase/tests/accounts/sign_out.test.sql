-- Signing out of this device leaves the other session; signing out of all ends both (R-ACC-26).
-- Auth uses another connection, so the account is committed first.

delete from auth.users where email = 'sign-out@example.com';

insert into auth.users (
  instance_id, id, aud, role, email, encrypted_password, email_confirmed_at,
  raw_app_meta_data, raw_user_meta_data, created_at, updated_at,
  confirmation_token, recovery_token, email_change, email_change_token_new
)
values (
  '00000000-0000-0000-0000-000000000000',
  '10000000-0000-4000-8000-000000000026',
  'authenticated',
  'authenticated',
  'sign-out@example.com',
  extensions.crypt('password1', extensions.gen_salt('bf')),
  now(),
  '{"provider": "email", "providers": ["email"], "created_by": "sign_up"}',
  '{"username": "signout1", "is_adult": true}',
  now(),
  now(),
  '', '', '', ''
);

insert into auth.identities (
  provider_id, user_id, provider, identity_data, last_sign_in_at, created_at, updated_at
)
values (
  '10000000-0000-4000-8000-000000000026',
  '10000000-0000-4000-8000-000000000026',
  'email',
  '{"sub": "10000000-0000-4000-8000-000000000026", "email": "sign-out@example.com", "email_verified": true}',
  now(),
  now(),
  now()
);

begin;
create extension if not exists http with schema extensions;
select plan(4);

create function pg_temp.call_auth(p_path text, p_email text, p_password text)
returns extensions.http_response
language sql
set search_path = ''
as $$
  select extensions.http_post(
    'http://auth:9999/' || p_path,
    json_build_object('email', p_email, 'password', p_password)::text,
    'application/json'
  )
$$;

create function pg_temp.refresh(p_refresh_token text)
returns extensions.http_response
language sql
set search_path = ''
as $$
  select extensions.http_post(
    'http://auth:9999/token?grant_type=refresh_token',
    json_build_object('refresh_token', p_refresh_token)::text,
    'application/json'
  )
$$;

create function pg_temp.logout(p_access_token text, p_scope text)
returns extensions.http_response
language sql
set search_path = ''
as $$
  select extensions.http((
    'POST',
    'http://auth:9999/logout?scope=' || p_scope,
    array[extensions.http_header('Authorization', 'Bearer ' || p_access_token)],
    'application/json',
    '{}'
  )::extensions.http_request)
$$;

create temporary table sessions (
  name text primary key,
  access_token text,
  refresh_token text
);

insert into sessions (name, access_token, refresh_token)
select
  'first',
  content::json ->> 'access_token',
  content::json ->> 'refresh_token'
from pg_temp.call_auth(
  'token?grant_type=password',
  'sign-out@example.com',
  'password1'
);

insert into sessions (name, access_token, refresh_token)
select
  'second',
  content::json ->> 'access_token',
  content::json ->> 'refresh_token'
from pg_temp.call_auth(
  'token?grant_type=password',
  'sign-out@example.com',
  'password1'
);

select is(
  (pg_temp.logout(
    (select access_token from sessions where name = 'first'),
    'local'
  )).status,
  204,
  'R-ACC-26: signing out of this device succeeds'
);

select is(
  (pg_temp.refresh(
    (select refresh_token from sessions where name = 'second')
  )).status,
  200,
  'R-ACC-26: signing out of one device leaves the other signed in'
);

select is(
  (pg_temp.logout(
    (select access_token from sessions where name = 'second'),
    'global'
  )).status,
  204,
  'R-ACC-26: signing out of all devices succeeds'
);

insert into sessions (name, access_token, refresh_token)
select
  'third',
  content::json ->> 'access_token',
  content::json ->> 'refresh_token'
from pg_temp.call_auth(
  'token?grant_type=password',
  'sign-out@example.com',
  'password1'
);

insert into sessions (name, access_token, refresh_token)
select
  'fourth',
  content::json ->> 'access_token',
  content::json ->> 'refresh_token'
from pg_temp.call_auth(
  'token?grant_type=password',
  'sign-out@example.com',
  'password1'
);

select pg_temp.logout(
  (select access_token from sessions where name = 'third'),
  'global'
);

select isnt(
  (pg_temp.refresh(
    (select refresh_token from sessions where name = 'fourth')
  )).status,
  200,
  'R-ACC-26: signing out of all devices ends the other session'
);

select * from finish();
rollback;

delete from auth.users where email = 'sign-out@example.com';
