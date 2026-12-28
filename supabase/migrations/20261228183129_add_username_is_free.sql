-- Says whether a username can be used, ignoring case (R-ACC-05, R-ACC-32).
-- Runs with the owner's rights so that a visitor learns that a friends-only
-- username is taken, without seeing that profile.

create function public.username_is_free(p_username text)
returns boolean
language sql
stable
security definer
set search_path = ''
as $$
  select
    p_username ~ '^[A-Za-z0-9][A-Za-z0-9_.]{4,19}$'
    and lower(p_username) not in ('admin', 'hoppd')
    and not exists (
      select 1
      from public.profiles
      where lower(username) = lower(p_username)
    );
$$;

revoke all on function public.username_is_free(text) from public, anon, authenticated, service_role;
grant execute on function public.username_is_free(text) to anon, authenticated, service_role;
