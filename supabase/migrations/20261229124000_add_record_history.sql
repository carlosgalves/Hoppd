-- The one way to write to the History. Every Backoffice function calls it in
-- its own transaction, so the change and its entry are saved together (R-BO-49).

create function public.record_history(
  p_action text,
  p_items jsonb,
  p_reason text default null
)
returns uuid
language plpgsql
security definer
set search_path = ''
as $$
declare
  v_admin_email text;
  v_entry_id uuid;
begin
  if public.caller_is_admin() then
    -- From the account, because the caller could be wrong about who they are.
    select email into v_admin_email
    from auth.users
    where id = (select auth.uid());
  end if;
  if v_admin_email is null then
    raise exception 'not_found' using errcode = 'PT404';
  end if;

  -- jsonb_agg gives null without rows. Recording that as "no items" would hide a mistake.
  if p_items is null or jsonb_typeof(p_items) <> 'array' then
    raise exception 'invalid_request'
      using errcode = 'P0001', detail = 'The items are not a list.';
  end if;

  insert into public.history_entries (admin_email, action, reason)
  values (v_admin_email, p_action, case when p_reason ~ '\S' then p_reason end)
  returning id into v_entry_id;

  insert into public.history_items (entry_id, position, item_type, item_id, item_name, changes)
  select
    v_entry_id,
    items.position,
    items.item ->> 'item_type',
    (items.item ->> 'item_id')::uuid,
    items.item ->> 'item_name',
    nullif(items.item -> 'changes', 'null'::jsonb)
  from jsonb_array_elements(p_items) with ordinality as items(item, position);

  return v_entry_id;
end;
$$;

-- Only functions with the owner's rights can call it.
revoke all on function public.record_history(text, jsonb, text)
  from public, anon, authenticated, service_role;
