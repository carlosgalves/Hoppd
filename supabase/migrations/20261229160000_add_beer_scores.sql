-- Averages of a verified beer (R-RAT-03 to R-RAT-05, R-RAT-07, R-RAT-08,
-- R-RAT-14, R-RAT-24). Apps only read them. A trigger keeps them in step with
-- ratings. Vessel averages are worked out when asked, and never stored.
-- Sync columns come later (#305).

create table public.beer_scores (
  beer_id uuid primary key references public.beers (id),
  overall numeric not null,
  aroma numeric not null,
  taste numeric not null,
  aftertaste numeric not null,
  ratings_count integer not null,
  raters_count integer not null,
  constraint beer_scores_counts_positive check (
    ratings_count > 0 and raters_count > 0 and raters_count <= ratings_count
  )
);

alter table public.beer_scores enable row level security;

create policy "Everyone reads beer scores"
on public.beer_scores for select to anon, authenticated
using (true);

revoke all on table public.beer_scores from anon, authenticated, service_role;
grant select on table public.beer_scores to anon, authenticated;

-- Recalculates one beer from exact values. Each person counts once (R-RAT-04).
create function public.recalculate_beer_scores(p_beer_id uuid)
returns void
language plpgsql
security definer
set search_path = ''
as $$
declare
  v_status public.submission_status;
  v_overall numeric;
  v_aroma numeric;
  v_taste numeric;
  v_aftertaste numeric;
  v_ratings_count integer;
  v_raters_count integer;
begin
  select beers.status into v_status
  from public.beers
  where beers.id = p_beer_id;

  if v_status is distinct from 'verified' then
    delete from public.beer_scores where beer_id = p_beer_id;
    return;
  end if;

  select
    avg(per_person.overall),
    avg(per_person.aroma),
    avg(per_person.taste),
    avg(per_person.aftertaste),
    sum(per_person.ratings_count)::integer,
    count(*)::integer
  into
    v_overall, v_aroma, v_taste, v_aftertaste, v_ratings_count, v_raters_count
  from (
    select
      avg(ratings.overall) as overall,
      avg(ratings.aroma) as aroma,
      avg(ratings.taste) as taste,
      avg(ratings.aftertaste) as aftertaste,
      count(*)::integer as ratings_count
    from public.ratings
    where ratings.beer_id = p_beer_id
    group by coalesce(ratings.user_id::text, ratings.anonymous_key::text)
  ) as per_person;

  if v_raters_count is null or v_raters_count = 0 then
    delete from public.beer_scores where beer_id = p_beer_id;
    return;
  end if;

  insert into public.beer_scores (
    beer_id, overall, aroma, taste, aftertaste, ratings_count, raters_count
  )
  values (
    p_beer_id, v_overall, v_aroma, v_taste, v_aftertaste,
    v_ratings_count, v_raters_count
  )
  on conflict (beer_id) do update set
    overall = excluded.overall,
    aroma = excluded.aroma,
    taste = excluded.taste,
    aftertaste = excluded.aftertaste,
    ratings_count = excluded.ratings_count,
    raters_count = excluded.raters_count;
end;
$$;

revoke all on function public.recalculate_beer_scores(uuid)
  from public, anon, authenticated, service_role;

create function public.ratings_refresh_beer_scores()
returns trigger
language plpgsql
security definer
set search_path = ''
as $$
begin
  if tg_op = 'DELETE' then
    perform public.recalculate_beer_scores(old.beer_id);
    return old;
  end if;

  perform public.recalculate_beer_scores(new.beer_id);
  if tg_op = 'UPDATE' and old.beer_id is distinct from new.beer_id then
    perform public.recalculate_beer_scores(old.beer_id);
  end if;
  return new;
end;
$$;

revoke all on function public.ratings_refresh_beer_scores()
  from public, anon, authenticated, service_role;

create trigger ratings_refresh_beer_scores
after insert or update or delete on public.ratings
for each row
execute function public.ratings_refresh_beer_scores();

-- Averages per vessel (R-RAT-05). Totals and counts only, never names.
create function public.get_beer_vessel_scores(p_beer_id uuid)
returns table (
  vessel_id uuid,
  overall numeric,
  aroma numeric,
  taste numeric,
  aftertaste numeric,
  ratings_count integer,
  raters_count integer
)
language sql
stable
security definer
set search_path = ''
as $$
  select
    per_vessel.vessel_id,
    avg(per_vessel.overall),
    avg(per_vessel.aroma),
    avg(per_vessel.taste),
    avg(per_vessel.aftertaste),
    sum(per_vessel.ratings_count)::integer,
    count(*)::integer
  from (
    select
      ratings.vessel_id,
      avg(ratings.overall) as overall,
      avg(ratings.aroma) as aroma,
      avg(ratings.taste) as taste,
      avg(ratings.aftertaste) as aftertaste,
      count(*)::integer as ratings_count
    from public.ratings
    join public.beers on beers.id = ratings.beer_id
    where ratings.beer_id = p_beer_id
      and beers.status = 'verified'
    group by
      ratings.vessel_id,
      coalesce(ratings.user_id::text, ratings.anonymous_key::text)
  ) as per_vessel
  left join public.vessels on vessels.id = per_vessel.vessel_id
  group by per_vessel.vessel_id, vessels.name_en
  order by per_vessel.vessel_id is null, vessels.name_en;
$$;

revoke all on function public.get_beer_vessel_scores(uuid)
  from public, anon, authenticated, service_role;
grant execute on function public.get_beer_vessel_scores(uuid)
  to anon, authenticated;
