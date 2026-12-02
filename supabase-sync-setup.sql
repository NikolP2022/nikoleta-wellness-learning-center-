-- Nikoleta Wellness Learning Center: secure cross-device sync
-- Run once in Supabase Dashboard > SQL Editor.
create table if not exists public.learning_center_records (
 owner_id uuid not null references auth.users(id) on delete cascade,
 record_id text not null,
 payload jsonb not null default '{}'::jsonb,
 is_deleted boolean not null default false,
 updated_at timestamptz not null default now(),
 primary key (owner_id, record_id)
);
alter table public.learning_center_records enable row level security;
grant select, insert, update, delete on public.learning_center_records to authenticated;
drop policy if exists "Users read own learning center records" on public.learning_center_records;
create policy "Users read own learning center records" on public.learning_center_records for select to authenticated using (auth.uid() = owner_id);
drop policy if exists "Users insert own learning center records" on public.learning_center_records;
create policy "Users insert own learning center records" on public.learning_center_records for insert to authenticated with check (auth.uid() = owner_id);
drop policy if exists "Users update own learning center records" on public.learning_center_records;
create policy "Users update own learning center records" on public.learning_center_records for update to authenticated using (auth.uid() = owner_id) with check (auth.uid() = owner_id);
drop policy if exists "Users delete own learning center records" on public.learning_center_records;
create policy "Users delete own learning center records" on public.learning_center_records for delete to authenticated using (auth.uid() = owner_id);
insert into storage.buckets (id,name,public) values ('learning-center-files','learning-center-files',false) on conflict (id) do update set public=false;
drop policy if exists "Users read own learning center files" on storage.objects;
create policy "Users read own learning center files" on storage.objects for select to authenticated using (bucket_id='learning-center-files' and (storage.foldername(name))[1]=auth.uid()::text);
drop policy if exists "Users upload own learning center files" on storage.objects;
create policy "Users upload own learning center files" on storage.objects for insert to authenticated with check (bucket_id='learning-center-files' and (storage.foldername(name))[1]=auth.uid()::text);
drop policy if exists "Users update own learning center files" on storage.objects;
create policy "Users update own learning center files" on storage.objects for update to authenticated using (bucket_id='learning-center-files' and (storage.foldername(name))[1]=auth.uid()::text) with check (bucket_id='learning-center-files' and (storage.foldername(name))[1]=auth.uid()::text);
drop policy if exists "Users delete own learning center files" on storage.objects;
create policy "Users delete own learning center files" on storage.objects for delete to authenticated using (bucket_id='learning-center-files' and (storage.foldername(name))[1]=auth.uid()::text);
do $$
begin
 if not exists (select 1 from pg_publication_tables where pubname='supabase_realtime' and schemaname='public' and tablename='learning_center_records') then
  alter publication supabase_realtime add table public.learning_center_records;
 end if;
end $$;
