-- Every participant is listed; visibility is no longer an editable preference.
update public.profiles set visible = true where visible is distinct from true;

alter table public.profiles
  alter column visible set default true,
  add constraint profiles_always_visible check (visible = true);

revoke update (visible) on public.profiles from authenticated;
