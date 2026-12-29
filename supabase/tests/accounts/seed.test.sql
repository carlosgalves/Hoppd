-- Invented accounts in the seed, for development. Signing in shows whether an update
-- to Supabase breaks accounts made with SQL.

begin;
create extension if not exists http with schema extensions;
select plan(13);

create function pg_temp.sign_in(p_email text, p_password text)
returns extensions.http_response
language sql
set search_path = ''
as $$
  select extensions.http_post(
    'http://auth:9999/token?grant_type=password',
    json_build_object('email', p_email, 'password', p_password)::text,
    'application/json'
  )
$$;

create temporary table admin_answer as
select (pg_temp.sign_in('admin@example.com', 'local-admin-only')).*;

select is((select status from admin_answer), 200, 'the invented Admin signs in locally');
select is(
  (select content::json -> 'user' -> 'app_metadata' ->> 'role' from admin_answer),
  'admin',
  'the invented Admin has the Admin role'
);

select isnt(
  (pg_temp.sign_in(email, 'local-user-only')).content::json ->> 'access_token',
  null,
  email || ' gets a token with the password'
)
from unnest(array[
  'ana-local@example.com',
  'rui-local@example.com',
  'marta-local@example.com',
  'long-local@example.com',
  'nuno-local@example.com'
]) as seeded(email);

select is(
  (pg_temp.sign_in('ana-local@example.com', 'wrong-password')).status,
  400,
  'a seeded User is refused with a wrong password'
);

select results_eq(
  $$
    select profiles.username, account_settings.profile_visibility::text
    from public.profiles
    join public.account_settings on account_settings.user_id = profiles.id
    where profiles.id::text like '40000000-%'
    order by profiles.id
  $$,
  $$
    values
      ('Ana_Local', 'public'),
      ('rui.local', 'friends_only'),
      ('Marta_Local', 'private'),
      ('WWWWWWWWWWWWWWWWWWWW', 'public'),
      ('Nuno_Local', 'friends_only')
  $$,
  'the seed has public, friends only and private profiles'
);

select ok(
  exists (
    select 1 from public.profiles
    where id::text like '40000000-%'
      and not exists (select 1 from public.ratings where ratings.user_id = profiles.id)
  ),
  'the seed has a User without ratings'
);

select ok(
  exists (
    select 1 from public.profiles
    where id::text like '40000000-%' and char_length(username) = 20
  ),
  'the seed has a username of 20 characters'
);

select is(
  (
    select char_length(bio) from public.profile_details
    where user_id = '40000000-0000-4000-8000-000000000004'
  ),
  200,
  'the seed has a bio of 200 characters'
);

select ok(
  (
    select bio like '%<script>%' and bio like '%''%' and bio like '%"%' and bio like '%🍺%'
      and bio like '%ã%' and bio like E'%\n%' and bio ~ '[؀-ۿ]'
    from public.profile_details
    where user_id = '40000000-0000-4000-8000-000000000004'
  ),
  'the bio has HTML, quotes, an emoji, accents, a line break and right-to-left text'
);

select * from finish();
rollback;
