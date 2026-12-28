-- Whether a username is free, ignoring case, for someone who is signing up.

delete from public.request_counts where action = 'username_check';

begin;
select plan(9);

create function pg_temp.add_auth_user(p_id uuid, p_email text, p_username text)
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
    '{"provider": "email", "providers": ["email"]}',
    jsonb_build_object('username', p_username, 'is_adult', true),
    now(),
    now(),
    '', '', '', ''
  );
end
$$;

select pg_temp.add_auth_user(
  '10000000-0000-4000-8000-000000000001',
  'ana@example.com',
  'Ana_Porto'
);

set local role anon;

select is(
  public.username_is_free('livre_nome'),
  true,
  'R-ACC-05: a free username is free'
);

select is(
  public.username_is_free('ana_porto'),
  false,
  'R-ACC-05: a username that differs only in case is taken'
);

select is(
  public.username_is_free('Ana_Porto'),
  false,
  'R-ACC-05: the same username is taken'
);

select is(
  public.username_is_free('admin'),
  false,
  'R-ACC-32: a reserved username is not free'
);

select is(
  public.username_is_free('hoppd'),
  false,
  'R-ACC-32: hoppd is not free'
);

select is(
  public.username_is_free('abcd'),
  false,
  'R-ACC-05: a username of 4 characters is not free'
);

select is(
  public.username_is_free('bad name'),
  false,
  'R-ACC-05: a username with a space is not free'
);

reset role;
set local role authenticated;

select is(
  public.username_is_free('livre_nome'),
  true,
  'R-ACC-05: a signed-in caller can also ask whether a username is free'
);

reset role;
delete from public.request_counts where action = 'username_check';
set local role anon;

select throws_ok(
  $$
    select public.username_is_free('livre_nome')
    from generate_series(1, 61)
  $$,
  'P0001',
  'too_many_attempts',
  'R-ACC-10: too many username checks are refused for a while'
);

select * from finish();
rollback;
