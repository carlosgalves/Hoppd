-- Email accounts are made only by the sign_up function, which sets
-- app_metadata.created_by. Direct Auth sign-up and magic links cannot.

create function public.refuse_direct_email_signup(event jsonb)
returns jsonb
language plpgsql
set search_path = ''
as $$
declare
  v_provider text;
  v_created_by text;
begin
  v_provider := event -> 'user' -> 'app_metadata' ->> 'provider';
  v_created_by := event -> 'user' -> 'app_metadata' ->> 'created_by';

  if v_provider = 'google' then
    return '{}'::jsonb;
  end if;

  if v_created_by = 'sign_up' then
    return '{}'::jsonb;
  end if;

  return jsonb_build_object(
    'error', jsonb_build_object(
      'http_code', 400,
      'message', 'invalid_request'
    )
  );
end;
$$;

grant usage on schema public to supabase_auth_admin;

grant execute
  on function public.refuse_direct_email_signup(jsonb)
  to supabase_auth_admin;

revoke execute
  on function public.refuse_direct_email_signup(jsonb)
  from public, anon, authenticated, service_role;
