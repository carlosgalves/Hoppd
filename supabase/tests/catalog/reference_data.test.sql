-- Starting families, styles, countries, vessels and property tags.

begin;
select plan(18);

select is(
  (select count(*)::integer from public.families),
  15,
  'R-CAT-01: Hoppd starts with 15 families'
);

select is(
  (select count(*)::integer from public.styles),
  119,
  'R-CAT-01: Hoppd starts with 119 styles'
);

select is(
  (select count(*)::integer from public.style_other_families),
  8,
  'R-CAT-43: 8 styles also appear in another family'
);

select is(
  (select count(*)::integer from public.countries),
  249,
  'Hoppd starts with 249 countries'
);

select is(
  (select count(*)::integer from public.vessels),
  3,
  'R-CAT-59: Hoppd starts with three vessels'
);

select is(
  (select count(*)::integer from public.tags where kind = 'property'),
  10,
  'Hoppd starts with the 10 property tags'
);

select results_eq(
  $$ select name_en from public.families where listed_last $$,
  $$ values ('Other') $$,
  'R-CAT-44: only Other is listed last'
);

select results_eq(
  $$ select name_en, name_pt from public.vessels order by name_en $$,
  $$ values ('Bottle', 'Garrafa'), ('Can', 'Lata'), ('Draft', 'Pressão') $$,
  'R-CAT-59: the vessels are Bottle, Can and Draft, each with its pt-PT name'
);

select is_empty(
  $$
    select code from public.countries
    where name_en is null or name_en = '' or name_pt is null or name_pt = ''
  $$,
  'every country has an English and a pt-PT name'
);

select results_eq(
  $$
    select styles.name_en, families.name_en
    from public.style_other_families
    join public.styles on styles.id = style_other_families.style_id
    join public.families on families.id = style_other_families.family_id
    order by styles.name_en, families.name_en
  $$,
  $$
    values
      ('Belgian IPA', 'Belgian Ale'),
      ('Belgian Pale Ale', 'Pale Ale'),
      ('Berliner Weisse', 'Wheat Beer'),
      ('Oud Bruin', 'Brown Ale'),
      ('Weizenbock', 'Bock'),
      ('Wheatwine', 'Wheat Beer'),
      ('White IPA', 'Wheat Beer'),
      ('Witbier', 'Belgian Ale')
  $$,
  'R-CAT-43: the styles that also appear in another family are those in the list'
);

select throws_ok(
  $$ insert into public.families (name_en) values ('pale lager') $$,
  '23505',
  null,
  'R-CAT-04: a family name that differs only in case is refused'
);

select throws_ok(
  $$ insert into public.styles (main_family_id, name_en)
     select id, 'MARZEN' from public.families where name_en = 'Amber Lager' $$,
  '23505',
  null,
  'R-CAT-04: a style name that differs in case and accents is refused'
);

select throws_ok(
  $$ insert into public.vessels (name_en) values ('bottle') $$,
  '23505',
  null,
  'R-CAT-04: a vessel name that differs only in case is refused'
);

select throws_ok(
  $$ insert into public.countries (code, name_en, name_pt)
     values ('PT', 'Elsewhere', 'Outro lado') $$,
  '23505',
  null,
  'R-CAT-04: a country code that already exists is refused'
);

select throws_ok(
  $$ insert into public.tags (kind, name_en) values ('review', 'Smoked') $$,
  '23505',
  null,
  'R-CAT-04: a property tag and a review tag cannot share a name'
);

select throws_ok(
  $$ insert into public.families (name_en, listed_last) values ('Second last', true) $$,
  '23505',
  null,
  'R-CAT-44: a second family cannot be listed last'
);

select throws_ok(
  $$
    insert into public.style_other_families (style_id, family_id)
    select styles.id, styles.main_family_id
    from public.styles
    where styles.name_en = 'Pilsner'
  $$,
  '23514',
  null,
  'R-CAT-43: a main family is not repeated among the others'
);

select throws_ok(
  $$
    insert into public.similar_styles (style_a_id, style_b_id)
    select greatest(a.id, b.id), least(a.id, b.id)
    from public.styles a, public.styles b
    where a.name_en = 'Pilsner' and b.name_en = 'Helles'
  $$,
  '23514',
  null,
  'R-CAT-43: similar styles keep the lower ID first'
);

select * from finish();
rollback;
