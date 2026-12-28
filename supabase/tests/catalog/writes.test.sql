-- Apps cannot write Catalog tables, as a visitor, a User or an Admin.

begin;
select plan(5);

create function pg_temp.add_auth_user(
  p_id uuid,
  p_email text,
  p_username text,
  p_role text default null
)
returns void
language plpgsql
set search_path = ''
as $$
begin
  insert into auth.users (
    instance_id, id, aud, role, email, encrypted_password, email_confirmed_at,
    raw_app_meta_data, raw_user_meta_data, created_at, updated_at,
    confirmation_token, recovery_token, email_change, email_change_token_new
  )
  values (
    '00000000-0000-0000-0000-000000000000',
    p_id,
    'authenticated',
    'authenticated',
    p_email,
    extensions.crypt('password1', extensions.gen_salt('bf')),
    now(),
    case
      when p_role is null then '{"provider": "email", "providers": ["email"]}'::jsonb
      else jsonb_build_object('provider', 'email', 'providers', jsonb_build_array('email'), 'role', p_role)
    end,
    case
      when p_role = 'admin' then '{}'::jsonb
      else jsonb_build_object('username', p_username, 'is_adult', true)
    end,
    now(),
    now(),
    '', '', '', ''
  );
end
$$;

create function pg_temp.as_visitor()
returns void
language plpgsql
set search_path = ''
as $$
begin
  perform set_config('request.jwt.claims', '{"role":"anon"}', true);
  execute 'set local role anon';
end
$$;

create function pg_temp.as_user(p_id uuid, p_admin boolean default false)
returns void
language plpgsql
set search_path = ''
as $$
begin
  perform set_config(
    'request.jwt.claims',
    json_build_object(
      'sub', p_id::text,
      'role', 'authenticated',
      'app_metadata', case
        when p_admin then json_build_object('role', 'admin')
        else json_build_object()
      end
    )::text,
    true
  );
  execute 'set local role authenticated';
end
$$;

create function pg_temp.write_is_refused()
returns boolean
language plpgsql
set search_path = ''
as $$
declare
  v_sql text;
  v_failed boolean := true;
begin
  foreach v_sql in array array[
    'insert into public.countries (code, name_en) values (''ZZ'', ''Nowhere'')',
    'update public.countries set name_en = ''Changed'' where code = ''PT''',
    'delete from public.countries where code = ''PT''',
    'insert into public.families (name_en) values (''Hacked'')',
    'update public.families set name_en = ''Changed'' where name_en = ''Stout''',
    'delete from public.families where name_en = ''Stout''',
    'insert into public.styles (main_family_id, name_en) select id, ''Hacked'' from public.families where name_en = ''Stout''',
    'update public.styles set name_en = ''Changed'' where name_en = ''Pilsner''',
    'delete from public.styles where name_en = ''Pilsner''',
    'insert into public.vessels (name_en) values (''Keg'')',
    'update public.vessels set name_en = ''Changed'' where name_en = ''Can''',
    'delete from public.vessels where name_en = ''Can''',
    'insert into public.tags (kind, name_en) values (''property'', ''Hacked'')',
    'update public.tags set name_en = ''Changed'' where name_en = ''Smoked''',
    'delete from public.tags where name_en = ''Smoked''',
    'insert into public.breweries (display_name, country_id, status) select ''Hacked'', id, ''verified'' from public.countries where code = ''PT''',
    'update public.breweries set display_name = ''Changed'' where display_name = ''North Pier Brewing''',
    'delete from public.breweries where display_name = ''North Pier Brewing''',
    'insert into public.beers (display_name, brewery_id, family_id, country_id, abv, status) select ''Hacked'', breweries.id, families.id, countries.id, 5, ''verified'' from public.breweries, public.families, public.countries where breweries.display_name = ''North Pier Brewing'' and families.name_en = ''Pale Lager'' and countries.code = ''PT''',
    'update public.beers set display_name = ''Changed'' where display_name = ''Pier Pils''',
    'delete from public.beers where display_name = ''Pier Pils''',
    'insert into public.barcodes (number, beer_id, status) select ''99999999'', id, ''approved'' from public.beers where display_name = ''Pier Pils'''
  ]
  loop
    begin
      execute v_sql;
      v_failed := false;
    exception
      when insufficient_privilege then
        null;
    end;
  end loop;
  return v_failed;
end
$$;

grant execute on function pg_temp.write_is_refused() to anon, authenticated;

select pg_temp.add_auth_user(
  '14000000-0000-4000-8000-000000000001',
  'writer@example.com',
  'writer_one'
);
select pg_temp.add_auth_user(
  '14000000-0000-4000-8000-000000000099',
  'admin-writer@example.com',
  'unused_admin',
  'admin'
);

select pg_temp.as_visitor();
select ok(pg_temp.write_is_refused(), 'NFR-01: a visitor cannot write Catalog tables');
reset role;

select pg_temp.as_user('14000000-0000-4000-8000-000000000001');
select ok(pg_temp.write_is_refused(), 'NFR-01: a User cannot write Catalog tables');
reset role;

select pg_temp.as_user('14000000-0000-4000-8000-000000000099', true);
select ok(pg_temp.write_is_refused(), 'NFR-01: an Admin cannot write Catalog tables');
reset role;

select lives_ok(
  $$
    insert into public.similar_styles (style_a_id, style_b_id)
    select least(a.id, b.id), greatest(a.id, b.id)
    from public.styles a, public.styles b
    where a.name_en = 'Pilsner' and b.name_en = 'Helles'
  $$,
  'R-CAT-43: similar styles can be stored with the lower ID first'
);

select ok(
  exists (
    select 1
    from public.similar_styles
    join public.styles a on a.id = similar_styles.style_a_id
    join public.styles b on b.id = similar_styles.style_b_id
    where (a.name_en = 'Pilsner' and b.name_en = 'Helles')
       or (a.name_en = 'Helles' and b.name_en = 'Pilsner')
  ),
  'R-CAT-43: a similar pair is stored once and read both ways'
);

select * from finish();
rollback;
