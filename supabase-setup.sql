create table meetings (
  id text primary key,
  user_id uuid not null default auth.uid() references auth.users on delete cascade,
  data jsonb not null,
  updated bigint not null,
  deleted boolean not null default false
);
alter table meetings enable row level security;
create policy "own meetings" on meetings for all
  using (user_id = auth.uid()) with check (user_id = auth.uid());

create table prefs (
  user_id uuid primary key default auth.uid() references auth.users on delete cascade,
  data jsonb not null,
  updated bigint not null
);
alter table prefs enable row level security;
create policy "own prefs" on prefs for all
  using (user_id = auth.uid()) with check (user_id = auth.uid());

insert into storage.buckets (id, name, public) values ('audio', 'audio', false);
create policy "own audio" on storage.objects for all
  using (bucket_id = 'audio' and (storage.foldername(name))[1] = auth.uid()::text)
  with check (bucket_id = 'audio' and (storage.foldername(name))[1] = auth.uid()::text);

grant select, insert, update, delete on table public.meetings to authenticated;
grant select, insert, update, delete on table public.prefs to authenticated;
