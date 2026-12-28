-- Invented beers in the seed, for development.

begin;
select plan(8);

select ok(
  exists (
    select 1 from public.beers
    where display_name = 'Pier Pils' and style_id is not null
  ),
  'the seed has a beer with a style'
);

select ok(
  exists (
    select 1 from public.beers
    where display_name = 'Harbour Lager' and style_id is null
  ),
  'the seed has a beer without a style'
);

select ok(
  exists (select 1 from public.beers where display_name = 'Pier Pils' and ibu is not null)
  and exists (select 1 from public.beers where display_name = 'Harbour Lager' and ibu is null),
  'the seed has beers with and without an IBU'
);

select ok(
  exists (
    select 1 from public.beers
    where display_name = 'Pier Pils' and description_en is not null
  )
  and exists (
    select 1 from public.beers
    where display_name = 'Harbour Lager' and description_en is null and description_pt is null
  ),
  'the seed has beers with and without a description'
);

select ok(
  exists (
    select 1
    from public.beer_collaborators
    join public.beers on beers.id = beer_collaborators.beer_id
    where beers.display_name = 'Shared Saison'
  ),
  'the seed has a beer with a collaborating brewery'
);

select ok(
  exists (
    select 1 from public.beers
    where display_name = 'Clear Morning'
      and description_en is null
      and description_pt is not null
  ),
  'the seed has a beer with a pt-PT description'
);

select ok(
  exists (select 1 from public.beers where display_name = 'Clear Morning' and abv = 0),
  'the seed has a beer with an ABV of 0'
);

select ok(
  exists (
    select 1 from public.beers
    where char_length(display_name) > 50
  ),
  'the seed has a beer with a very long name'
);

select * from finish();
rollback;
