-- Access tokens last an hour, and a renewed token loses the Admin role (R-BO-04).
-- Auth saves in its own connection, so these accounts are committed first.
-- The role is removed outside a transaction, or Auth waits on the locked row.

delete from auth.users
where email in (
  'admin-session@example.com'
);

insert into auth.users (
  instance_id, id, aud, role, email, encrypted_password, email_confirmed_at,
  raw_app_meta_data, raw_user_meta_data, created_at, updated_at,
  confirmation_token, recovery_token, email_change, email_change_token_new
)
values (
  '00000000-0000-0000-0000-000000000000',
  '25200000-0000-4000-8000-000000000088',
  'authenticated',
  'authenticated',
  'admin-session@example.com',
  extensions.crypt('local-admin-only', extensions.gen_salt('bf')),
  now(),
  '{"provider": "email", "providers": ["email"], "role": "admin"}',
  '{}',
  now(),
  now(),
  '', '', '', ''
);

insert into auth.identities (
  provider_id, user_id, provider, identity_data, last_sign_in_at, created_at, updated_at
)
values (
  '25200000-0000-4000-8000-000000000088',
  '25200000-0000-4000-8000-000000000088',
  'email',
  '{"sub": "25200000-0000-4000-8000-000000000088", "email": "admin-session@example.com", "email_verified": true}',
  now(), now(), now()
);

create extension if not exists http with schema extensions;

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

create function pg_temp.jwt_claims(p_token text)
returns json
language plpgsql
set search_path = ''
as $$
declare
  v_payload text;
begin
  v_payload := split_part(p_token, '.', 2);
  v_payload := translate(v_payload, '-_', '+/');
  while length(v_payload) % 4 <> 0 loop
    v_payload := v_payload || '=';
  end loop;
  return convert_from(decode(v_payload, 'base64'), 'utf8')::json;
end
$$;

create function pg_temp.is_admin_with_token(p_token text)
returns boolean
language plpgsql
set search_path = ''
as $$
declare
  v_claims json;
  v_is_admin boolean;
begin
  v_claims := pg_temp.jwt_claims(p_token);
  perform set_config('request.jwt.claims', v_claims::text, true);
  perform set_config('request.jwt.claim.sub', v_claims ->> 'sub', true);
  execute 'set local role authenticated';
  v_is_admin := public.caller_is_admin();
  execute 'reset role';
  return v_is_admin;
end
$$;

create temporary table signed_in as
select
  (
    pg_temp.call_auth(
      'token?grant_type=password',
      '{"email": "admin-session@example.com", "password": "local-admin-only"}'::json
    )
  ).content::json as body;

update auth.users
set raw_app_meta_data = raw_app_meta_data - 'role'
where id = '25200000-0000-4000-8000-000000000088';

create temporary table renewed as
select
  (
    pg_temp.call_auth(
      'token?grant_type=refresh_token',
      json_build_object(
        'refresh_token',
        (select body ->> 'refresh_token' from signed_in)
      )
    )
  ).content::json as body;

begin;
select plan(4);

select is(
  (select body ->> 'expires_in' from signed_in),
  '3600',
  'R-BO-04: access tokens expire after an hour'
);

select is(
  pg_temp.is_admin_with_token((select body ->> 'access_token' from signed_in)),
  true,
  'R-BO-02: an Admin token is allowed by the Admin check'
);

select is(
  pg_temp.is_admin_with_token((select body ->> 'access_token' from renewed)),
  false,
  'R-BO-04: after the role is removed, a renewed token is refused'
);

select is(
  (
    select raw_app_meta_data ->> 'role'
    from auth.users
    where id = '25200000-0000-4000-8000-000000000088'
  ),
  null,
  'the Admin role is gone from the account'
);

select * from finish();
rollback;

delete from auth.users
where email in (
  'admin-session@example.com'
);
