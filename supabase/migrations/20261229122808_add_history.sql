-- The Backoffice History: who changed what, and when (R-BO-49 to R-BO-52).
-- Only Admins read it, and nobody can change it through the API.

create table public.history_entries (
  id uuid primary key default gen_random_uuid(),
  -- Text and not a reference, so that an entry outlives the Admin's account.
  admin_email text not null,
  action text not null,
  reason text,
  created_at timestamptz not null default now(),
  constraint history_entries_admin_email_not_blank check (admin_email ~ '\S'),
  constraint history_entries_action_format check (action ~ '^[a-z][a-z0-9_]{0,49}$'),
  constraint history_entries_reason_length check (reason is null or char_length(reason) between 1 and 2000)
);

create index history_entries_created_at_idx on public.history_entries (created_at desc);

create table public.history_items (
  entry_id uuid not null references public.history_entries (id),
  position integer not null,
  item_type text not null,
  -- R-BO-50: no foreign key, so that deleting the item leaves its History alone.
  item_id uuid,
  item_name text not null,
  changes jsonb,
  primary key (entry_id, position),
  constraint history_items_position_positive check (position >= 1),
  constraint history_items_item_type_known check (
    item_type in (
      'beer', 'brewery', 'family', 'style', 'property_tag', 'review_tag',
      'vessel', 'country', 'barcode', 'review'
    )
  ),
  constraint history_items_item_name_not_blank check (item_name ~ '\S'),
  constraint history_items_item_name_length check (char_length(item_name) <= 200),
  constraint history_items_changes_is_object check (changes is null or jsonb_typeof(changes) = 'object')
);

create index history_items_item_type_item_id_idx on public.history_items (item_type, item_id);

alter table public.history_entries enable row level security;
alter table public.history_items enable row level security;

create policy "Admins read the History"
on public.history_entries for select to authenticated
using ((select public.caller_is_admin()));

create policy "Admins read the items in the History"
on public.history_items for select to authenticated
using ((select public.caller_is_admin()));

revoke all on table public.history_entries from anon, authenticated, service_role;
revoke all on table public.history_items from anon, authenticated, service_role;

grant select on table public.history_entries to authenticated;
grant select on table public.history_items to authenticated;
