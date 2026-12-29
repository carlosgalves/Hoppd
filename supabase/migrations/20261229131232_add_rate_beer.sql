-- Rating a beer (UC-RAT-01). It runs with the owner's rights, because apps can't
-- write ratings. Visitors may call it, so that they get signed_out as an answer.

create function public.rate_beer(
  p_rating_id uuid,
  p_beer_id uuid,
  p_aroma numeric,
  p_taste numeric,
  p_aftertaste numeric,
  p_tasted_on date,
  p_today date,
  p_change_id uuid,
  p_vessel_id uuid default null
)
returns void
language plpgsql
security definer
set search_path = ''
as $$
declare
  v_user_id uuid := (select auth.uid());
  v_score numeric;
begin
  -- R-ACC-12: an account without a profile can do only what a visitor can.
  if v_user_id is null or not public.caller_has_profile() then
    raise exception 'signed_out' using errcode = 'PT401';
  end if;

  if p_rating_id is null or p_change_id is null or p_today is null
    or p_tasted_on is null or not isfinite(p_tasted_on)
  then
    raise exception 'invalid_request' using errcode = 'PT400';
  end if;

  -- NFR-24: first, so that the same change sent twice at once waits here for the
  -- other. A refusal below undoes it (ADR 0020).
  insert into public.applied_changes (user_id, change_id)
  values (v_user_id, p_change_id)
  on conflict (user_id, change_id) do nothing;
  if not found then
    return;
  end if;

  -- R-RAT-14
  perform 1
  from public.beers
  where id = p_beer_id
    and (status = 'verified' or submitted_by = v_user_id)
  for key share;
  if not found then
    raise exception 'not_found' using errcode = 'PT404';
  end if;

  -- R-RAT-01
  foreach v_score in array array[p_aroma, p_taste, p_aftertaste] loop
    if v_score is null or v_score not between 0.5 and 5 or v_score * 2 <> trunc(v_score * 2) then
      raise exception 'score_not_allowed' using errcode = 'PT422';
    end if;
  end loop;

  -- R-RAT-10: today on the device, which can be a day ahead of the server.
  if p_tasted_on > p_today then
    raise exception 'tasted_on_in_future' using errcode = 'PT422';
  end if;

  if p_vessel_id is not null then
    perform 1 from public.vessels where id = p_vessel_id for key share;
    if not found then
      raise exception 'vessel_not_found' using errcode = 'PT422';
    end if;
  end if;

  insert into public.ratings (
    id, beer_id, user_id, aroma, taste, aftertaste, vessel_id, tasted_on
  )
  values (
    p_rating_id, p_beer_id, v_user_id, p_aroma, p_taste, p_aftertaste, p_vessel_id, p_tasted_on
  )
  on conflict (id) do nothing;
  if not found then
    raise exception 'invalid_request'
      using errcode = 'PT400', detail = 'Another rating has this ID.';
  end if;
end;
$$;

revoke all on function public.rate_beer(uuid, uuid, numeric, numeric, numeric, date, date, uuid, uuid)
  from public, anon, authenticated, service_role;
grant execute on function public.rate_beer(uuid, uuid, numeric, numeric, numeric, date, date, uuid, uuid)
  to anon, authenticated;
