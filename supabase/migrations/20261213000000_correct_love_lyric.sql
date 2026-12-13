update public.songs
set chordpro = replace(
  chordpro,
  '[Bb]哪裡有愛[Csus4]無盡[C]頭',
  '[Bb]哪裡會有愛[Csus4]無盡[C]頭'
)
where id = '00000000-0000-0000-0003-000000000004'
  and event_id = '00000000-0000-0000-0000-000000000001'
  and position('[Bb]哪裡有愛[Csus4]無盡[C]頭' in chordpro) > 0;
