create table if not exists public.teams (
  id uuid primary key default gen_random_uuid(),
  pin text not null,
  gender text not null check (gender in ('M', 'F')),
  ratio int not null check (ratio in (2, 3, 4)),
  name text not null,
  intro text not null,
  tags jsonb not null default '[]'::jsonb,
  members jsonb not null default '[]'::jsonb,
  status text not null default 'WAITING' check (status in ('WAITING', 'MATCHED', 'CLOSED')),
  created_at timestamptz not null default now()
);

create table if not exists public.offers (
  id uuid primary key default gen_random_uuid(),
  from_team_id uuid references public.teams(id) on delete cascade,
  to_team_id uuid references public.teams(id) on delete cascade,
  message text not null,
  status text not null default 'PENDING' check (status in ('PENDING', 'ACCEPTED', 'REJECTED')),
  created_at timestamptz not null default now()
);

create table if not exists public.chat_messages (
  id uuid primary key default gen_random_uuid(),
  room_id text not null,
  sender_label text not null,
  message text not null,
  is_mine boolean not null default false,
  created_at timestamptz not null default now()
);

alter table public.teams enable row level security;
alter table public.offers enable row level security;
alter table public.chat_messages enable row level security;

create policy "mvp_public_teams_all" on public.teams for all using (true) with check (true);
create policy "mvp_public_offers_all" on public.offers for all using (true) with check (true);
create policy "mvp_public_chat_all" on public.chat_messages for all using (true) with check (true);

alter publication supabase_realtime add table public.teams;
alter publication supabase_realtime add table public.offers;
alter publication supabase_realtime add table public.chat_messages;
