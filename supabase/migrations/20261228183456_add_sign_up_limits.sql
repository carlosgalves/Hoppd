-- Hourly limits for sign-up (NFR-06) and whether an email address is taken.

create table public.request_counts (
  action text not null,
  address text not null,
  window_start timestamptz not null,
  count integer not null default 0,
  primary key (action, address, window_start)
);

alter table public.request_counts enable row level security;

create policy "Nobody reads request counts"
on public.request_counts
for select
to anon, authenticated
using (false);

create function public.claim_request(
  p_action text,
  p_address text,
  p_limit integer
)
returns boolean
language plpgsql
security definer
set search_path = ''
as $$
declare
  v_window timestamptz := date_trunc('hour', now());
  v_count integer;
begin
  insert into public.request_counts (action, address, window_start, count)
  values (p_action, p_address, v_window, 1)
  on conflict (action, address, window_start)
  do update set count = public.request_counts.count + 1
  returning count into v_count;

  return v_count <= p_limit;
end;
$$;

create function public.email_is_taken(p_email text)
returns boolean
language sql
stable
security definer
set search_path = ''
as $$
  select exists (
    select 1
    from auth.users
    where lower(email) = lower(p_email)
  );
$$;

revoke all on table public.request_counts from anon, authenticated, service_role;
revoke all on function public.claim_request(text, text, integer)
  from public, anon, authenticated;
revoke all on function public.email_is_taken(text)
  from public, anon, authenticated;

grant execute on function public.claim_request(text, text, integer) to service_role;
grant execute on function public.email_is_taken(text) to service_role;
