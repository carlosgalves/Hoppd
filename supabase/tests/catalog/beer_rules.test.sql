-- Catalog rules that involve beers, breweries, tags and deleting.

begin;
select plan(21);

create function pg_temp.country_id(p_code text)
returns uuid
language sql
set search_path = ''
as $$
  select id from public.countries where code = p_code
$$;

create function pg_temp.family_id(p_name text)
returns uuid
language sql
set search_path = ''
as $$
  select id from public.families where name_en = p_name
$$;

create function pg_temp.style_id(p_name text)
returns uuid
language sql
set search_path = ''
as $$
  select id from public.styles where name_en = p_name
$$;

insert into public.breweries (id, display_name, country_id, status)
values
  ('21000000-0000-4000-8000-000000000001', 'Rule Brewery', pg_temp.country_id('PT'), 'verified'),
  ('21000000-0000-4000-8000-000000000002', 'Pending Brewery', pg_temp.country_id('PT'), 'pending'),
  ('21000000-0000-4000-8000-000000000003', 'Other Brewery', pg_temp.country_id('DE'), 'verified');

insert into public.beers (
  id, display_name, brewery_id, family_id, style_id, country_id, abv, status
)
values (
  '31000000-0000-4000-8000-000000000001',
  'Rule Pils',
  '21000000-0000-4000-8000-000000000001',
  pg_temp.family_id('Pale Lager'),
  pg_temp.style_id('Pilsner'),
  pg_temp.country_id('PT'),
  5.0,
  'verified'
);

select lives_ok(
  $$
    insert into public.beers (
      display_name, brewery_id, family_id, country_id, abv, status
    ) values (
      'No Style Lager',
      '21000000-0000-4000-8000-000000000001',
      pg_temp.family_id('Pale Lager'),
      pg_temp.country_id('PT'),
      4.5,
      'verified'
    )
  $$,
  'R-CAT-02: a beer without a style is accepted'
);

select throws_ok(
  $$
    insert into public.beers (
      display_name, brewery_id, family_id, style_id, country_id, abv, status
    ) values (
      'Wrong Family',
      '21000000-0000-4000-8000-000000000001',
      pg_temp.family_id('Stout'),
      pg_temp.style_id('Pilsner'),
      pg_temp.country_id('PT'),
      5.0,
      'verified'
    )
  $$,
  '23503',
  null,
  'R-CAT-02: a beer family that is not the style''s main family is refused'
);

update public.styles
set main_family_id = pg_temp.family_id('Amber Lager')
where name_en = 'Pilsner';

select is(
  (
    select families.name_en
    from public.beers
    join public.families on families.id = beers.family_id
    where beers.id = '31000000-0000-4000-8000-000000000001'
  ),
  'Amber Lager',
  'R-CAT-02: moving a style moves its beers'
);

update public.styles
set main_family_id = pg_temp.family_id('Pale Lager')
where name_en = 'Pilsner';

select throws_ok(
  $$
    insert into public.beer_collaborators (beer_id, brewery_id)
    values (
      '31000000-0000-4000-8000-000000000001',
      '21000000-0000-4000-8000-000000000001'
    )
  $$,
  '23514',
  null,
  'R-CAT-09: the main brewery cannot also be a collaborating one'
);

insert into public.beer_collaborators (beer_id, brewery_id)
values (
  '31000000-0000-4000-8000-000000000001',
  '21000000-0000-4000-8000-000000000003'
);

select throws_ok(
  $$
    update public.beers
    set brewery_id = '21000000-0000-4000-8000-000000000003'
    where id = '31000000-0000-4000-8000-000000000001'
  $$,
  '23514',
  null,
  'R-CAT-09: a collaborating brewery cannot become the main one'
);

select throws_ok(
  $$
    insert into public.beers (
      display_name, brewery_id, family_id, country_id, abv, status
    ) values (
      'Too Soon',
      '21000000-0000-4000-8000-000000000002',
      pg_temp.family_id('Pale Lager'),
      pg_temp.country_id('PT'),
      5.0,
      'verified'
    )
  $$,
  '23514',
  null,
  'R-CAT-13: a beer cannot be verified while its main brewery is not'
);

insert into public.beers (
  id, display_name, brewery_id, family_id, country_id, abv, status
)
values (
  '31000000-0000-4000-8000-000000000002',
  'Waiting Beer',
  '21000000-0000-4000-8000-000000000001',
  pg_temp.family_id('Pale Lager'),
  pg_temp.country_id('PT'),
  5.0,
  'pending'
);

insert into public.beer_collaborators (beer_id, brewery_id)
values (
  '31000000-0000-4000-8000-000000000002',
  '21000000-0000-4000-8000-000000000002'
);

select throws_ok(
  $$
    update public.beers
    set status = 'verified'
    where id = '31000000-0000-4000-8000-000000000002'
  $$,
  '23514',
  null,
  'R-CAT-13: a beer cannot be verified while a collaborating brewery is not'
);

