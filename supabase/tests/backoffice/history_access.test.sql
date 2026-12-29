-- Who reads the History, and that nobody can write to it directly (R-BO-50, NFR-01).

begin;
select plan(42);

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
      when p_username is null then '{}'::jsonb
      else jsonb_build_object('username', p_username, 'is_adult', true)
    end,
    now(),
    now(),
    '', '', '', ''
  );
end
$$;

create function pg_temp.become(p_caller text)
returns void
language plpgsql
set search_path = ''
as $$
declare
  v_id uuid := case p_caller
    when 'a User' then '25300000-0000-4000-8000-000000000001'
    when 'an unfinished account' then '25300000-0000-4000-8000-000000000002'
    when 'an Admin' then '25300000-0000-4000-8000-000000000099'
  end;
  v_role text := case p_caller
    when 'a visitor' then 'anon'
    when 'the server' then 'service_role'
    else 'authenticated'
  end;
begin
  perform set_config(
    'request.jwt.claims',
    json_build_object(
      'sub', v_id,
      'role', v_role,
      'app_metadata', case
        when p_caller = 'an Admin' then json_build_object('role', 'admin')
        else json_build_object()
      end
    )::text,
    true
  );
  perform set_config('request.jwt.claim.sub', coalesce(v_id::text, ''), true);
  execute format('set local role %I', v_role);
end
$$;

select pg_temp.add_auth_user(
  '25300000-0000-4000-8000-000000000001', 'ana-history@example.com', 'Ana_History'
);
select pg_temp.add_auth_user(
  '25300000-0000-4000-8000-000000000002', 'unfinished-history@example.com', null
);
select pg_temp.add_auth_user(
  '25300000-0000-4000-8000-000000000099', 'admin-history@example.com', null, 'admin'
);

insert into public.history_entries (id, admin_email, action)
values ('53000000-0000-4000-8000-000000000001', 'admin-history@example.com', 'edited');

insert into public.history_items (entry_id, position, item_type, item_name)
values ('53000000-0000-4000-8000-000000000001', 1, 'beer', 'Invented Lager');

-- Reading

select pg_temp.become('an Admin');
select is(
  (select count(*)::integer from public.history_entries where id = '53000000-0000-4000-8000-000000000001'),
  1,
  'NFR-01: an Admin reads the entries'
);
select is(
  (select count(*)::integer from public.history_items where entry_id = '53000000-0000-4000-8000-000000000001'),
  1,
  'NFR-01: an Admin reads the items'
);

reset role;
select pg_temp.become('a User');
select is_empty('select id from public.history_entries', 'NFR-01: a User gets no entries');
select is_empty('select entry_id from public.history_items', 'NFR-01: a User gets no items');

reset role;
select pg_temp.become('an unfinished account');
select is_empty('select id from public.history_entries', 'NFR-01: an unfinished account gets no entries');
select is_empty('select entry_id from public.history_items', 'NFR-01: an unfinished account gets no items');

reset role;
select pg_temp.become('a visitor');
select throws_ok(
  'select id from public.history_entries', '42501', null, 'NFR-01: a visitor gets no entries'
);
select throws_ok(
  'select entry_id from public.history_items', '42501', null, 'NFR-01: a visitor gets no items'
);

-- Writing. Each caller tries every way to change either table.

reset role;
create temporary table refused_writes (what text, statement text);
insert into refused_writes
values
  ('add an entry', $$insert into public.history_entries (admin_email, action) values ('x@example.com', 'edited')$$),
  ('edit an entry', $$update public.history_entries set reason = 'Changed'$$),
  ('delete an entry', $$delete from public.history_entries$$),
  ('add an item', $$insert into public.history_items (entry_id, position, item_type, item_name) values ('53000000-0000-4000-8000-000000000001', 2, 'beer', 'Another')$$),
  ('edit an item', $$update public.history_items set item_name = 'Changed'$$),
  ('delete an item', $$delete from public.history_items$$);
grant select on refused_writes to anon, authenticated, service_role;

select pg_temp.become('an Admin');
select throws_ok(statement, '42501', null, 'R-BO-50: an Admin cannot ' || what) from refused_writes;
reset role;
select pg_temp.become('a User');
select throws_ok(statement, '42501', null, 'R-BO-50: a User cannot ' || what) from refused_writes;
reset role;
select pg_temp.become('an unfinished account');
select throws_ok(statement, '42501', null, 'R-BO-50: an unfinished account cannot ' || what) from refused_writes;
reset role;
select pg_temp.become('a visitor');
select throws_ok(statement, '42501', null, 'R-BO-50: a visitor cannot ' || what) from refused_writes;
reset role;
select pg_temp.become('the server');
select throws_ok(statement, '42501', null, 'R-BO-50: the server''s key cannot ' || what) from refused_writes;

reset role;
select is_empty(
  $$
    select grantee.name || ' ' || privilege.name || ' ' || history.name
    from unnest(array['anon', 'authenticated', 'service_role']) as grantee(name)
    cross join unnest(array['insert', 'update', 'delete', 'truncate']) as privilege(name)
    cross join unnest(array['public.history_entries', 'public.history_items']) as history(name)
    where has_table_privilege(grantee.name, history.name, privilege.name)
  $$,
  'R-BO-50: no role of the API may insert, update, delete or truncate'
);

-- Checks on the rows

select throws_ok(
  $$insert into public.history_entries (admin_email, action) values ('x@example.com', '')$$,
  '23514', null, 'an entry without an action is refused'
);
select throws_ok(
  $$insert into public.history_items (entry_id, position, item_type, item_name)
    values ('53000000-0000-4000-8000-000000000001', 2, 'account', 'Someone')$$,
  '23514', null, 'an unknown kind of item is refused'
);
select throws_ok(
  $$insert into public.history_items (entry_id, position, item_type, item_name)
    values ('53000000-0000-4000-8000-000000000001', 2, 'beer', ' ')$$,
  '23514', null, 'an item without a name is refused'
);

select * from finish();
rollback;
