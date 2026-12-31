-- 1. Buat tabel photos
create table if not exists public.photos (
  id bigint generated always as identity primary key,
  title text not null,
  description text,
  image_url text not null,
  image_path text not null,
  created_at timestamptz not null default now()
);

-- 2. Aktifkan Row Level Security (RLS)
alter table public.photos enable row level security;

-- 3. Policy akses publik untuk praktikum (baca, tambah, ubah, hapus)
create policy "Public read photos"
  on public.photos for select
  using (true);

create policy "Public insert photos"
  on public.photos for insert
  with check (true);

create policy "Public update photos"
  on public.photos for update
  using (true)
  with check (true);

create policy "Public delete photos"
  on public.photos for delete
  using (true);

-- 4. Aktifkan Realtime pada tabel photos
alter publication supabase_realtime add table public.photos;

-- 5. Policy Storage untuk bucket photos (pastikan bucket 'photos' diset Public)
create policy "Public read storage photos"
  on storage.objects for select
  using (bucket_id = 'photos');

create policy "Public upload storage photos"
  on storage.objects for insert
  with check (bucket_id = 'photos');

create policy "Public delete storage photos"
  on storage.objects for delete
  using (bucket_id = 'photos');