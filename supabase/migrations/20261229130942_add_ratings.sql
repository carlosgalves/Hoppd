-- Ratings, and the changes that were already applied (ADR 0020). Apps only read
-- them: rate_beer writes both. Sync columns come later (#306).

create table public.ratings (
  id uuid primary key,
  beer_id uuid not null references public.beers (id),
  -- R-RAT-46: no "on delete", so that deleting an account has to anonymise its
  -- ratings first, instead of losing them.
  user_id uuid references public.profiles (id),
  anonymous_key uuid,
  aroma numeric not null,
  taste numeric not null,
  aftertaste numeric not null,
  -- R-RAT-07: the exact value. It is rounded only when shown.
  overall numeric not null generated always as ((aroma + taste + aftertaste) / 3) stored,
  vessel_id uuid references public.vessels (id),
  tasted_on date,
  created_at timestamptz default now(),
  constraint ratings_aroma_in_half_steps check (aroma between 0.5 and 5 and aroma * 2 = trunc(aroma * 2)),
  constraint ratings_taste_in_half_steps check (taste between 0.5 and 5 and taste * 2 = trunc(taste * 2)),
  constraint ratings_aftertaste_in_half_steps check (
    aftertaste between 0.5 and 5 and aftertaste * 2 = trunc(aftertaste * 2)
  ),
  constraint ratings_tasted_on_is_a_day check (isfinite(tasted_on)),
  -- R-RAT-46, R-RAT-47
  constraint ratings_user_or_anonymous check (
    (
      user_id is not null and tasted_on is not null and created_at is not null
      and anonymous_key is null
    )
    or (
      user_id is null and tasted_on is null and created_at is null
      and anonymous_key is not null
    )
  )
);

create index ratings_beer_id_idx on public.ratings (beer_id);
create index ratings_user_id_beer_id_idx on public.ratings (user_id, beer_id);
create index ratings_vessel_id_idx on public.ratings (vessel_id);

create table public.applied_changes (
  user_id uuid not null references public.profiles (id) on delete cascade,
  change_id uuid not null,
  applied_at timestamptz not null default now(),
  primary key (user_id, change_id)
);

alter table public.ratings enable row level security;
alter table public.applied_changes enable row level security;

create policy "Users read their own ratings"
on public.ratings for select to authenticated
using (user_id = (select auth.uid()) and (select public.caller_has_profile()));

create policy "Nobody reads applied changes"
on public.applied_changes for select to anon, authenticated
using (false);

revoke all on table public.ratings from anon, authenticated, service_role;
revoke all on table public.applied_changes from anon, authenticated, service_role;

-- Without anonymous_key, which nobody reads.
grant select (
  id, beer_id, user_id, aroma, taste, aftertaste, overall, vessel_id, tasted_on, created_at
) on table public.ratings to authenticated;