insert into public.tags (id, kind, name_en)
values ('41000000-0000-4000-8000-000000000001', 'review', 'Easy to drink');

select throws_ok(
  $$
    insert into public.beer_property_tags (beer_id, tag_id)
    values (
      '31000000-0000-4000-8000-000000000001',
      '41000000-0000-4000-8000-000000000001'
    )
  $$,
  '23514',
  null,
  'R-CAT-03: a review tag cannot be put on a beer'
);

select throws_ok(
  $$
    insert into public.beers (
      display_name, brewery_id, family_id, country_id, abv, status
    ) values (
      'Too Strong',
      '21000000-0000-4000-8000-000000000001',
      pg_temp.family_id('Pale Lager'),
      pg_temp.country_id('PT'),
      100.1,
      'verified'
    )
  $$,
  '23514',
  null,
  'an ABV above 100 is refused'
);

select throws_ok(
  $$
    insert into public.beers (
      display_name, brewery_id, family_id, country_id, abv, status
    ) values (
      'Below Zero',
      '21000000-0000-4000-8000-000000000001',
      pg_temp.family_id('Pale Lager'),
      pg_temp.country_id('PT'),
      -0.1,
      'verified'
    )
  $$,
  '23514',
  null,
  'an ABV below 0 is refused'
);

select lives_ok(
  $$
    insert into public.beers (
      display_name, brewery_id, family_id, country_id, abv, status
    ) values (
      'Alcohol Free',
      '21000000-0000-4000-8000-000000000001',
      pg_temp.family_id('Pale Lager'),
      pg_temp.country_id('PT'),
      0,
      'verified'
    )
  $$,
  'an ABV of 0 is accepted'
);

select throws_ok(
  $$
    insert into public.beers (
      display_name, brewery_id, family_id, country_id, abv, ibu, status
    ) values (
      'Negative IBU',
      '21000000-0000-4000-8000-000000000001',
      pg_temp.family_id('Pale Lager'),
      pg_temp.country_id('PT'),
      5.0,
      -1,
      'verified'
    )
  $$,
  '23514',
  null,
  'a negative IBU is refused'
);

select throws_ok(
  $$
    update public.styles
    set abv_min = 8, abv_max = 4
    where name_en = 'Pilsner'
  $$,
  '23514',
  null,
  'a range with its limits swapped is refused'
);

select throws_ok(
  $$
    update public.breweries
    set website = 'javascript:alert(1)'
    where id = '21000000-0000-4000-8000-000000000001'
  $$,
  '23514',
  null,
  'a website that starts with javascript: is refused'
);

select throws_ok(
  $$ delete from public.families where name_en = 'Pale Lager' $$,
  '23503',
  null,
  'R-CAT-25: a family in use cannot be deleted'
);

select throws_ok(
  $$ delete from public.styles where name_en = 'Pilsner' $$,
  '23503',
  null,
  'R-CAT-25: a style in use cannot be deleted'
);

select throws_ok(
  $$ delete from public.breweries where id = '21000000-0000-4000-8000-000000000001' $$,
  '23503',
  null,
  'R-CAT-25: a brewery in use cannot be deleted'
);

select throws_ok(
  $$ delete from public.countries where code = 'PT' $$,
  '23503',
  null,
  'R-CAT-25: a country in use cannot be deleted'
);

insert into public.beer_vessels (beer_id, vessel_id)
select '31000000-0000-4000-8000-000000000001', id
from public.vessels where name_en = 'Bottle';

insert into public.beer_property_tags (beer_id, tag_id)
select '31000000-0000-4000-8000-000000000001', id
from public.tags where name_en = 'Smoked';

insert into public.barcodes (number, beer_id, status)
values ('12345678', '31000000-0000-4000-8000-000000000001', 'approved');

select throws_ok(
  $$ delete from public.vessels where name_en = 'Bottle' $$,
  '23503',
  null,
  'R-CAT-25: a vessel in use cannot be deleted'
);

select throws_ok(
  $$ delete from public.tags where name_en = 'Smoked' $$,
  '23503',
  null,
  'R-CAT-25: a tag in use cannot be deleted'
);

delete from public.beers where id = '31000000-0000-4000-8000-000000000001';

select is_empty(
  $$
    select beer_id from public.beer_collaborators
    where beer_id = '31000000-0000-4000-8000-000000000001'
    union all
    select beer_id from public.beer_vessels
    where beer_id = '31000000-0000-4000-8000-000000000001'
    union all
    select beer_id from public.beer_property_tags
    where beer_id = '31000000-0000-4000-8000-000000000001'
    union all
    select beer_id from public.barcodes
    where beer_id = '31000000-0000-4000-8000-000000000001'
  $$,
  'deleting a beer takes its lists and barcodes with it'
);

select * from finish();
rollback;
