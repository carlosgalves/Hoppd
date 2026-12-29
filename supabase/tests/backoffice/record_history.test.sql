-- How a Backoffice function records its entry (R-BO-49 to R-BO-52, NFR-01, NFR-22).

begin;
select plan(45);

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
    when 'a User' then '25310000-0000-4000-8000-000000000001'
    when 'an unfinished account' then '25310000-0000-4000-8000-000000000002'
    when 'an Admin' then '25310000-0000-4000-8000-000000000099'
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
  '25310000-0000-4000-8000-000000000001', 'ana-record@example.com', 'Ana_Record'
);
select pg_temp.add_auth_user(
  '25310000-0000-4000-8000-000000000002', 'unfinished-record@example.com', null
);
select pg_temp.add_auth_user(
  '25310000-0000-4000-8000-000000000099', 'admin-record@example.com', null, 'admin'
);

insert into public.breweries (id, display_name, country_id, status)
select '53100000-0000-4000-8000-000000000001', 'Invented Brewery', id, 'verified'
from public.countries where code = 'PT';

insert into public.beers (id, display_name, brewery_id, family_id, country_id, abv, status)
select
  '53100000-0000-4000-8000-000000000002', 'Invented Lager',
  '53100000-0000-4000-8000-000000000001', families.id, countries.id, 5, 'verified'
from public.countries
cross join (select id from public.families order by name_en limit 1) as families
where countries.code = 'PT';

-- No function changes the Catalog yet, so these stand in for one.
-- It records first, so that a refused ABV shows whether the entry stays behind.
create function public.probe_change_abv(p_abv numeric, p_item_type text default 'beer')
returns uuid
language plpgsql
security definer
set search_path = ''
as $$
declare
  v_before numeric;
  v_entry_id uuid;
begin
  select abv into v_before
  from public.beers where id = '53100000-0000-4000-8000-000000000002';

  if p_item_type <> 'beer' then
    update public.beers set abv = p_abv where id = '53100000-0000-4000-8000-000000000002';
  end if;

  v_entry_id := public.record_history(
    'edited',
    jsonb_build_array(jsonb_build_object(
      'item_type', p_item_type,
      'item_id', '53100000-0000-4000-8000-000000000002',
      'item_name', 'Invented Lager',
      'changes', jsonb_build_object('abv', jsonb_build_object('before', v_before, 'after', p_abv))
    ))
  );

  update public.beers set abv = p_abv where id = '53100000-0000-4000-8000-000000000002';
  return v_entry_id;
end;
$$;

create function public.probe_record(p_action text, p_items jsonb, p_reason text default null)
returns uuid
language sql
security definer
set search_path = ''
as $$
  select public.record_history(p_action, p_items, p_reason)
$$;

-- Runs with the caller's rights, as calling through the API does.
create function public.probe_record_as_caller()
returns uuid
language sql
set search_path = ''
as $$
  select public.record_history('edited', '[]')
$$;

grant execute on function public.probe_change_abv(numeric, text) to anon, authenticated, service_role;
grant execute on function public.probe_record(text, jsonb, text) to anon, authenticated, service_role;
grant execute on function public.probe_record_as_caller() to anon, authenticated, service_role;

create temporary table recorded (name text primary key, entry_id uuid);
grant select, insert on recorded to authenticated;

-- One change and its entry

select pg_temp.become('an Admin');
-- The token's address is only a claim. The entry has the account's.
select set_config(
  'request.jwt.claims',
  (current_setting('request.jwt.claims')::jsonb || '{"email": "someone-else@example.com"}')::text,
  true
);
insert into recorded select 'abv', public.probe_change_abv(6);
reset role;

select is(
  (select abv from public.beers where id = '53100000-0000-4000-8000-000000000002'),
  6::numeric,
  'R-BO-49: the change is saved'
);
select is(
  (select admin_email from public.history_entries where id = (select entry_id from recorded where name = 'abv')),
  'admin-record@example.com',
  'R-BO-49: the entry has the email address of the caller''s account, not one the caller gives'
);
select is(
  (select created_at from public.history_entries where id = (select entry_id from recorded where name = 'abv')),
  now(),
  'R-BO-49: the entry has the time of the change'
);
select is(
  (select action from public.history_entries where id = (select entry_id from recorded where name = 'abv')),
  'edited',
  'R-BO-49: the entry has the action'
);
select results_eq(
  $$select position, item_type, item_id, item_name, changes from public.history_items
    where entry_id = (select entry_id from recorded where name = 'abv')$$,
  $$values (1, 'beer', '53100000-0000-4000-8000-000000000002'::uuid, 'Invented Lager',
    '{"abv": {"before": 5, "after": 6}}'::jsonb)$$,
  'US-BO-13, 13.1: the entry has the ABV before and after'
);

