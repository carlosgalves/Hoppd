-- Whether an email address is taken, ignoring case (R-ACC-02).

begin;
select plan(3);

insert into auth.users (
  instance_id, id, aud, role, email, encrypted_password, email_confirmed_at,
  raw_app_meta_data, raw_user_meta_data, created_at, updated_at,
  confirmation_token, recovery_token, email_change, email_change_token_new
)
values (
  '00000000-0000-0000-0000-000000000000',
  '10000000-0000-4000-8000-000000000002',
  'authenticated',
  'authenticated',
  'ana@example.com',
  extensions.crypt('password1', extensions.gen_salt('bf')),
  now(),
  '{"provider": "email", "providers": ["email"]}',
  '{"username": "ana_mail", "is_adult": true}',
  now(),
  now(),
  '', '', '', ''
);

set local role anon;
select throws_ok(
  $$ select public.email_is_taken('ana@example.com') $$,
  '42501',
  null,
  'a visitor cannot ask whether an address is taken'
);

reset role;
set local role service_role;

select is(
  public.email_is_taken('ANA@example.com'),
  true,
  'R-ACC-02: an address that differs only in case is taken'
);

select is(
  public.email_is_taken('livre@example.com'),
  false,
  'R-ACC-02: an unused address is free'
);

select * from finish();
rollback;
