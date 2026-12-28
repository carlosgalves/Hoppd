-- The catalog bucket: public, WebP, 500 KB, no listing or upload from apps.

begin;
select plan(6);

select results_eq(
  $$
    select id, public, file_size_limit, allowed_mime_types
    from storage.buckets
    where id = 'catalog'
  $$,
  $$
    values (
      'catalog'::text,
      true,
      512000::bigint,
      array['image/webp']::text[]
    )
  $$,
  'ADR 0012: the catalog bucket is public, WebP only, and 500 KB at most'
);

select set_config('request.jwt.claims', '{"role":"anon"}', true);
set local role anon;

select is_empty(
  $$ select name from storage.objects where bucket_id = 'catalog' $$,
  'ADR 0012: a visitor cannot list files in the catalog bucket'
);

select throws_ok(
  $$
    insert into storage.objects (bucket_id, name, owner, metadata)
    values ('catalog', 'beers/stolen.webp', null, '{"mimetype":"image/webp"}')
  $$,
  '42501',
  null,
  'ADR 0012: a visitor cannot upload to the catalog bucket'
);

reset role;
select set_config(
  'request.jwt.claims',
  '{"sub":"13000000-0000-4000-8000-000000000001","role":"authenticated"}',
  true
);
set local role authenticated;

select is_empty(
  $$ select name from storage.objects where bucket_id = 'catalog' $$,
  'ADR 0012: a User cannot list files in the catalog bucket'
);

select throws_ok(
  $$
    insert into storage.objects (bucket_id, name, metadata)
    values ('catalog', 'beers/user.webp', '{"mimetype":"image/webp"}')
  $$,
  '42501',
  null,
  'ADR 0012: a User cannot upload to the catalog bucket'
);

reset role;

select ok(
  (select public from storage.buckets where id = 'catalog'),
  'ADR 0012: a public bucket opens a file by its address'
);

select * from finish();
rollback;
