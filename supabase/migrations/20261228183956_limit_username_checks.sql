-- Checking a username is limited per hour for each address (NFR-06).

create or replace function public.username_is_free(p_username text)
returns boolean
language plpgsql
security definer
set search_path = ''
as $$
declare
  v_headers json;
  v_address text;
begin
  begin
    v_headers := current_setting('request.headers', true)::json;
  exception
    when others then
      v_headers := '{}'::json;
  end;

  v_address := coalesce(
    nullif(split_part(coalesce(v_headers ->> 'x-forwarded-for', ''), ',', 1), ''),
    nullif(v_headers ->> 'cf-connecting-ip', ''),
    'unknown'
  );

  if not public.claim_request('username_check', v_address, 60) then
    raise exception 'too_many_attempts' using errcode = 'P0001';
  end if;

  return
    p_username ~ '^[A-Za-z0-9][A-Za-z0-9_.]{4,19}$'
    and lower(p_username) not in ('admin', 'hoppd')
    and not exists (
      select 1
      from public.profiles
      where lower(username) = lower(p_username)
    );
end;
$$;
