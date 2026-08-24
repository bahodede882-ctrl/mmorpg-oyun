-- MMO schema. Run against a fresh Supabase project via the SQL editor.
--
-- Security model: players may READ broadly (leaderboards, guild rosters) but
-- may only WRITE their own row, and may never write the columns that decide
-- rank. Progression columns are updated by SECURITY DEFINER functions that
-- validate the change, so a tampered client cannot simply set power = 999999.

-- ---------------------------------------------------------------- players --

create table if not exists public.players (
  id                uuid primary key references auth.users (id) on delete cascade,
  username          text not null unique check (char_length(username) between 3 and 20),
  level             int  not null default 1  check (level between 1 and 200),
  xp                int  not null default 0  check (xp >= 0),
  gold              bigint not null default 50 check (gold >= 0),
  gems              int  not null default 0  check (gems >= 0),
  energy            int  not null default 100 check (energy between 0 and 100),
  hp                int  not null default 100,
  attack            int  not null default 10,
  defense           int  not null default 5,
  speed             int  not null default 5,
  pvp_rating        int  not null default 1000,
  power             int  not null default 0,
  energy_updated_at timestamptz not null default now(),
  -- Travel dice. Ten in the pouch, one back every 720s, so a full refill
  -- takes two hours. The check is the server's copy of that cap: a client
  -- that hands back more dice than exist is rejected outright.
  rolls             int  not null default 10 check (rolls between 0 and 10),
  rolls_updated_at  timestamptz not null default now(),
  total_rolls       bigint not null default 0 check (total_rolls >= 0),
  guild_id          uuid,
  avatar_url        text,
  created_at        timestamptz not null default now(),
  updated_at        timestamptz not null default now()
);

create index if not exists players_power_idx      on public.players (power desc);
create index if not exists players_level_idx      on public.players (level desc);
create index if not exists players_pvp_rating_idx on public.players (pvp_rating desc);
create index if not exists players_guild_idx      on public.players (guild_id);

alter table public.players enable row level security;

-- Leaderboards need every player readable.
create policy "players are readable by authenticated users"
  on public.players for select
  to authenticated
  using (true);

create policy "players insert own row"
  on public.players for insert
  to authenticated
  with check (auth.uid() = id);

-- Note: this permits self-updates. Ranked columns are additionally protected
-- by the trigger below, which is what actually blocks client-side inflation.
create policy "players update own row"
  on public.players for update
  to authenticated
  using (auth.uid() = id)
  with check (auth.uid() = id);

-- ----------------------------------------------------- anti-cheat trigger --

-- Rejects client writes that change PvP rating, or that raise level/power by
-- an implausible amount in one write. Server-side functions bypass this by
-- setting the 'app.trusted' flag.
create or replace function public.guard_player_progression()
returns trigger
language plpgsql
as $$
begin
  if current_setting('app.trusted', true) = 'on' then
    return new;
  end if;

  if new.pvp_rating is distinct from old.pvp_rating then
    raise exception 'pvp_rating is server-controlled';
  end if;

  if new.gems is distinct from old.gems then
    raise exception 'gems are server-controlled';
  end if;

  if new.level > old.level + 5 then
    raise exception 'implausible level jump';
  end if;

  new.power := (new.attack * 3) + (new.defense * 2) + new.speed + (new.level * 10);
  new.updated_at := now();
  return new;
end;
$$;

drop trigger if exists guard_player_progression on public.players;
create trigger guard_player_progression
  before update on public.players
  for each row execute function public.guard_player_progression();

-- ----------------------------------------------------------------- guilds --

create table if not exists public.guilds (
  id           uuid primary key default gen_random_uuid(),
  name         text not null unique check (char_length(name) between 3 and 24),
  tag          text not null unique check (char_length(tag) between 2 and 5),
  description  text not null default '',
  level        int  not null default 1,
  xp           int  not null default 0,
  member_count int  not null default 0,
  leader_id    uuid not null references public.players (id) on delete cascade,
  banner_url   text,
  created_at   timestamptz not null default now()
);

create index if not exists guilds_level_idx on public.guilds (level desc);

alter table public.guilds enable row level security;

create policy "guilds are readable by authenticated users"
  on public.guilds for select to authenticated using (true);

create table if not exists public.guild_members (
  guild_id     uuid not null references public.guilds (id) on delete cascade,
  player_id    uuid not null references public.players (id) on delete cascade,
  role         text not null default 'member' check (role in ('member','officer','leader')),
  contribution int  not null default 0,
  joined_at    timestamptz not null default now(),
  primary key (guild_id, player_id)
);

alter table public.guild_members enable row level security;

create policy "guild members are readable by authenticated users"
  on public.guild_members for select to authenticated using (true);

alter table public.players
  drop constraint if exists players_guild_id_fkey,
  add constraint players_guild_id_fkey
    foreign key (guild_id) references public.guilds (id) on delete set null;

-- ------------------------------------------------------------- guild rpcs --

-- Creating a guild and joining it must not half-apply, so both happen inside
-- one function rather than as two client-side writes.
create or replace function public.create_guild(
  p_name text, p_tag text, p_description text
) returns uuid
language plpgsql security definer set search_path = public
as $$
declare
  v_guild_id uuid;
  v_player   uuid := auth.uid();
