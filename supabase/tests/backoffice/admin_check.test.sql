-- The Admin check reads the role from the session token (R-BO-02, NFR-01).

begin;
select plan(10);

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

create function pg_temp.as_visitor()
returns void
language plpgsql
set search_path = ''
as $$
begin
  execute 'reset role';
  perform set_config('request.jwt.claims', '{"role":"anon"}', true);
  perform set_config('request.jwt.claim.sub', '', true);
  execute 'set local role anon';
end
$$;

create function pg_temp.as_user(p_id uuid, p_admin boolean default false)
returns void
language plpgsql
set search_path = ''
as $$
begin
  execute 'reset role';
  perform set_config(
    'request.jwt.claims',
    json_build_object(
      'sub', p_id::text,
      'role', 'authenticated',
      'aud', 'authenticated',
      'app_metadata', case
        when p_admin then json_build_object('role', 'admin')
        else json_build_object()
      end
    )::text,
    true
  );
  perform set_config('request.jwt.claim.sub', p_id::text, true);
  execute 'set local role authenticated';
end
$$;

select pg_temp.add_auth_user(
  '25200000-0000-4000-8000-000000000001',
  'ana-admin-check@example.com',
  'Ana_Admin'
);
select pg_temp.add_auth_user(
  '25200000-0000-4000-8000-000000000002',
  'unfinished-admin-check@example.com',
  null
);
select pg_temp.add_auth_user(
  '25200000-0000-4000-8000-000000000099',
  'admin-check@example.com',
  null,
  'admin'
);

select pg_temp.as_visitor();
select is(
  public.caller_is_admin(),
  false,
  'R-BO-02: a visitor is refused by the Admin check'
);

reset role;
select pg_temp.as_user('25200000-0000-4000-8000-000000000001');
select is(
  public.caller_is_admin(),
  false,
  'R-BO-02: a User is refused by the Admin check'
);
select is(
  public.caller_is_admin(),
  false,
  'NFR-01: a User calling the Admin check directly is refused'
);

reset role;
select pg_temp.as_user('25200000-0000-4000-8000-000000000002');
select is(
  public.caller_is_admin(),
  false,
  'R-BO-02: an unfinished account is refused by the Admin check'
);

reset role;
select pg_temp.as_user('25200000-0000-4000-8000-000000000099', true);
select is(
  public.caller_is_admin(),
  true,
  'R-BO-02: an Admin is allowed by the Admin check'
);

reset role;
create temporary table admin_check_before as
select count(*) as profiles from public.profiles;

reset role;
select pg_temp.as_user('25200000-0000-4000-8000-000000000001');
select public.caller_is_admin();
reset role;
select is(
  (select count(*) from public.profiles),
  (select profiles from admin_check_before),
  'US-BO-01, 01.3: a User calling the Admin check changes nothing'
);

select is(
  (
    select prosecdef
    from pg_proc
    join pg_namespace on pg_namespace.oid = pg_proc.pronamespace
    where nspname = 'public' and proname = 'caller_is_admin'
  ),
  false,
  'the Admin check runs with the caller''s rights'
);

select ok(
  has_function_privilege('anon', 'public.caller_is_admin()', 'execute'),
  'a visitor may call the Admin check'
);
select ok(
  has_function_privilege('authenticated', 'public.caller_is_admin()', 'execute'),
  'a signed-in caller may call the Admin check'
);

select is(
  (
    select count(*)::integer
    from public.profiles
    where id = '25200000-0000-4000-8000-000000000002'
  ),
  0,
  'the unfinished account has no profile'
);

select * from finish();
rollback;
