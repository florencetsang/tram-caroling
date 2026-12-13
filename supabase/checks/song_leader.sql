-- Run against a disposable migrated Supabase database as postgres. No seed data is required.
begin;
set local plpgsql.check_asserts = on;

insert into public.events (id, name) values
  ('c0000000-0000-0000-0000-000000000001', 'Role check'),
  ('c0000000-0000-0000-0000-000000000002', 'Other event');
insert into auth.users (id) values
  ('c0000000-0000-0000-0000-000000000011'),
  ('c0000000-0000-0000-0000-000000000012'),
  ('c0000000-0000-0000-0000-000000000013');
insert into public.profiles (id, event_id, display_name) values
  ('c0000000-0000-0000-0000-000000000021', 'c0000000-0000-0000-0000-000000000001', 'Test admin'),
  ('c0000000-0000-0000-0000-000000000022', 'c0000000-0000-0000-0000-000000000001', 'Test singer'),
  ('c0000000-0000-0000-0000-000000000023', 'c0000000-0000-0000-0000-000000000001', 'Test partner'),
  ('c0000000-0000-0000-0000-000000000024', 'c0000000-0000-0000-0000-000000000002', 'Other account');
insert into public.profile_logins (user_id, profile_id) values
  ('c0000000-0000-0000-0000-000000000011', 'c0000000-0000-0000-0000-000000000021'),
  ('c0000000-0000-0000-0000-000000000013', 'c0000000-0000-0000-0000-000000000023');
insert into public.sign_in_codes (profile_id, code) values
  ('c0000000-0000-0000-0000-000000000022', 'SYNGR234');
insert into public.event_roles (event_id, profile_id, role) values
  ('c0000000-0000-0000-0000-000000000001', 'c0000000-0000-0000-0000-000000000021', 'admin');
insert into public.prayer_cards (profile_id, prayer_request) values
  ('c0000000-0000-0000-0000-000000000022', 'Test request'),
  ('c0000000-0000-0000-0000-000000000023', 'Partner request');
insert into public.prayer_partners (profile_id, event_id, group_no) values
  ('c0000000-0000-0000-0000-000000000022', 'c0000000-0000-0000-0000-000000000001', 1),
  ('c0000000-0000-0000-0000-000000000023', 'c0000000-0000-0000-0000-000000000001', 1);
insert into public.prayer_group_reasons (event_id, group_no, reason) values
  ('c0000000-0000-0000-0000-000000000001', 1, 'Test reason');
insert into public.districts (id, event_id, name, start_lat, start_lng) values
  ('c0000000-0000-0000-0000-000000000031', 'c0000000-0000-0000-0000-000000000001', 'Test district', 0, 0);
insert into public.songs (id, event_id, title) values
  ('c0000000-0000-0000-0000-000000000041', 'c0000000-0000-0000-0000-000000000001', 'Test song'),
  ('c0000000-0000-0000-0000-000000000042', 'c0000000-0000-0000-0000-000000000002', 'Other song');

set local role authenticated;
do $$
declare
  event_id constant uuid := 'c0000000-0000-0000-0000-000000000001';
  admin_id constant uuid := 'c0000000-0000-0000-0000-000000000021';
  singer_id constant uuid := 'c0000000-0000-0000-0000-000000000022';
  partner_id constant uuid := 'c0000000-0000-0000-0000-000000000023';
  district_id constant uuid := 'c0000000-0000-0000-0000-000000000031';
  song_id constant uuid := 'c0000000-0000-0000-0000-000000000041';
  admin_auth constant text := 'c0000000-0000-0000-0000-000000000011';
  singer_auth constant text := 'c0000000-0000-0000-0000-000000000012';
  partner_auth constant text := 'c0000000-0000-0000-0000-000000000013';
  state public.event_state;
