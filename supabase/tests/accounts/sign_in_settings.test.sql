-- The sign-in settings in config.toml, tried by calling Supabase Auth as an app would.
-- Auth saves in its own connection, so a rollback doesn't remove the accounts made here.
-- They are deleted at the end, and at the start in case an earlier run stopped halfway.

delete from auth.users
where email in ('settings-7@example.com', 'settings-8@example.com', 'settings-64@example.com');

-- Auth signs in on another connection, so these accounts have to be committed first.
insert into auth.users (
  instance_id, id, aud, role, email, encrypted_password, email_confirmed_at,
  raw_app_meta_data, raw_user_meta_data, created_at, updated_at,
  confirmation_token, recovery_token, email_change, email_change_token_new
)
values
  (
    '00000000-0000-0000-0000-000000000000',
    '10000000-0000-4000-8000-000000000008',
    'authenticated', 'authenticated', 'settings-8@example.com',
    extensions.crypt(repeat('a', 8), extensions.gen_salt('bf')),
    now(),
    '{"provider": "email", "providers": ["email"], "created_by": "sign_up"}',
    '{"username": "settings8", "is_adult": true}',
    now(), now(), '', '', '', ''
  ),
  (
    '00000000-0000-0000-0000-000000000000',
    '10000000-0000-4000-8000-000000000064',
    'authenticated', 'authenticated', 'settings-64@example.com',
    extensions.crypt(repeat('a', 64), extensions.gen_salt('bf')),
    now(),
    '{"provider": "email", "providers": ["email"], "created_by": "sign_up"}',
    '{"username": "settings64", "is_adult": true}',
    now(), now(), '', '', '', ''
  );

insert into auth.identities (
  provider_id, user_id, provider, identity_data, last_sign_in_at, created_at, updated_at
)
values
  (
    '10000000-0000-4000-8000-000000000008',
    '10000000-0000-4000-8000-000000000008',
    'email',
    '{"sub": "10000000-0000-4000-8000-000000000008", "email": "settings-8@example.com", "email_verified": true}',
    now(), now(), now()
  ),
  (
    '10000000-0000-4000-8000-000000000064',
    '10000000-0000-4000-8000-000000000064',
    'email',
    '{"sub": "10000000-0000-4000-8000-000000000064", "email": "settings-64@example.com", "email_verified": true}',
    now(), now(), now()
  );

begin;
create extension if not exists http with schema extensions;
select plan(11);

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

create function pg_temp.record_auth(
  p_case_name text,
  p_path text,
  p_email text,
  p_password text
)
returns void
language plpgsql
set search_path = ''
as $$
declare
  v_answer extensions.http_response;
begin
  v_answer := pg_temp.call_auth(p_path, p_email, p_password);
  insert into pg_temp.answers (case_name, status, content_type, headers, content)
  values (
    p_case_name,
    v_answer.status,
    v_answer.content_type,
    v_answer.headers,
    v_answer.content
  );
end
$$;

create temporary table answers (
  case_name text primary key,
  status integer,
  content_type character varying,
  headers extensions.http_header[],
  content character varying
);

select pg_temp.record_auth('signup 7', 'signup', 'settings-7@example.com', repeat('a', 7));

select pg_temp.record_auth(
  'signin 8',
  'token?grant_type=password',
  'settings-8@example.com',
  repeat('a', 8)
);
select pg_temp.record_auth(
  'signin 64',
  'token?grant_type=password',
  'settings-64@example.com',
  repeat('a', 64)
);
select pg_temp.record_auth(
  'signin admin',
  'token?grant_type=password',
  'admin@example.com',
  'local-admin-only'
);

select isnt(
  (select status from answers where case_name = 'signup 7'), 200,
  'R-ACC-08: a password of 7 characters is refused'
);
select isnt(
  (select status from answers where case_name = 'signup 7'), 200,
  'signing up by calling Supabase Auth directly is refused'
);
select is(
  (select status from answers where case_name = 'signin 8'), 200,
  'R-ACC-08: a password of 8 characters of one kind is accepted'
);
select is(
  (select status from answers where case_name = 'signin 64'), 200,
  'R-ACC-08: a password of 64 characters is accepted'
);
select isnt(
  (select content::json ->> 'access_token' from answers where case_name = 'signin 8'),
  null,
  'R-ACC-02: a new account is signed in before its address is verified'
);
select is(
  (select status from answers where case_name = 'signin 8'), 200,
  'R-ACC-02: a new account can sign in before its address is verified'
);

-- Changing a password by calling Auth directly.

create function pg_temp.change_password(p_body json)
returns extensions.http_response
language sql
set search_path = ''
as $$
  select extensions.http((
    'PUT',
    'http://auth:9999/user',
    array[extensions.http_header(
      'Authorization',
      'Bearer ' || (
        select content::json ->> 'access_token'
        from pg_temp.answers
        where case_name = 'signin 8'
      )
    )],
    'application/json',
    p_body::text
  )::extensions.http_request)
$$;

select isnt(
  (pg_temp.change_password('{"password": "another-password"}')).status, 200,
  'R-ACC-22: a password is not changed without the current one'
);
select isnt(
  (pg_temp.change_password(
    '{"password": "another-password", "current_password": "wrong-password"}'
  )).status, 200,
  'R-ACC-22: a password is not changed with a wrong current one'
);
select is(
  (pg_temp.change_password(
    '{"password": "another-password", "current_password": "aaaaaaaa"}'
  )).status, 200,
  'R-ACC-22: a password is changed with the current one'
);

select is(
  (select status from answers where case_name = 'signin admin'), 200,
  'the invented Admin signs in locally'
);
select is(
  (select content::json -> 'user' -> 'app_metadata' ->> 'role' from answers where case_name = 'signin admin'),
  'admin',
  'the invented Admin has the Admin role'
);

select * from finish();
rollback;

delete from auth.users
where email in ('settings-7@example.com', 'settings-8@example.com', 'settings-64@example.com');
