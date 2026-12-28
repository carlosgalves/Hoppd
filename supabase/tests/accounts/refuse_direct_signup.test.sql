-- Email accounts that did not come through sign_up are refused, including magic links.

delete from auth.users
where email in (
  'direct-signup@example.com',
  'magic-unknown@example.com'
);

begin;
create extension if not exists http with schema extensions;
select plan(4);

create function pg_temp.call_auth(p_path text, p_body json)
returns extensions.http_response
language sql
set search_path = ''
as $$
  select extensions.http_post(
    'http://auth:9999/' || p_path,
    p_body::text,
    'application/json'
  )
$$;

select isnt(
  (pg_temp.call_auth(
    'signup',
    '{"email": "direct-signup@example.com", "password": "password1"}'
  )).status,
  200,
  'signing up by calling Supabase Auth directly is refused'
);

select is(
  (
    select count(*)::integer
    from auth.users
    where email = 'direct-signup@example.com'
  ),
  0,
  'a refused Auth sign-up creates no account'
);

select isnt(
  (pg_temp.call_auth(
    'otp',
    '{"email": "magic-unknown@example.com", "create_user": true}'
  )).status,
  200,
  'a magic link for an unknown address is refused'
);

select is(
  (
    select count(*)::integer
    from auth.users
    where email = 'magic-unknown@example.com'
  ),
  0,
  'a refused magic link creates no account'
);

select * from finish();
rollback;

delete from auth.users
where email in (
  'direct-signup@example.com',
  'magic-unknown@example.com'
);