begin
  perform set_config('request.jwt.claim.sub', admin_auth, true);
  perform public.update_live_state(event_id, jsonb_build_object('district_override_id', district_id, 'prayer_partners_on', true));
  assert not has_function_privilege('anon', 'public.update_live_state(uuid,jsonb)', 'execute');
  assert not has_function_privilege('anon', 'public.set_participant_role(uuid,uuid,text)', 'execute');

  begin
    perform public.set_participant_role(event_id, admin_id, 'song_leader');
    raise exception 'An existing Admin must not be changed';
  exception when invalid_parameter_value then null;
  end;
  begin
    perform public.set_participant_role(event_id, 'c0000000-0000-0000-0000-000000000024', 'song_leader');
    raise exception 'An account from another event must not be changed';
  exception when invalid_parameter_value then null;
  end;

  perform set_config('request.jwt.claim.sub', singer_auth, true);
  assert public.claim_sign_in('SYNG-R234') = singer_id;
  assert exists (select 1 from public.profiles where id = partner_id), 'Participants keep People access';
  assert public.is_my_prayer_partner(partner_id), 'Participants keep their pairing';
  begin
    perform public.update_live_state(event_id, '{"announcement":"Not authorised"}');
    raise exception 'Participants must not update live state';
  exception when insufficient_privilege then null;
  end;

  perform set_config('request.jwt.claim.sub', admin_auth, true);
  perform public.set_participant_role(event_id, singer_id, 'song_leader');

  perform set_config('request.jwt.claim.sub', singer_auth, true);
  assert public.current_profile_id() = singer_id, 'Promotion preserves the active sign-in';
  assert (select array_agg(id) from public.profiles) = array[singer_id], 'Only their own profile is visible';
  assert exists (select 1 from public.prayer_cards where profile_id = singer_id), 'Their Me card is still visible';
  assert not exists (select 1 from public.prayer_cards where profile_id <> singer_id);
  assert not exists (select 1 from public.prayer_partners);
  assert not exists (select 1 from public.prayer_group_reasons);
  assert not exists (select 1 from public.sign_in_codes);
  assert not public.is_my_prayer_partner(partner_id);
  update public.profiles set bio = 'Updated via Me' where id = singer_id;
  assert found, 'The Song leader can edit their own profile';
  update public.profiles set bio = 'Not authorised' where id = partner_id;
  assert not found, 'The Song leader cannot edit another profile';

  state := public.update_live_state(event_id, jsonb_build_object('current_song_id', song_id, 'current_section', 'Verse 1'));
  assert state.current_song_id = song_id and state.current_section = 'Verse 1';
  state := public.update_live_state(event_id, '{"current_section":"Chorus"}');
  assert state.current_song_id = song_id and state.current_section = 'Chorus';
  state := public.update_live_state(event_id, '{"announcement":"Test notice"}');
  assert state.announcement = 'Test notice' and state.current_song_id = song_id;
  assert state.district_override_id = district_id and state.prayer_partners_on, 'Other fields survive the patch';
  state := public.update_live_state(event_id, '{"current_song_id":null,"current_section":null,"announcement":null}');
  assert state.current_song_id is null and state.current_section is null and state.announcement is null;

  begin
    perform public.update_live_state(event_id, '{"announcement":"No","prayer_partners_on":false}');
    raise exception 'A mixed-privilege patch must be rejected entirely';
  exception when insufficient_privilege then null;
  end;
  begin
    perform public.update_live_state(event_id, '{"district_override_id":null}');
    raise exception 'A Song leader must not change the district';
  exception when insufficient_privilege then null;
  end;
  begin
    perform public.update_live_state(event_id, '{"current_song_id":"c0000000-0000-0000-0000-000000000042"}');
    raise exception 'A song from another event must not be set';
  exception when invalid_parameter_value then null;
  end;
  update public.event_state s set announcement = 'Not authorised' where s.event_id = state.event_id;
  assert not found, 'A Song leader must use the limited RPC';
  begin
    perform public.set_participant_role(event_id, singer_id, 'participant');
    raise exception 'A Song leader must not manage roles';
  exception when insufficient_privilege then null;
  end;

  perform set_config('request.jwt.claim.sub', partner_auth, true);
  assert not public.is_my_prayer_partner(singer_id), 'An old pairing does not reveal the Song leader card';
  assert not exists (select 1 from public.prayer_cards where profile_id = singer_id);

  perform set_config('request.jwt.claim.sub', admin_auth, true);
  assert exists (select 1 from public.prayer_partners where profile_id = singer_id), 'The assignment is preserved for Admins';
  assert exists (select 1 from public.sign_in_codes where profile_id = singer_id), 'Admins still see sign-in IDs';
  perform public.set_participant_role(event_id, singer_id, 'participant');

  perform set_config('request.jwt.claim.sub', singer_auth, true);
  assert public.claim_sign_in('SYNG-R234') = singer_id, 'Revocation preserves the sign-in ID';
  assert public.is_my_prayer_partner(partner_id), 'Participant access returns when the role is removed';
  begin
    perform public.update_live_state(event_id, '{"announcement":"No longer authorised"}');
    raise exception 'Live privileges must end on revocation';
  exception when insufficient_privilege then null;
  end;
end;
$$;

rollback;
