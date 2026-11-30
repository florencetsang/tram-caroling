-- Prayer cards (conversation starter + prayer request) are no longer editable by
-- participants; only hosts can change them (import RPCs are security definer).
drop policy if exists "prayer cards insert own" on public.prayer_cards;
drop policy if exists "prayer cards update own" on public.prayer_cards;

create policy "prayer cards insert by hosts" on public.prayer_cards for insert to authenticated
  with check (public.is_profile_admin(profile_id));
create policy "prayer cards update by hosts" on public.prayer_cards for update to authenticated
  using (public.is_profile_admin(profile_id)) with check (public.is_profile_admin(profile_id));
