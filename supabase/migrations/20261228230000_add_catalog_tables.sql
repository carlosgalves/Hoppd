-- Catalog tables, constraints and who may read them.
-- Sync columns come later (#5). Scores, redirects and review-tag links are also later.

create type public.tag_kind as enum ('property', 'review');
create type public.submission_status as enum ('pending', 'verified', 'rejected');
create type public.barcode_status as enum ('pending', 'approved');

create collation public.ignore_case_and_accents (
  provider = icu,
  locale = 'und-u-ks-level1',
  deterministic = false
);

create function public.caller_is_admin()
returns boolean
language sql
stable
set search_path = ''
as $$
  select coalesce(
    (select auth.jwt() -> 'app_metadata' ->> 'role') = 'admin',
    false
  );
$$;

create function public.set_updated_at()
returns trigger
language plpgsql
set search_path = ''
as $$
begin
  new.updated_at := pg_catalog.now();
  return new;
end;
$$;

create table public.countries (
  id uuid primary key default gen_random_uuid(),
  code char(2) not null,
  name_en text not null,
  name_pt text,
  constraint countries_code_format check (code ~ '^[A-Z]{2}$'),
  constraint countries_name_en_length check (char_length(name_en) between 1 and 100),
  constraint countries_name_pt_length check (name_pt is null or char_length(name_pt) between 1 and 100)
);

create unique index countries_code_idx
  on public.countries (code collate public.ignore_case_and_accents);
create unique index countries_name_en_idx
  on public.countries (name_en collate public.ignore_case_and_accents);
create unique index countries_name_pt_idx
  on public.countries (name_pt collate public.ignore_case_and_accents)
  where name_pt is not null;

create table public.families (
  id uuid primary key default gen_random_uuid(),
  name_en text not null,
  name_pt text,
  description_en text,
  description_pt text,
  listed_last boolean not null default false,
  constraint families_name_en_length check (char_length(name_en) between 1 and 100),
  constraint families_name_pt_length check (name_pt is null or char_length(name_pt) between 1 and 100),
  constraint families_description_en_length check (description_en is null or char_length(description_en) <= 4000),
  constraint families_description_pt_length check (description_pt is null or char_length(description_pt) <= 4000)
);

create unique index families_name_en_idx
  on public.families (name_en collate public.ignore_case_and_accents);
create unique index families_name_pt_idx
  on public.families (name_pt collate public.ignore_case_and_accents)
  where name_pt is not null;
create unique index families_listed_last_idx
  on public.families (listed_last)
  where listed_last;

create table public.styles (
  id uuid primary key default gen_random_uuid(),
  main_family_id uuid not null references public.families (id),
  name_en text not null,
  name_pt text,
  description_en text,
  description_pt text,
  abv_min numeric,
  abv_max numeric,
  ibu_min numeric,
  ibu_max numeric,
  ebc_min numeric,
  ebc_max numeric,
  constraint styles_name_en_length check (char_length(name_en) between 1 and 100),
  constraint styles_name_pt_length check (name_pt is null or char_length(name_pt) between 1 and 100),
  constraint styles_description_en_length check (description_en is null or char_length(description_en) <= 4000),
  constraint styles_description_pt_length check (description_pt is null or char_length(description_pt) <= 4000),
  constraint styles_abv_min_range check (abv_min is null or abv_min >= 0 and abv_min <= 100),
  constraint styles_abv_max_range check (abv_max is null or abv_max >= 0 and abv_max <= 100),
  constraint styles_abv_order check (abv_min is null or abv_max is null or abv_min <= abv_max),
  constraint styles_ibu_min_range check (ibu_min is null or ibu_min >= 0),
  constraint styles_ibu_max_range check (ibu_max is null or ibu_max >= 0),
  constraint styles_ibu_order check (ibu_min is null or ibu_max is null or ibu_min <= ibu_max),
  constraint styles_ebc_min_range check (ebc_min is null or ebc_min >= 0),
  constraint styles_ebc_max_range check (ebc_max is null or ebc_max >= 0),
  constraint styles_ebc_order check (ebc_min is null or ebc_max is null or ebc_min <= ebc_max),
  constraint styles_id_main_family_id_key unique (id, main_family_id)
);

create unique index styles_name_en_idx
  on public.styles (name_en collate public.ignore_case_and_accents);
create unique index styles_name_pt_idx
  on public.styles (name_pt collate public.ignore_case_and_accents)
  where name_pt is not null;
create index styles_main_family_id_idx on public.styles (main_family_id);

create table public.style_other_families (
  style_id uuid not null references public.styles (id) on delete cascade,
  family_id uuid not null references public.families (id) on delete cascade,
  primary key (style_id, family_id)
);

create table public.similar_styles (
  style_a_id uuid not null references public.styles (id) on delete cascade,
  style_b_id uuid not null references public.styles (id) on delete cascade,
  primary key (style_a_id, style_b_id),
  constraint similar_styles_ordered check (style_a_id < style_b_id)
);

create table public.vessels (
  id uuid primary key default gen_random_uuid(),
  name_en text not null,
  name_pt text,
  constraint vessels_name_en_length check (char_length(name_en) between 1 and 100),
  constraint vessels_name_pt_length check (name_pt is null or char_length(name_pt) between 1 and 100)
);

create unique index vessels_name_en_idx
  on public.vessels (name_en collate public.ignore_case_and_accents);
create unique index vessels_name_pt_idx
  on public.vessels (name_pt collate public.ignore_case_and_accents)
  where name_pt is not null;

create table public.tags (
  id uuid primary key default gen_random_uuid(),
  kind public.tag_kind not null,
  name_en text not null,
  name_pt text,
  constraint tags_name_en_length check (char_length(name_en) between 1 and 60),
  constraint tags_name_pt_length check (name_pt is null or char_length(name_pt) between 1 and 60)
);

create unique index tags_name_en_idx
  on public.tags (name_en collate public.ignore_case_and_accents);
create unique index tags_name_pt_idx
  on public.tags (name_pt collate public.ignore_case_and_accents)
  where name_pt is not null;

create table public.breweries (
  id uuid primary key default gen_random_uuid(),
  display_name text not null,
  original_name text,
  aliases text[] not null default '{}',
  country_id uuid not null references public.countries (id),
  city text,
  website text,
  description_en text,
  description_pt text,
  image_name text,
  status public.submission_status not null,
  rejection_reason text,
  submitted_by uuid references public.profiles (id) on delete set null,
  created_at timestamptz not null default now(),
  updated_at timestamptz not null default now(),
  constraint breweries_display_name_length check (char_length(display_name) between 1 and 100),
  constraint breweries_original_name_length check (original_name is null or char_length(original_name) between 1 and 100),
  constraint breweries_city_length check (city is null or char_length(city) between 1 and 200),
  constraint breweries_website_http check (website is null or website ~* '^https?://'),
  constraint breweries_description_en_length check (description_en is null or char_length(description_en) <= 4000),
  constraint breweries_description_pt_length check (description_pt is null or char_length(description_pt) <= 4000)
);

create index breweries_country_id_idx on public.breweries (country_id);
create index breweries_submitted_by_idx on public.breweries (submitted_by);
create index breweries_status_idx on public.breweries (status);

create trigger breweries_set_updated_at
before update on public.breweries
for each row
execute function public.set_updated_at();

create table public.beers (
  id uuid primary key default gen_random_uuid(),
  display_name text not null,
  original_name text,
  aliases text[] not null default '{}',
  brewery_id uuid not null references public.breweries (id),
  family_id uuid not null references public.families (id),
  style_id uuid references public.styles (id),
  country_id uuid not null references public.countries (id),
  abv numeric not null,
  ibu numeric,
  description_en text,
  description_pt text,
  image_name text,
  status public.submission_status not null,
  rejection_reason text,
  submitted_by uuid references public.profiles (id) on delete set null,
  created_at timestamptz not null default now(),
  updated_at timestamptz not null default now(),
  constraint beers_display_name_length check (char_length(display_name) between 1 and 100),
  constraint beers_original_name_length check (original_name is null or char_length(original_name) between 1 and 100),
  constraint beers_abv_range check (abv >= 0 and abv <= 100),
  constraint beers_ibu_range check (ibu is null or ibu >= 0),
  constraint beers_description_en_length check (description_en is null or char_length(description_en) <= 4000),
  constraint beers_description_pt_length check (description_pt is null or char_length(description_pt) <= 4000),
  -- R-CAT-02: a beer's family is always its style's main family.
  constraint beers_style_sets_family
    foreign key (style_id, family_id)
    references public.styles (id, main_family_id)
    on update cascade
);

create index beers_brewery_id_idx on public.beers (brewery_id);
create index beers_family_id_idx on public.beers (family_id);
create index beers_style_id_idx on public.beers (style_id);
create index beers_country_id_idx on public.beers (country_id);
create index beers_submitted_by_idx on public.beers (submitted_by);
create index beers_status_idx on public.beers (status);

create trigger beers_set_updated_at
before update on public.beers
for each row
execute function public.set_updated_at();

create table public.beer_collaborators (
  beer_id uuid not null references public.beers (id) on delete cascade,
  brewery_id uuid not null references public.breweries (id),
  primary key (beer_id, brewery_id)
);

create table public.beer_vessels (
  beer_id uuid not null references public.beers (id) on delete cascade,
  vessel_id uuid not null references public.vessels (id),
  primary key (beer_id, vessel_id)
);

create table public.beer_property_tags (
  beer_id uuid not null references public.beers (id) on delete cascade,
  tag_id uuid not null references public.tags (id),
  primary key (beer_id, tag_id)
);

create table public.barcodes (
  id uuid primary key default gen_random_uuid(),
  number text not null,
  beer_id uuid not null references public.beers (id) on delete cascade,
  status public.barcode_status not null,
  linked_by uuid references public.profiles (id) on delete set null,
  created_at timestamptz not null default now(),
  constraint barcodes_number_digits check (number ~ '^[0-9]{8}$' or number ~ '^[0-9]{12}$' or number ~ '^[0-9]{13}$')
);

create unique index barcodes_approved_number_idx
  on public.barcodes (number)
  where status = 'approved';
create unique index barcodes_pending_number_user_idx
  on public.barcodes (number, linked_by)
  where status = 'pending' and linked_by is not null;
create index barcodes_beer_id_idx on public.barcodes (beer_id);
create index barcodes_linked_by_idx on public.barcodes (linked_by);

create function public.style_other_families_keep_main_apart()
returns trigger
language plpgsql
set search_path = ''
as $$
begin
  -- R-CAT-43: a main family isn't repeated among the others.
  if exists (
    select 1
    from public.styles
    where id = new.style_id
      and main_family_id = new.family_id
  ) then
    raise exception 'style_other_family_is_main' using errcode = '23514';
  end if;
  return new;
end;
$$;

create trigger style_other_families_keep_main_apart
before insert or update on public.style_other_families
for each row
execute function public.style_other_families_keep_main_apart();

create function public.beer_collaborators_not_main()
returns trigger
language plpgsql
set search_path = ''
as $$
begin
  -- R-CAT-09: the main brewery can't also be a collaborating one.
  if tg_table_name = 'beer_collaborators' then
    if exists (
      select 1
      from public.beers
      where id = new.beer_id
        and brewery_id = new.brewery_id
    ) then
      raise exception 'main_brewery_is_collaborator' using errcode = '23514';
    end if;
  elsif exists (
    select 1
    from public.beer_collaborators
    where beer_id = new.id
      and brewery_id = new.brewery_id
  ) then
    raise exception 'main_brewery_is_collaborator' using errcode = '23514';
  end if;
  return new;
end;
$$;

create trigger beer_collaborators_not_main
before insert or update on public.beer_collaborators
for each row
execute function public.beer_collaborators_not_main();

create trigger beers_main_brewery_not_collaborator
before insert or update of brewery_id on public.beers
for each row
execute function public.beer_collaborators_not_main();

create function public.beers_verified_need_verified_breweries()
returns trigger
language plpgsql
set search_path = ''
as $$
begin
  -- R-CAT-13: a beer can't be verified while a brewery isn't.
  if new.status = 'verified' then
    if exists (
      select 1
      from public.breweries
      where id = new.brewery_id
        and status <> 'verified'
    ) then
      raise exception 'beer_brewery_not_verified' using errcode = '23514';
    end if;
    if exists (
      select 1
      from public.beer_collaborators
      join public.breweries on breweries.id = beer_collaborators.brewery_id
      where beer_collaborators.beer_id = new.id
        and breweries.status <> 'verified'
    ) then
      raise exception 'beer_brewery_not_verified' using errcode = '23514';
    end if;
  end if;
  return new;
end;
$$;

create trigger beers_verified_need_verified_breweries
before insert or update of status, brewery_id on public.beers
for each row
execute function public.beers_verified_need_verified_breweries();

create function public.beer_collaborators_keep_verified_beer()
returns trigger
language plpgsql
set search_path = ''
as $$
begin
  if exists (
    select 1
    from public.beers
    where id = new.beer_id
      and status = 'verified'
  ) and exists (
    select 1
    from public.breweries
    where id = new.brewery_id
      and status <> 'verified'
  ) then
    raise exception 'beer_brewery_not_verified' using errcode = '23514';
  end if;
  return new;
end;
$$;

create trigger beer_collaborators_keep_verified_beer
before insert or update on public.beer_collaborators
for each row
execute function public.beer_collaborators_keep_verified_beer();

create function public.beer_property_tags_only_property()
returns trigger
language plpgsql
set search_path = ''
as $$
begin
  -- R-CAT-03: a review tag can't be put on a beer.
  if not exists (
    select 1
    from public.tags
    where id = new.tag_id
      and kind = 'property'
  ) then
    raise exception 'review_tag_on_beer' using errcode = '23514';
  end if;
  return new;
end;
$$;

create trigger beer_property_tags_only_property
before insert or update on public.beer_property_tags
for each row
execute function public.beer_property_tags_only_property();

alter table public.countries enable row level security;
alter table public.families enable row level security;
alter table public.styles enable row level security;
alter table public.style_other_families enable row level security;
alter table public.similar_styles enable row level security;
alter table public.vessels enable row level security;
alter table public.tags enable row level security;
alter table public.breweries enable row level security;
alter table public.beers enable row level security;
alter table public.beer_collaborators enable row level security;
alter table public.beer_vessels enable row level security;
alter table public.beer_property_tags enable row level security;
alter table public.barcodes enable row level security;

create policy "Everyone reads countries"
on public.countries for select to anon, authenticated using (true);

create policy "Everyone reads families"
on public.families for select to anon, authenticated using (true);

create policy "Everyone reads styles"
on public.styles for select to anon, authenticated using (true);

create policy "Everyone reads a style's other families"
on public.style_other_families for select to anon, authenticated using (true);

create policy "Everyone reads similar styles"
on public.similar_styles for select to anon, authenticated using (true);

create policy "Everyone reads vessels"
on public.vessels for select to anon, authenticated using (true);

create policy "Everyone reads tags"
on public.tags for select to anon, authenticated using (true);

create policy "Verified breweries are public, pending and rejected stay with the submitter and Admins"
on public.breweries for select to anon, authenticated
using (
  status = 'verified'
  or submitted_by = (select auth.uid())
  or public.caller_is_admin()
);

create policy "Verified beers are public, pending and rejected stay with the submitter and Admins"
on public.beers for select to anon, authenticated
using (
  status = 'verified'
  or submitted_by = (select auth.uid())
  or public.caller_is_admin()
);

create policy "Whoever reads a beer reads its collaborators"
on public.beer_collaborators for select to anon, authenticated
using (exists (select 1 from public.beers where id = beer_id));

create policy "Whoever reads a beer reads its vessels"
on public.beer_vessels for select to anon, authenticated
using (exists (select 1 from public.beers where id = beer_id));

create policy "Whoever reads a beer reads its property tags"
on public.beer_property_tags for select to anon, authenticated
using (exists (select 1 from public.beers where id = beer_id));

create policy "Approved barcodes are public, pending ones stay with who linked them and Admins"
on public.barcodes for select to anon, authenticated
using (
  status = 'approved'
  or linked_by = (select auth.uid())
  or public.caller_is_admin()
);

revoke all on table public.countries from anon, authenticated, service_role;
revoke all on table public.families from anon, authenticated, service_role;
revoke all on table public.styles from anon, authenticated, service_role;
revoke all on table public.style_other_families from anon, authenticated, service_role;
revoke all on table public.similar_styles from anon, authenticated, service_role;
revoke all on table public.vessels from anon, authenticated, service_role;
revoke all on table public.tags from anon, authenticated, service_role;
revoke all on table public.breweries from anon, authenticated, service_role;
revoke all on table public.beers from anon, authenticated, service_role;
revoke all on table public.beer_collaborators from anon, authenticated, service_role;
revoke all on table public.beer_vessels from anon, authenticated, service_role;
revoke all on table public.beer_property_tags from anon, authenticated, service_role;
revoke all on table public.barcodes from anon, authenticated, service_role;

grant select on table public.countries to anon, authenticated;
grant select on table public.families to anon, authenticated;
grant select on table public.styles to anon, authenticated;
grant select on table public.style_other_families to anon, authenticated;
grant select on table public.similar_styles to anon, authenticated;
grant select on table public.vessels to anon, authenticated;
grant select on table public.tags to anon, authenticated;

grant select (
  id, display_name, original_name, aliases, country_id, city, website,
  description_en, description_pt, image_name, status, rejection_reason,
  created_at, updated_at
) on table public.breweries to anon, authenticated;

grant select (
  id, display_name, original_name, aliases, brewery_id, family_id, style_id,
  country_id, abv, ibu, description_en, description_pt, image_name, status,
  rejection_reason, created_at, updated_at
) on table public.beers to anon, authenticated;

grant select on table public.beer_collaborators to anon, authenticated;
grant select on table public.beer_vessels to anon, authenticated;
grant select on table public.beer_property_tags to anon, authenticated;

grant select (id, number, beer_id, status, created_at)
  on table public.barcodes to anon, authenticated;

revoke all on function public.caller_is_admin() from public, anon, authenticated, service_role;
revoke all on function public.set_updated_at() from public, anon, authenticated, service_role;
revoke all on function public.style_other_families_keep_main_apart() from public, anon, authenticated, service_role;
revoke all on function public.beer_collaborators_not_main() from public, anon, authenticated, service_role;
revoke all on function public.beers_verified_need_verified_breweries() from public, anon, authenticated, service_role;
revoke all on function public.beer_collaborators_keep_verified_beer() from public, anon, authenticated, service_role;
revoke all on function public.beer_property_tags_only_property() from public, anon, authenticated, service_role;

grant execute on function public.caller_is_admin() to anon, authenticated;