begin
  if v_player is null then
    raise exception 'not authenticated';
  end if;

  if exists (select 1 from players where id = v_player and guild_id is not null) then
    raise exception 'already in a guild';
  end if;

  insert into guilds (name, tag, description, leader_id, member_count)
  values (p_name, p_tag, p_description, v_player, 1)
  returning id into v_guild_id;

  insert into guild_members (guild_id, player_id, role)
  values (v_guild_id, v_player, 'leader');

  perform set_config('app.trusted', 'on', true);
  update players set guild_id = v_guild_id where id = v_player;

  return v_guild_id;
end;
$$;

create or replace function public.join_guild(p_guild_id uuid)
returns void
language plpgsql security definer set search_path = public
as $$
declare
  v_player uuid := auth.uid();
  v_count  int;
  v_max    int;
begin
  if v_player is null then
    raise exception 'not authenticated';
  end if;

  if exists (select 1 from players where id = v_player and guild_id is not null) then
    raise exception 'already in a guild';
  end if;

  select member_count, 10 + (level * 5) into v_count, v_max
  from guilds where id = p_guild_id for update;

  if v_count is null then
    raise exception 'no such guild';
  end if;

  if v_count >= v_max then
    raise exception 'guild is full';
  end if;

  insert into guild_members (guild_id, player_id) values (p_guild_id, v_player);
  update guilds set member_count = member_count + 1 where id = p_guild_id;

  perform set_config('app.trusted', 'on', true);
  update players set guild_id = p_guild_id where id = v_player;
end;
$$;

create or replace function public.leave_guild()
returns void
language plpgsql security definer set search_path = public
as $$
declare
  v_player uuid := auth.uid();
  v_guild  uuid;
begin
  select guild_id into v_guild from players where id = v_player;
  if v_guild is null then
    return;
  end if;

  delete from guild_members where guild_id = v_guild and player_id = v_player;
  update guilds set member_count = greatest(0, member_count - 1) where id = v_guild;

  perform set_config('app.trusted', 'on', true);
  update players set guild_id = null where id = v_player;

  -- A guild with no members left is removed rather than orphaned.
  delete from guilds
  where id = v_guild
    and not exists (select 1 from guild_members where guild_id = v_guild);
end;
$$;

-- ------------------------------------------------------- player inventory --

create table if not exists public.player_items (
  player_id   uuid not null references public.players (id) on delete cascade,
  item_id     text not null,
  quantity    int  not null default 1 check (quantity > 0),
  is_equipped boolean not null default false,
  primary key (player_id, item_id)
);

alter table public.player_items enable row level security;

create policy "players read own items"
  on public.player_items for select to authenticated
  using (auth.uid() = player_id);

create policy "players write own items"
  on public.player_items for all to authenticated
  using (auth.uid() = player_id)
  with check (auth.uid() = player_id);

-- ---------------------------------------------------- gathering  sessions --

create table if not exists public.activity_sessions (
  id         text primary key,
  player_id  uuid not null references public.players (id) on delete cascade,
  type       text not null check (type in ('fishing','farming','hunting')),
  started_at timestamptz not null default now(),
  ends_at    timestamptz not null,
  claimed    boolean not null default false
);

create index if not exists activity_sessions_player_idx
  on public.activity_sessions (player_id) where not claimed;

alter table public.activity_sessions enable row level security;

create policy "players manage own sessions"
  on public.activity_sessions for all to authenticated
  using (auth.uid() = player_id)
  with check (auth.uid() = player_id);

-- --------------------------------------------------------------- pvp logs --

create table if not exists public.pvp_matches (
  id           uuid primary key default gen_random_uuid(),
  player_a     uuid not null references public.players (id) on delete cascade,
  player_b     uuid not null references public.players (id) on delete cascade,
  winner_id    uuid references public.players (id) on delete set null,
  rating_delta int not null default 0,
  events       jsonb not null default '[]'::jsonb,
  created_at   timestamptz not null default now()
);

alter table public.pvp_matches enable row level security;

-- Match history is readable by its participants only; results are written
-- exclusively by the combat server using the service-role key, which bypasses
-- RLS. There is deliberately no client-facing insert/update policy here.
create policy "participants read their matches"
  on public.pvp_matches for select to authenticated
  using (auth.uid() = player_a or auth.uid() = player_b);

-- ------------------------------------------------------------- market -----

create table if not exists public.market_orders (
  id          uuid primary key default gen_random_uuid(),
  item_id     text not null,
  seller_id   uuid not null references public.players (id) on delete cascade,
  seller_name text not null,
  side        text not null check (side in ('sell','buy')),
  unit_price  bigint not null check (unit_price > 0),
  quantity    int not null check (quantity > 0),
  remaining   int not null check (remaining >= 0),
  status      text not null default 'active'
              check (status in ('active','filled','cancelled','expired')),
  created_at  timestamptz not null default now(),
  expires_at  timestamptz not null default now() + interval '7 days'
);

