-- Invented local data only.

-- The local Admin: admin@example.com, with the password "local-admin-only". Production has its own,
-- made by hand (ADR 0006). Auth can't read these text columns when they are null.
with new_admin as (
  insert into auth.users (
    instance_id, id, aud, role, email, encrypted_password, email_confirmed_at,
    raw_app_meta_data, raw_user_meta_data, created_at, updated_at,
    confirmation_token, recovery_token, email_change, email_change_token_new
  )
  values (
    '00000000-0000-0000-0000-000000000000',
    '00000000-0000-4000-8000-000000000001',
    'authenticated',
    'authenticated',
    'admin@example.com',
    extensions.crypt('local-admin-only', extensions.gen_salt('bf')),
    now(),
    '{"provider": "email", "providers": ["email"], "role": "admin"}',
    '{}',
    now(),
    now(),
    '', '', '', ''
  )
  returning id, email
)
insert into auth.identities (
  provider_id, user_id, provider, identity_data, last_sign_in_at, created_at, updated_at
)
select
  id::text, id, 'email',
  jsonb_build_object('sub', id::text, 'email', email, 'email_verified', true),
  now(), now(), now()
from new_admin;
