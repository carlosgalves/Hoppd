-- A new function can't be called by a visitor or User until permission is given.

begin;
select plan(3);

create function public.probe_new_function()
returns integer
language sql
set search_path = ''
as $$
  select 1
$$;

set local role anon;
select throws_ok(
  $$ select public.probe_new_function() $$,
  '42501',
  null,
  'a visitor cannot call a new function until permission is given'
);

reset role;
set local role authenticated;
select throws_ok(
  $$ select public.probe_new_function() $$,
  '42501',
  null,
  'a User cannot call a new function until permission is given'
);

reset role;
grant execute on function public.probe_new_function() to authenticated;
set local role authenticated;
select lives_ok(
  $$ select public.probe_new_function() $$,
  'a User can call a new function after permission is given'
);

select * from finish();
rollback;
