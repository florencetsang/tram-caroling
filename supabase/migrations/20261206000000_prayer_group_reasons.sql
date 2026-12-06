-- Why each prayer pair was matched, written by hosts and shown to that pair only.
create table public.prayer_group_reasons (
  event_id uuid not null references public.events (id) on delete cascade,
  group_no int not null,
  reason text not null check (char_length(reason) <= 2000),
  updated_at timestamptz not null default now(),
  primary key (event_id, group_no)
);

alter table public.prayer_group_reasons enable row level security;

create policy "prayer reasons readable" on public.prayer_group_reasons for select to authenticated
  using (
    public.is_event_admin(event_id)
    or (
      public.prayer_session_on(event_id)
      and exists (
        select 1 from public.prayer_partners me
        where me.event_id = prayer_group_reasons.event_id
          and me.group_no = prayer_group_reasons.group_no
          and me.profile_id = public.current_profile_id()
      )
    )
  );
create policy "prayer reasons managed by admins" on public.prayer_group_reasons for all to authenticated
  using (public.is_event_admin(event_id)) with check (public.is_event_admin(event_id));
