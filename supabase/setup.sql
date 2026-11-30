-- Run in a dedicated Together Supabase project.
create table public.profiles (
 id uuid primary key references auth.users(id) on delete cascade,
 name text not null check(char_length(name) between 1 and 60),
 age integer not null check(age between 18 and 120),
 city text not null check(city in ('Málaga','Marbella','Fuengirola','Estepona','Torremolinos','Benalmádena')),
 budget integer not null check(budget between 1 and 20000),
 intent text not null check(intent in ('Rent together','Has a room','Relocating')),
 move_in date, languages text check(char_length(languages)<=120), bio text check(char_length(bio)<=1000),
 photo_path text, visible boolean not null default false, updated_at timestamptz not null default now()
);
create table public.blocks (owner uuid references auth.users on delete cascade, blocked uuid references auth.users on delete cascade, primary key(owner,blocked), check(owner<>blocked));
create table public.messages (id bigint generated always as identity primary key, sender uuid not null references auth.users on delete cascade, recipient uuid not null references auth.users on delete cascade, body text not null check(char_length(body) between 1 and 2000), created_at timestamptz default now(), check(sender<>recipient));
create table public.shortlist (owner uuid references auth.users on delete cascade, person uuid references public.profiles on delete cascade, primary key(owner,person), check(owner<>person));
create table public.reports (id bigint generated always as identity primary key, reporter uuid not null references auth.users on delete cascade, subject uuid not null references auth.users on delete cascade, reason text not null check(char_length(reason) between 1 and 1000), created_at timestamptz default now());
alter table public.profiles enable row level security;
alter table public.blocks enable row level security;
alter table public.messages enable row level security;
alter table public.shortlist enable row level security;
alter table public.reports enable row level security;
grant select,insert,update,delete on public.profiles,public.blocks,public.shortlist to authenticated;
grant select,insert on public.messages to authenticated;
grant insert on public.reports to authenticated;
grant usage,select on sequence public.messages_id_seq,public.reports_id_seq to authenticated;
create policy block_read on public.blocks for select to authenticated using(auth.uid() in (owner,blocked));
create policy block_add on public.blocks for insert to authenticated with check(owner=auth.uid());
create policy block_remove on public.blocks for delete to authenticated using(owner=auth.uid());
create policy profile_read on public.profiles for select to authenticated using(id=auth.uid() or (visible and not exists(select 1 from public.blocks b where (b.owner=auth.uid() and b.blocked=id) or (b.blocked=auth.uid() and b.owner=id))));
create policy profile_add on public.profiles for insert to authenticated with check(id=auth.uid());
create policy profile_edit on public.profiles for update to authenticated using(id=auth.uid()) with check(id=auth.uid());
create policy profile_delete on public.profiles for delete to authenticated using(id=auth.uid());
create policy message_read on public.messages for select to authenticated using(auth.uid() in (sender,recipient));
create policy message_add on public.messages for insert to authenticated with check(sender=auth.uid() and exists(select 1 from public.profiles p where p.id=recipient and p.visible) and not exists(select 1 from public.blocks b where (b.owner=sender and b.blocked=recipient) or (b.owner=recipient and b.blocked=sender)));
create policy shortlist_read on public.shortlist for select to authenticated using(owner=auth.uid());
create policy shortlist_add on public.shortlist for insert to authenticated with check(owner=auth.uid() and exists(select 1 from public.profiles p where p.id=person and p.visible));
create policy shortlist_delete on public.shortlist for delete to authenticated using(owner=auth.uid());
create policy report_add on public.reports for insert to authenticated with check(reporter=auth.uid() and subject<>reporter);
create index message_sender_idx on public.messages(sender,created_at);
create index message_recipient_idx on public.messages(recipient,created_at);
insert into storage.buckets(id,name,public,file_size_limit,allowed_mime_types) values('together-photos','together-photos',false,5242880,array['image/jpeg','image/png','image/webp']);
create policy photo_read on storage.objects for select to authenticated using(bucket_id='together-photos' and ((storage.foldername(name))[1]=auth.uid()::text or exists(select 1 from public.profiles p where p.id::text=(storage.foldername(name))[1] and p.visible and p.photo_path=name)));
create policy photo_add on storage.objects for insert to authenticated with check(bucket_id='together-photos' and (storage.foldername(name))[1]=auth.uid()::text);
create policy photo_update on storage.objects for update to authenticated using(bucket_id='together-photos' and (storage.foldername(name))[1]=auth.uid()::text) with check(bucket_id='together-photos' and (storage.foldername(name))[1]=auth.uid()::text);
create policy photo_delete on storage.objects for delete to authenticated using(bucket_id='together-photos' and (storage.foldername(name))[1]=auth.uid()::text);
