-- Every exposed table has Row Level Security and a policy.

begin;
select plan(1);

select is_empty(
  $$
    select n.nspname || '.' || c.relname
    from pg_catalog.pg_class c
    join pg_catalog.pg_namespace n on n.oid = c.relnamespace
    where n.nspname in ('public', 'graphql_public')
      and c.relkind in ('r', 'p')
      and (
        not c.relrowsecurity
        or not exists (
          select 1
          from pg_catalog.pg_policies p
          where p.schemaname = n.nspname
            and p.tablename = c.relname
        )
      )
  $$,
  'every exposed table has Row Level Security and a policy'
);

select * from finish();
rollback;
