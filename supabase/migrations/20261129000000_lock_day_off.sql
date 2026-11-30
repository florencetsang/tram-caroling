-- "Your ideal day off usually involves…" always shows the original Google Form response:
-- participants can no longer edit it.
revoke update on public.profiles from authenticated;
grant update (display_name, avatar_url, bio, church, socials, visible, gender, mbti, updated_at)
  on public.profiles to authenticated;

-- Re-importing the spreadsheet restores the form's day_off for already-imported rows
-- (undoing any earlier participant edits); everything else behaves as before.
create or replace function public.admin_import_participants(p_event uuid, p_rows jsonb)
returns jsonb
language plpgsql
security definer
set search_path = public
as $$
declare
  r jsonb;
  pid uuid;
  v_name text;
  v_key text;
  v_day_off text;
  added int := 0;
  merged int := 0;
  skipped int := 0;
begin
  if not public.is_event_admin(p_event) then
    raise exception 'Only hosts can add participants.';
  end if;
  for r in select value from jsonb_array_elements(p_rows) loop
    v_name := left(btrim(coalesce(r ->> 'display_name', '')), 60);
    v_key := nullif(btrim(coalesce(r ->> 'form_key', '')), '');
    v_day_off := left(nullif(btrim(r ->> 'day_off'), ''), 500);
    if v_name = '' then
      skipped := skipped + 1;
      continue;
    end if;
    if v_key is not null and exists (
      select 1 from public.profiles where event_id = p_event and form_key = v_key
    ) then
      update public.profiles set day_off = v_day_off
      where event_id = p_event and form_key = v_key and day_off is distinct from v_day_off;
      skipped := skipped + 1;
      continue;
    end if;
    pid := null;
    if v_key is not null then
      select id into pid from public.profiles
      where event_id = p_event and form_key is null and lower(display_name) = lower(v_name)
      limit 1;
    end if;
    if pid is not null then
      update public.profiles set
        form_key = v_key,
        gender = coalesce(gender, left(nullif(btrim(r ->> 'gender'), ''), 40)),
        day_off = v_day_off,
        mbti = coalesce(mbti, left(nullif(btrim(r ->> 'mbti'), ''), 20))
      where id = pid;
      insert into public.prayer_cards (profile_id, conversation_starter, prayer_request)
      values (
        pid,
        left(nullif(btrim(r ->> 'conversation_starter'), ''), 1000),
        left(nullif(btrim(r ->> 'prayer_request'), ''), 2000)
      )
      on conflict (profile_id) do update set
        conversation_starter = coalesce(prayer_cards.conversation_starter, excluded.conversation_starter),
        prayer_request = coalesce(prayer_cards.prayer_request, excluded.prayer_request);
      merged := merged + 1;
      continue;
    end if;
    insert into public.profiles (event_id, display_name, gender, day_off, mbti, form_key)
    values (
      p_event,
      v_name,
      left(nullif(btrim(r ->> 'gender'), ''), 40),
      v_day_off,
      left(nullif(btrim(r ->> 'mbti'), ''), 20),
      v_key
    )
    returning id into pid;
    insert into public.prayer_cards (profile_id, conversation_starter, prayer_request)
    values (
      pid,
      left(nullif(btrim(r ->> 'conversation_starter'), ''), 1000),
      left(nullif(btrim(r ->> 'prayer_request'), ''), 2000)
    );
    insert into public.sign_in_codes (profile_id, code) values (pid, public.generate_sign_in_code());
    added := added + 1;
  end loop;
  return jsonb_build_object('added', added, 'merged', merged, 'skipped', skipped);
end;
$$;