-- All or nothing

create temporary table entries_before as select count(*) as total from public.history_entries;

select pg_temp.become('an Admin');
select throws_ok(
  'select public.probe_change_abv(101)', '23514', null,
  'R-BO-49: a change that fails after it was recorded is refused'
);
select throws_ok(
  $$select public.probe_change_abv(7, 'unknown')$$, '23514', null,
  'R-BO-49: a change that cannot be recorded is refused'
);
reset role;
select is(
  (select count(*) from public.history_entries),
  (select total from entries_before),
  'NFR-22: neither failure leaves an entry'
);
select is(
  (select abv from public.beers where id = '53100000-0000-4000-8000-000000000002'),
  6::numeric,
  'NFR-22: neither failure leaves a change'
);

-- One action, several items

select pg_temp.become('an Admin');
insert into recorded
select 'import', public.probe_record(
  'imported',
  (
    select jsonb_agg(
      jsonb_build_object('item_type', 'beer', 'item_name', 'Beer ' || number)
      order by number desc
    )
    from generate_series(1, 96) as number
  )
);
reset role;
select is(
  (select count(*) from public.history_entries),
  (select total + 1 from entries_before),
  'R-BO-52: one action on 96 beers makes one entry'
);
select results_eq(
  $$select position, item_name from public.history_items
    where entry_id = (select entry_id from recorded where name = 'import') order by position$$,
  $$select number, 'Beer ' || (97 - number) from generate_series(1, 96) as number$$,
  'US-BO-13, 13.2: the entry lists the 96 beers in the order given'
);

-- No items

select pg_temp.become('an Admin');
insert into recorded select 'removal', public.probe_record('account_removed', '[]', 'Repeated spam');
insert into recorded select 'blank reason', public.probe_record('edited', '[]', ' ');
reset role;
select results_eq(
  $$select admin_email, reason, created_at from public.history_entries
    where id = (select entry_id from recorded where name = 'removal')$$,
  $$values ('admin-record@example.com', 'Repeated spam', now())$$,
  'R-BO-51: an entry without items has the date, the Admin and the reason'
);
select is_empty(
  $$select position from public.history_items
    where entry_id = (select entry_id from recorded where name = 'removal')$$,
  'R-BO-51: an entry without items lists nothing'
);
select is(
  (select reason from public.history_entries where id = (select entry_id from recorded where name = 'blank reason')),
  null,
  'a blank reason is no reason'
);

-- What stays

delete from public.beers where id = '53100000-0000-4000-8000-000000000002';
select is(
  (select item_name || ' ' || item_id from public.history_items
    where entry_id = (select entry_id from recorded where name = 'abv')),
  'Invented Lager 53100000-0000-4000-8000-000000000002',
  'R-BO-50: the entry keeps the item and its name after the beer is deleted'
);

-- Refused

select pg_temp.become('an Admin');
select throws_ok(
  $$select public.probe_record('', '[]')$$, '23514', null, 'an empty action is refused'
);
select throws_ok(
  $$select public.probe_record(null, '[]')$$, '23502', null, 'no action is refused'
);
select throws_ok(
  $$select public.probe_record('edited', '[{"item_type": "account", "item_name": "Someone"}]')$$,
  '23514', null, 'an unknown kind of item is refused'
);
select throws_ok(
  $$select public.probe_record('edited', '[{"item_type": "beer"}]')$$,
  '23502', null, 'an item without a name is refused'
);
select throws_ok(
  $$select public.probe_record('edited', '[{"item_type": "beer", "item_name": " "}]')$$,
  '23514', null, 'an item with a blank name is refused'
);
select throws_ok(
  $$select public.probe_record('edited', null)$$,
  'P0001', 'invalid_request', 'a missing list of items is refused, not recorded as empty'
);

-- Details that would identify a User

reset role;
create temporary table forbidden_changes (what text, item_type text, changes jsonb);
insert into forbidden_changes
values
  ('who submitted a beer', 'beer', '{"abv": {"before": 5, "after": 6}, "submitted_by": {"before": "x", "after": null}}'),
  ('who linked a barcode', 'barcode', '{"linked_by": {"before": "x", "after": null}}'),
  ('a username', 'beer', '{"username": {"before": "x", "after": null}}'),
  ('a username in capitals', 'beer', '{"Username": {"before": "x", "after": null}}'),
  ('a username inside a value', 'beer', '{"barcodes": {"before": null, "after": [{"number": "1", "username": "x"}]}}'),
  ('a review''s body', 'review', '{"body": {"before": "x", "after": null}}'),
  ('a review''s text', 'review', '{"text": {"before": "x", "after": null}}'),
  ('a review''s text by its full name', 'review', '{"review_text": {"before": "x", "after": null}}');
