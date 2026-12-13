alter table public.event_roles drop constraint event_roles_role_check;
alter table public.event_roles add constraint event_roles_role_check
  check (role in ('admin', 'participant', 'song_leader'));

create function public.is_song_leader(p_event uuid default null)
returns boolean
language sql
stable
security definer
set search_path = public
as $$
  select exists (
    select 1
    from public.event_roles r
    join public.profiles p on p.id = r.profile_id and p.event_id = r.event_id
    where r.profile_id = public.current_profile_id() and r.role = 'song_leader'
      and (p_event is null or r.event_id = p_event)
  );
$$;

create or replace function public.is_my_prayer_partner(pid uuid)
returns boolean
language sql
stable
security definer
set search_path = public
as $$
  select not public.is_song_leader() and exists (
    select 1
    from public.prayer_partners me
    join public.prayer_partners them
      on them.event_id = me.event_id and them.group_no = me.group_no and them.profile_id <> me.profile_id
    join public.event_state s on s.event_id = me.event_id and s.prayer_partners_on
    where me.profile_id = public.current_profile_id() and them.profile_id = pid
      and not exists (
        select 1 from public.event_roles r
        where r.event_id = them.event_id and r.profile_id = them.profile_id and r.role = 'song_leader'
      )
  );
$$;

-- Me still has access to the signed-in person's own profile and prayer card.
create policy "song leaders read only their own profile" on public.profiles
  as restrictive for select to authenticated
  using (id = public.current_profile_id() or not public.is_song_leader());

create policy "song leaders do not read prayer groups" on public.prayer_partners
  as restrictive for select to authenticated
  using (not public.is_song_leader());

create policy "song leaders do not read pairing reasons" on public.prayer_group_reasons
  as restrictive for select to authenticated
  using (not public.is_song_leader());

create function public.set_participant_role(p_event uuid, p_profile uuid, p_role text)
returns void
language plpgsql
security definer
set search_path = public
as $$
begin
  if not public.is_event_admin(p_event) then
    raise exception 'Only admins can change participant roles.' using errcode = '42501';
  end if;
  if p_role is null or p_role not in ('participant', 'song_leader') then
    raise exception 'Choose Participant or Song leader.' using errcode = '22023';
  end if;

  insert into public.event_roles (event_id, profile_id, role)
  select p_event, id, p_role from public.profiles where id = p_profile and event_id = p_event
  on conflict (event_id, profile_id) do update set role = excluded.role
    where event_roles.role <> 'admin';
  if not found then
    raise exception 'Only non-Admin accounts in this event can change roles.' using errcode = '22023';
  end if;
end;
$$;

create function public.update_live_state(p_event uuid, p_patch jsonb)
returns public.event_state
language plpgsql
security definer
set search_path = public
as $$
declare
  v_admin boolean := public.is_event_admin(p_event);
  v_song uuid;
  v_state public.event_state;
begin
  if p_event is null or (not v_admin and not public.is_song_leader(p_event)) then
    raise exception 'Only admins and song leaders can update the live event.' using errcode = '42501';
  end if;
  if jsonb_typeof(p_patch) is distinct from 'object' or p_patch = '{}'::jsonb then
    raise exception 'Provide at least one live event field.' using errcode = '22023';
  end if;
  if not v_admin and (p_patch - array['current_song_id', 'current_section', 'announcement']) <> '{}'::jsonb then
    raise exception 'Song leaders can only change the song, section, and announcement.' using errcode = '42501';
  end if;
  if exists (
    select 1 from jsonb_each(p_patch) as field
    where case
      when field.key in ('current_song_id', 'current_section', 'announcement', 'district_override_id')
        then jsonb_typeof(field.value) not in ('string', 'null')
      when field.key = 'prayer_partners_on' then jsonb_typeof(field.value) <> 'boolean'
      else true
    end
  ) then
    raise exception 'Invalid live event field or value.' using errcode = '22023';
  end if;

  v_song := (p_patch ->> 'current_song_id')::uuid;
  if v_song is not null and not exists (
    select 1 from public.songs where id = v_song and event_id = p_event
  ) then
    raise exception 'Choose a song from this event.' using errcode = '22023';
  end if;
  if v_admin then
    insert into public.event_state (event_id) values (p_event) on conflict (event_id) do nothing;
  end if;

  -- Absent keys leave the latest database values alone; explicit nulls clear them.
  update public.event_state as s set
    current_song_id = case when p_patch ? 'current_song_id' then v_song else s.current_song_id end,
    current_section = case when p_patch ? 'current_section' then p_patch ->> 'current_section' else s.current_section end,
    announcement = case when p_patch ? 'announcement' then p_patch ->> 'announcement' else s.announcement end,
    district_override_id = case when p_patch ? 'district_override_id'
      then (p_patch ->> 'district_override_id')::uuid else s.district_override_id end,
    prayer_partners_on = case when p_patch ? 'prayer_partners_on'
      then (p_patch ->> 'prayer_partners_on')::boolean else s.prayer_partners_on end,
    updated_at = clock_timestamp(),
    updated_by = auth.uid()
  where s.event_id = p_event
  returning s.* into v_state;
  if not found then
    raise exception 'The live event is not set up.';
  end if;
  return v_state;
end;
$$;

revoke all on function public.is_song_leader(uuid) from public, anon;
revoke all on function public.set_participant_role(uuid, uuid, text) from public, anon;
revoke all on function public.update_live_state(uuid, jsonb) from public, anon;
grant execute on function public.is_song_leader(uuid) to authenticated;
grant execute on function public.set_participant_role(uuid, uuid, text) to authenticated;
grant execute on function public.update_live_state(uuid, jsonb) to authenticated;
