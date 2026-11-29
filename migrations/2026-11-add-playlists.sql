-- Run once in Supabase: SQL Editor -> New query -> paste -> Run.
-- Playlists for the My Account page. RLS: users only ever see/change their own.
create table if not exists playlists (
  id uuid primary key default gen_random_uuid(),
  user_id uuid references auth.users on delete cascade not null,
  name text not null,
  created_at timestamptz default now()
);
alter table playlists enable row level security;
create policy "Users manage their own playlists" on playlists
  for all using (auth.uid() = user_id) with check (auth.uid() = user_id);

create table if not exists playlist_songs (
  playlist_id uuid references playlists(id) on delete cascade not null,
  song_id text references songs(id) on delete cascade not null,
  position int not null default 0,
  added_at timestamptz default now(),
  primary key (playlist_id, song_id)
);
alter table playlist_songs enable row level security;
create policy "Users manage songs in their own playlists" on playlist_songs
  for all
  using (exists (select 1 from playlists p where p.id = playlist_id and p.user_id = auth.uid()))
  with check (exists (select 1 from playlists p where p.id = playlist_id and p.user_id = auth.uid()));