grant select on forbidden_changes to authenticated;
create temporary table before_forbidden as
select
  (select count(*) from public.history_entries) as entries,
  (select count(*) from public.history_items) as items;

select pg_temp.become('an Admin');
-- The first item is allowed, so this also shows that nothing of the action stays.
select throws_ok(
  format(
    'select public.probe_record(%L, %L)',
    'edited',
    jsonb_build_array(
      jsonb_build_object('item_type', 'beer', 'item_name', 'Invented Lager'),
      jsonb_build_object('item_type', item_type, 'item_name', 'Invented Lager', 'changes', changes)
    )
  ),
  'P0001', 'invalid_request', 'R-BO-51: changes that name ' || what || ' are refused'
) from forbidden_changes;
reset role;
select results_eq(
  $$select (select count(*) from public.history_entries), (select count(*) from public.history_items)$$,
  $$select entries, items from before_forbidden$$,
  'R-BO-51: refused changes leave no entry and no item'
);

select pg_temp.become('an Admin');
select lives_ok(
  $$select public.probe_record('edited', '[{"item_type": "beer", "item_name": "Invented Lager",
    "changes": {"display_name": {"before": "username", "after": "Body text"},
                "description_en": {"before": null, "after": "Verified text"}}}]')$$,
  'R-BO-51: only the names of details are refused, not a beer''s own name or description'
);
select throws_ok(
  $$select public.probe_record('edited', '[{"item_type": "beer", "item_name": "Invented Lager", "changes": {"abv": 6}}]')$$,
  'P0001', 'invalid_request', 'changes without before and after are refused'
);
select throws_ok(
  $$select public.probe_record('edited', '[{"item_type": "beer", "item_name": "Invented Lager", "changes": {"abv": {"after": 6}}}]')$$,
  'P0001', 'invalid_request', 'changes with only one of before and after are refused'
);
select throws_ok(
  $$select public.probe_record('edited', '[{"item_type": "beer", "item_name": "Invented Lager", "changes": ["abv"]}]')$$,
  'P0001', 'invalid_request', 'changes that are a list are refused'
);

-- Who may call

select throws_ok(
  'select public.probe_record_as_caller()', '42501', null,
  'NFR-01: an Admin cannot call record_history through the API'
);
reset role;
select pg_temp.become('a User');
select throws_ok(
  'select public.probe_record_as_caller()', '42501', null,
  'NFR-01: a User cannot call record_history through the API'
);
select throws_ok(
  $$select public.probe_record('edited', '[]')$$, 'PT404', 'not_found',
  'NFR-01: record_history refuses a User'
);
reset role;
select pg_temp.become('an unfinished account');
select throws_ok(
  'select public.probe_record_as_caller()', '42501', null,
  'NFR-01: an unfinished account cannot call record_history through the API'
);
select throws_ok(
  $$select public.probe_record('edited', '[]')$$, 'PT404', 'not_found',
  'NFR-01: record_history refuses an unfinished account'
);
reset role;
select pg_temp.become('a visitor');
select throws_ok(
  'select public.probe_record_as_caller()', '42501', null,
  'NFR-01: a visitor cannot call record_history through the API'
);
select throws_ok(
  $$select public.probe_record('edited', '[]')$$, 'PT404', 'not_found',
  'NFR-01: record_history refuses a visitor'
);
reset role;
select pg_temp.become('the server');
select throws_ok(
  'select public.probe_record_as_caller()', '42501', null,
  'NFR-01: the server''s key cannot call record_history through the API'
);
select throws_ok(
  $$select public.probe_record('edited', '[]')$$, 'PT404', 'not_found',
  'NFR-01: record_history refuses the server''s key, which is no Admin'
);

-- Last, because it deletes the Admin

reset role;
delete from auth.users where id = '25310000-0000-4000-8000-000000000099';
select is(
  (select admin_email from public.history_entries where id = (select entry_id from recorded where name = 'abv')),
  'admin-record@example.com',
  'R-BO-50: the entry keeps the email address after the Admin account is deleted'
);
select pg_temp.become('an Admin');
select throws_ok(
  $$select public.probe_record('edited', '[]')$$, 'PT404', 'not_found',
  'R-BO-49: a deleted account cannot record, even while its session lasts'
);

select * from finish();
rollback;
