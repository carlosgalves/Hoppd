-- Invented ratings in the seed, for development.

begin;
select plan(13);

create temporary view seeded as
select
  ratings.id, beers.display_name as beer, beers.status, profiles.username,
  ratings.aroma, ratings.taste, ratings.aftertaste, round(ratings.overall, 2) as overall,
  vessels.name_en as vessel, ratings.tasted_on, ratings.created_at,
  account_settings.signed_up_at
from public.ratings
join public.beers on beers.id = ratings.beer_id
join public.profiles on profiles.id = ratings.user_id
join public.account_settings on account_settings.user_id = profiles.id
left join public.vessels on vessels.id = ratings.vessel_id
where ratings.id::text like '50000000-%';

select results_eq(
  $$
    select username, aroma, taste, aftertaste, overall, vessel
    from seeded
    where beer = 'Shared Saison'
    order by username collate "C", created_at
  $$,
  $$
    values
      ('Ana_Local', 4.0, 4.5, 4.0, 4.17, 'Bottle'),
      ('Ana_Local', 3.0, 3.5, 3.0, 3.17, 'Can'),
      ('rui.local', 5.0, 4.0, 4.5, 4.50, 'Bottle')
  $$,
  'the seed has the worked example: three ratings from two people'
);

select results_eq(
  $$
    select username, count(*)::integer from seeded
    where beer = 'Pier Pils'
    group by username
    order by username collate "C"
  $$,
  $$ values ('Ana_Local', 8), ('Marta_Local', 1), ('WWWWWWWWWWWWWWWWWWWW', 1), ('rui.local', 2) $$,
  'the seed has a beer with many ratings, several by one person'
);

select results_eq(
  $$ select username, vessel from seeded where beer = 'Clear Morning' $$,
  $$ values ('Marta_Local', null::text) $$,
  'the seed has a beer whose only rating has no vessel and a private author'
);

select ok(
  exists (
    select 1 from public.beers
    where display_name = 'Harbour Lager'
      and not exists (select 1 from public.ratings where ratings.beer_id = beers.id)
  ),
  'the seed has a verified beer without ratings'
);

select results_eq(
  $$
    select distinct vessel from seeded
    where beer = 'Pier Pils'
    order by vessel nulls last
  $$,
  $$ values ('Bottle'), ('Can'), ('Draft'), (null) $$,
  'a beer has ratings from each vessel, and some without one'
);

select ok(
  exists (
    select 1 from seeded
    where beer = 'Pier Pils' and aroma = 0.5 and taste = 0.5 and aftertaste = 0.5
  ),
  'the seed has the lowest scores'
);

select ok(
  exists (
    select 1 from seeded
    where char_length(beer) > 50 and char_length(username) = 20
      and aroma = 5 and taste = 5 and aftertaste = 5
  ),
  'the seed has the highest scores, with a long beer name and a long username'
);

select ok(
  exists (
    select 1
    from seeded as earlier
    join seeded as later on later.username = earlier.username and later.beer = earlier.beer
    where earlier.username = 'Ana_Local'
      and later.created_at > earlier.created_at
      and later.tasted_on < earlier.tasted_on
  ),
  'a rating was added after another, but tasted before it'
);

select is_empty(
  $$ select id from seeded where status <> 'verified' $$,
  'no pending or rejected beer has a seeded rating'
);

select is_empty(
  $$
    select id from seeded
    where created_at > now()
      or tasted_on > (created_at at time zone 'UTC')::date
      or tasted_on <= (signed_up_at at time zone 'UTC')::date
      or created_at <= signed_up_at
  $$,
  'no seeded rating is in the future, or from before its author signed up'
);

select is(
  (select count(distinct created_at) from seeded),
  (select count(*) from seeded),
  'no two seeded ratings were added at the same moment'
);

select results_eq(
  $$
    select round(beer_scores.overall, 2), beer_scores.ratings_count, beer_scores.raters_count
    from public.beer_scores
    join public.beers on beers.id = beer_scores.beer_id
    where beers.display_name = 'Shared Saison'
  $$,
  $$ values (4.08::numeric, 3, 2) $$,
  'the seed fills the worked example averages: 4.08 from 3 ratings by 2 people'
);

select is_empty(
  $$
    select beer_scores.beer_id
    from public.beer_scores
    join public.beers on beers.id = beer_scores.beer_id
    where beers.display_name = 'Harbour Lager'
  $$,
  'a seeded beer nobody rated has no averages'
);

select * from finish();
rollback;
