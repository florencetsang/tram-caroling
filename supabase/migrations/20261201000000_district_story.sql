-- Each neighbourhood has a short local story (heading + description) and a source link.
alter table public.districts
  add column if not exists story_title text,
  add column if not exists source_label text,
  add column if not exists source_url text;
