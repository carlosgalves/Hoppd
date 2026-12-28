-- Profiles, their details and account settings. A new email account gets all three
-- in the same transaction as the row in auth.users (R-ACC-07).

create type public.visibility as enum ('public', 'friends_only', 'private');

create function public.set_sync_xid()
returns trigger
language plpgsql
set search_path = ''
as $$
begin
  new.sync_xid := pg_catalog.pg_current_xact_id();
  return new;
end;
$$;

create table public.profiles (
  id uuid primary key references auth.users (id) on delete cascade,
  username text not null,
  avatar_name text,
  sync_xid xid8 not null default pg_catalog.pg_current_xact_id(),
  constraint profiles_username_length check (char_length(username) between 5 and 20),
  constraint profiles_username_format check (username ~ '^[A-Za-z0-9][A-Za-z0-9_.]{4,19}$'),
  constraint profiles_username_not_reserved check (lower(username) not in ('admin', 'hoppd'))
);

create unique index profiles_username_lower_idx on public.profiles (lower(username));
create index profiles_sync_xid_idx on public.profiles (sync_xid);

create trigger profiles_set_sync_xid
before insert or update on public.profiles
for each row
execute function public.set_sync_xid();

create table public.profile_details (
  user_id uuid primary key references public.profiles (id) on delete cascade,
  bio text,
  sync_xid xid8 not null default pg_catalog.pg_current_xact_id(),
  constraint profile_details_bio_length check (bio is null or char_length(bio) <= 200)
);

create index profile_details_sync_xid_idx on public.profile_details (sync_xid);

create trigger profile_details_set_sync_xid
before insert or update on public.profile_details
for each row
execute function public.set_sync_xid();

create table public.account_settings (
  user_id uuid primary key references public.profiles (id) on delete cascade,
  profile_visibility public.visibility not null default 'friends_only',
  signed_up_at timestamptz not null default now(),
  adult_declared_at timestamptz not null,
  email_verified_at timestamptz,
  policy_version_seen text,
  sync_xid xid8 not null default pg_catalog.pg_current_xact_id()
);

create index account_settings_sync_xid_idx on public.account_settings (sync_xid);

create trigger account_settings_set_sync_xid
before insert or update on public.account_settings
for each row
execute function public.set_sync_xid();

create function public.caller_has_profile()
returns boolean
language sql
stable
security definer
set search_path = ''
as $$
  select exists (
    select 1
    from public.profiles
    where id = (select auth.uid())
  );
$$;

create function public.can_see_full_profile(p_user_id uuid)
returns boolean
language sql
stable
security definer
set search_path = ''
as $$
  select
    p_user_id = (select auth.uid())
    or exists (
      select 1
      from public.account_settings
      where user_id = p_user_id
        and profile_visibility = 'public'
    );
$$;

create function public.can_list_profile(p_user_id uuid)
returns boolean
language sql
stable
security definer
set search_path = ''
as $$
  select
    public.caller_has_profile()
    or public.can_see_full_profile(p_user_id);
$$;

create function public.create_profile_for_new_user()
returns trigger
language plpgsql
security definer
set search_path = ''
as $$
declare
  v_username text;
  v_is_adult boolean;
begin
  -- An Admin is not a User (ADR 0006).
  if new.raw_app_meta_data ->> 'role' = 'admin' then
    return new;
  end if;

  v_username := new.raw_user_meta_data ->> 'username';
  -- Unfinished Google accounts have no username yet (R-ACC-12).
  if v_username is null or v_username = '' then
    return new;
  end if;

  v_is_adult := coalesce((new.raw_user_meta_data ->> 'is_adult')::boolean, false);
  if not v_is_adult then
    raise exception 'not_adult' using errcode = '23514';
  end if;

  insert into public.profiles (id, username)
  values (new.id, v_username);

  insert into public.profile_details (user_id)
  values (new.id);

  insert into public.account_settings (user_id, adult_declared_at)
  values (new.id, now());

  return new;
end;
$$;

create trigger users_create_profile
after insert on auth.users
for each row
execute function public.create_profile_for_new_user();

alter table public.profiles enable row level security;
alter table public.profile_details enable row level security;
alter table public.account_settings enable row level security;

create policy "Users and visitors read listed profiles"
on public.profiles
for select
to anon, authenticated
using (public.can_list_profile(id));

create policy "Users change their own profile"
on public.profiles
for update
to authenticated
using (id = (select auth.uid()) and public.caller_has_profile())
with check (id = (select auth.uid()) and public.caller_has_profile());

create policy "Whoever may see the full profile reads its details"
on public.profile_details
for select
to anon, authenticated
using (public.can_see_full_profile(user_id));

create policy "Users change their own profile details"
on public.profile_details
for update
to authenticated
using (user_id = (select auth.uid()) and public.caller_has_profile())
with check (user_id = (select auth.uid()) and public.caller_has_profile());

create policy "Users read their own account settings"
on public.account_settings
for select
to authenticated
using (user_id = (select auth.uid()) and public.caller_has_profile());

create policy "Users change their own account settings"
on public.account_settings
for update
to authenticated
using (user_id = (select auth.uid()) and public.caller_has_profile())
with check (user_id = (select auth.uid()) and public.caller_has_profile());

revoke all on table public.profiles from anon, authenticated, service_role;
revoke all on table public.profile_details from anon, authenticated, service_role;
revoke all on table public.account_settings from anon, authenticated, service_role;

grant select on table public.profiles to anon, authenticated;
grant update (username, avatar_name) on table public.profiles to authenticated;

grant select on table public.profile_details to anon, authenticated;
grant update (bio) on table public.profile_details to authenticated;

grant select on table public.account_settings to authenticated;
grant update (profile_visibility, policy_version_seen) on table public.account_settings to authenticated;

revoke all on function public.set_sync_xid() from public, anon, authenticated, service_role;
revoke all on function public.create_profile_for_new_user() from public, anon, authenticated, service_role;

grant execute on function public.caller_has_profile() to anon, authenticated;
grant execute on function public.can_see_full_profile(uuid) to anon, authenticated;
grant execute on function public.can_list_profile(uuid) to anon, authenticated;
