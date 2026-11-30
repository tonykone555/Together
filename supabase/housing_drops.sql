create table public.drops (
id uuid primary key default gen_random_uuid(), owner uuid not null references public.profiles(id) on delete cascade,
title text not null check(char_length(btrim(title)) between 3 and 90), description text not null check(char_length(btrim(description)) between 1 and 1000),
city text not null check(char_length(city) between 1 and 200), country text not null check(char_length(country)<=100), location_key text not null check(char_length(location_key) between 1 and 160),
latitude double precision not null check(latitude between -85 and 85), longitude double precision not null check(longitude between -180 and 180),
budget integer not null check(budget between 1 and 20000), intent text not null check(intent in ('Rent together','Has a room','Relocating')), places integer not null check(places between 1 and 10), move_in date,
created_at timestamptz not null default now(), expires_at timestamptz not null default (now()+interval '7 days'),
check(expires_at>created_at and expires_at<=created_at+interval '7 days'), check(latitude=round(latitude::numeric,2)::double precision and longitude=round(longitude::numeric,2)::double precision));
alter table public.drops enable row level security;
revoke all on public.drops from anon, authenticated;
grant select,insert,delete on public.drops to authenticated;
create policy drops_read on public.drops for select to authenticated using (owner=(select auth.uid()) or (expires_at>now() and exists(select 1 from public.profiles p where p.id=drops.owner and p.visible) and not exists(select 1 from public.blocks b where (b.owner=(select auth.uid()) and b.blocked=drops.owner) or (b.blocked=(select auth.uid()) and b.owner=drops.owner))));
create policy drops_create on public.drops for insert to authenticated with check(owner=(select auth.uid()) and created_at between now()-interval '5 minutes' and now()+interval '1 minute' and exists(select 1 from public.profiles p where p.id=(select auth.uid()) and p.visible));
create policy drops_delete on public.drops for delete to authenticated using(owner=(select auth.uid()));
create index drops_location_idx on public.drops(location_key,expires_at);
create index drops_owner_idx on public.drops(owner);