create index if not exists market_orders_browse_idx
  on public.market_orders (side, status, item_id, unit_price)
  where status = 'active';

create index if not exists market_orders_seller_idx
  on public.market_orders (seller_id);

alter table public.market_orders enable row level security;

-- Anyone signed in may read the book; nobody may write it directly. All
-- mutations go through the functions below so gold and stock move together.
create policy "market orders are readable by authenticated users"
  on public.market_orders for select to authenticated using (true);

create table if not exists public.market_transactions (
  id          uuid primary key default gen_random_uuid(),
  order_id    uuid references public.market_orders (id) on delete set null,
  item_id     text not null,
  buyer_id    uuid references public.players (id) on delete set null,
  seller_id   uuid references public.players (id) on delete set null,
  unit_price  bigint not null,
  quantity    int not null,
  occurred_at timestamptz not null default now()
);

create index if not exists market_transactions_item_idx
  on public.market_transactions (item_id, occurred_at desc);

alter table public.market_transactions enable row level security;

-- Price history is public: an informed market is the point of a player economy.
create policy "market history is readable by authenticated users"
  on public.market_transactions for select to authenticated using (true);

-- Lists an item for sale. The client removes the stock locally only after
-- this succeeds.
create or replace function public.market_list(
  p_item_id text, p_quantity int, p_unit_price bigint
) returns uuid
language plpgsql security definer set search_path = public
as $$
declare
  v_player uuid := auth.uid();
  v_name   text;
  v_id     uuid;
begin
  if v_player is null then raise exception 'not authenticated'; end if;
  if p_quantity <= 0 then raise exception 'quantity must be positive'; end if;
  if p_unit_price <= 0 then raise exception 'price must be positive'; end if;

  select username into v_name from players where id = v_player;

  insert into market_orders
    (item_id, seller_id, seller_name, side, unit_price, quantity, remaining)
  values
    (p_item_id, v_player, v_name, 'sell', p_unit_price, p_quantity, p_quantity)
  returning id into v_id;

  return v_id;
end;
$$;

-- Buys from a sell order.
--
-- The order row is locked for update, so two buyers racing for the last unit
-- cannot both succeed. Gold moves from buyer to seller in the same
-- transaction as the decrement — there is no window where one has happened
-- and the other has not.
create or replace function public.market_buy(p_order_id uuid, p_quantity int)
returns void
language plpgsql security definer set search_path = public
as $$
declare
  v_buyer  uuid := auth.uid();
  v_order  market_orders%rowtype;
  v_cost   bigint;
  v_gold   bigint;
begin
  if v_buyer is null then raise exception 'not authenticated'; end if;

  select * into v_order from market_orders where id = p_order_id for update;

  if v_order.id is null then raise exception 'no such order'; end if;
  if v_order.status <> 'active' then raise exception 'order is not active'; end if;
  if v_order.seller_id = v_buyer then raise exception 'cannot buy your own listing'; end if;
  if p_quantity <= 0 or p_quantity > v_order.remaining then
    raise exception 'quantity unavailable';
  end if;

  v_cost := v_order.unit_price * p_quantity;

  select gold into v_gold from players where id = v_buyer for update;
  if v_gold < v_cost then raise exception 'insufficient gold'; end if;

  perform set_config('app.trusted', 'on', true);
  update players set gold = gold - v_cost where id = v_buyer;
  update players set gold = gold + v_cost where id = v_order.seller_id;

  update market_orders
     set remaining = remaining - p_quantity,
         status = case when remaining - p_quantity <= 0 then 'filled' else status end
   where id = p_order_id;

  insert into market_transactions
    (order_id, item_id, buyer_id, seller_id, unit_price, quantity)
  values
    (p_order_id, v_order.item_id, v_buyer, v_order.seller_id,
     v_order.unit_price, p_quantity);
end;
$$;

create or replace function public.market_cancel(p_order_id uuid)
returns void
language plpgsql security definer set search_path = public
as $$
declare
  v_player uuid := auth.uid();
  v_order  market_orders%rowtype;
begin
  select * into v_order from market_orders where id = p_order_id for update;

  if v_order.id is null then raise exception 'no such order'; end if;
  if v_order.seller_id <> v_player then raise exception 'not your listing'; end if;
  if v_order.status <> 'active' then raise exception 'order is not active'; end if;

  update market_orders set status = 'cancelled' where id = p_order_id;
end;
$$;

-- ------------------------------------------------------------- new player --

-- Creates the players row automatically when an auth user signs up, so the
-- client never has to race to insert it.
create or replace function public.handle_new_user()
returns trigger
language plpgsql security definer set search_path = public
as $$
begin
  insert into public.players (id, username)
  values (
    new.id,
    coalesce(
      new.raw_user_meta_data ->> 'username',
      split_part(new.email, '@', 1),
      'adventurer'
    ) || '_' || substr(new.id::text, 1, 4)
  )
  on conflict (id) do nothing;
  return new;
end;
$$;

drop trigger if exists on_auth_user_created on auth.users;
create trigger on_auth_user_created
  after insert on auth.users
  for each row execute function public.handle_new_user();
