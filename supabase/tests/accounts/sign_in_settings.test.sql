-- The sign-in settings in config.toml, tried by calling Supabase Auth as an app would.
-- Auth saves in its own connection, so a rollback doesn't remove the accounts made here.
-- They are deleted at the end, and at the start in case an earlier run stopped halfway.

delete from auth.users
where email in ('settings-7@example.com', 'settings-8@example.com', 'settings-64@example.com');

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
select pg_temp.record_auth('signup 8', 'signup', 'settings-8@example.com', repeat('a', 8));
select pg_temp.record_auth('signup 64', 'signup', 'settings-64@example.com', repeat('a', 64));
select pg_temp.record_auth(
  'signin 8',
  'token?grant_type=password',
  'settings-8@example.com',
  repeat('a', 8)
);
select pg_temp.record_auth(
  'signin admin',
  'token?grant_type=password',
  'admin@example.com',
  'local-admin-only'
);

select is(
  (select status from answers where case_name = 'signup 7'), 422,
  'R-ACC-08: a password of 7 characters is refused'
);
select is(
  (select content::json ->> 'error_code' from answers where case_name = 'signup 7'),
  'weak_password',
  'R-ACC-08: it is refused because of the password'
);
select is(
  (select status from answers where case_name = 'signup 8'), 200,
  'R-ACC-08: a password of 8 characters of one kind is accepted'
);
select is(
  (select status from answers where case_name = 'signup 64'), 200,
  'R-ACC-08: a password of 64 characters is accepted'
);
select isnt(
  (select content::json ->> 'access_token' from answers where case_name = 'signup 8'),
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
