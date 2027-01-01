-- What the Fish: saved stats, the shared ocean and its leaderboard.
-- Run this in Supabase > SQL Editor, in the SAME project as Straight to the Pavilion.
-- It reuses that game's players table, so one username works in both games.
-- Running it never changes the cricket game's data, and it is safe to run again later.
--
-- Phones only report WHAT was caught. The points are worked out here, and catches
-- that come in faster than anyone could fish are held back.

do $$ begin
  if to_regclass('public.players') is null then
    raise exception 'The players table is missing. Open the Straight to the Pavilion project, or run its supabase-setup.sql first.';
  end if;
end $$;

create table if not exists public.wtf_species (
  name   text primary key,
  points int not null,
  pond   boolean not null,
  ocean  boolean not null
);
insert into public.wtf_species (name, points, pond, ocean) values
  ('Prawn', 1, true, true),
  ('Tilapia', 5, true, true),
  ('Tengra', 8, true, false),
  ('Rohu', 10, true, false),
  ('Pabda', 12, true, false),
  ('Singhi', 15, true, false),
  ('Mangur', 15, true, false),
  ('Catla', 20, true, false),
  ('Murrel', 30, true, false),
  ('Golden mahseer', 50, true, false),
  ('Bangda', 5, false, true),
  ('Bombil', 8, false, true),
  ('Pomfret', 20, false, true),
  ('Rawas', 25, false, true),
  ('Surmai', 30, false, true),
  ('Hilsa', 40, false, true),
  ('Mud crab', -15, true, true),
  ('Red crab', -25, true, true),
  ('Turtle', 0, true, true),
  ('Crocodile', 0, true, true),
  ('Octopus', 0, true, true),
  ('Shark', 0, true, true),
  ('Whale', 500, true, true),
  ('Blue whale', 1000, false, true),
  ('Seal', 100, false, true),
  ('Dolphin', 200, false, true),
  ('Chital', 25, true, false),
  ('Boal', 40, true, false),
  ('Tuna', 35, false, true),
  ('Sailfish', 60, false, true),
  ('Fiddler crab', -5, true, true),
  ('Blue crab', -30, true, true),
  ('Spider crab', -40, true, true),
  ('Pufferfish', 0, false, true),
  ('Sea cucumber', 0, false, true),
  ('Frog', 0, true, true),
  ('Snail', 0, true, false),
  ('Lobster', 45, false, true),
  ('Squid', 15, false, true),
  ('Eel', 20, true, true),
  ('Stingray', -20, false, true),
  ('Seahorse', 50, false, true),
  ('Piranha', 0, true, true),
  ('Goldfish', 5, true, true),
  ('Rainbow trout', 15, true, true),
  ('Betta', 20, true, true),
  ('Koi', 25, true, true),
  ('Discus', 30, true, true),
  ('Nile perch', 35, true, false),
  ('Axolotl', 45, true, true),
  ('Sturgeon', 50, true, true),
  ('Arapaima', 55, true, false),
  ('Sardine', 3, false, true),
  ('Clownfish', 10, false, true),
  ('Flying fish', 20, false, true),
  ('Parrotfish', 25, false, true),
  ('Salmon', 30, false, true),
  ('Mahi-mahi', 35, false, true),
  ('Ocean sunfish', 40, false, true),
  ('Nautilus', 40, false, true),
  ('Anglerfish', 55, false, true),
  ('Coelacanth', 60, false, true),
  ('Leech', -5, true, false),
  ('Crayfish', -10, true, false),
  ('Water bug', -15, true, false),
  ('Lamprey', -25, true, false),
  ('Snapping turtle', -35, true, false),
  ('Electric eel', -40, true, false),
  ('Jellyfish', -10, false, true),
  ('Sea urchin', -15, false, true),
  ('Mantis shrimp', -20, false, true),
  ('Crown-of-thorns', -20, false, true),
  ('Lionfish', -25, false, true),
  ('Moray eel', -30, false, true),
  ('Man-of-war', -30, false, true),
  ('Cone snail', -40, false, true),
  ('Sea snake', -45, false, true),
  ('Stonefish', -50, false, true),
  ('Mermaid', 0, true, true),
  ('Guppy', 3, true, false),
  ('Freshwater angelfish', 12, true, false),
  ('Oscar', 18, true, false),
  ('Pike', 30, true, false),
  ('Peacock bass', 35, true, false),
  ('Paddlefish', 45, true, false),
  ('Wels catfish', 50, true, false),
  ('Alligator gar', 55, true, false),
  ('Diving beetle', -5, true, false),
  ('Cane toad', -15, true, false),
  ('Water snake', -20, true, false),
  ('River stingray', -35, true, false),
  ('Goliath tigerfish', -45, true, false),
  ('Tadpole', 0, true, false),
  ('Starfish', 0, false, true),
  ('Blue tang', 10, false, true),
  ('Cod', 15, false, true),
  ('Red snapper', 20, false, true),
  ('Moorish idol', 22, false, true),
  ('Cuttlefish', 25, false, true),
  ('Mandarinfish', 30, false, true),
  ('Halibut', 35, false, true),
  ('Barracuda', 40, false, true),
  ('Swordfish', 55, false, true),
  ('Oarfish', 60, false, true),
  ('Hermit crab', -5, false, true),
  ('Fireworm', -10, false, true),
  ('Triggerfish', -20, false, true),
  ('Scorpionfish', -35, false, true),
  ('Box jellyfish', -45, false, true),
  ('Blue-ringed octopus', -50, false, true),
  ('Hammerhead shark', 0, false, true),
  ('Great white shark', -100, false, true),
  ('Tiger shark', 0, false, true),
  ('Bull shark', 0, true, true),
  ('Gharial', 0, true, true),
  ('Friendly mermaid', 0, true, true)
on conflict (name) do update set points = excluded.points, pond = excluded.pond, ocean = excluded.ocean;

create table if not exists public.wtf_stats (
  username     text primary key references public.players (username) on update cascade on delete cascade,
  ocean        bigint not null default 0,              -- ocean tally
  pond         bigint not null default 0,              -- all points ever caught in ponds
  best         int,                                    -- best single pond game
  games        int not null default 0,                 -- pond games finished
  parties      int not null default 0,                 -- of those, games with friends
  wins         int not null default 0,                 -- parties won
  catches      jsonb not null default '{}'::jsonb,     -- how many of each creature
  tokens       numeric not null default 60,            -- catches allowed right now
  whale_tokens numeric not null default 3,
  seen         timestamptz not null default now(),
  last_game    timestamptz,
  last_batch   text,                                   -- so a retry is never counted twice
  created_at   timestamptz not null default now()
);

create table if not exists public.wtf_weeks (           -- ocean points per week (Monday, UTC)
  week     date not null,
  username text not null references public.players (username) on update cascade on delete cascade,
  points   bigint not null default 0,
  primary key (week, username)
);
create index if not exists wtf_weeks_top on public.wtf_weeks (week, points desc);
create index if not exists wtf_stats_top on public.wtf_stats (ocean desc);

-- Locked: no policies means nobody can read or write these tables directly.
alter table public.wtf_species enable row level security;
alter table public.wtf_stats   enable row level security;
alter table public.wtf_weeks   enable row level security;
revoke all on public.wtf_species, public.wtf_stats, public.wtf_weeks from public, anon, authenticated;

-- The character: m or f, six choices, five colours, as one short text. Empty means the default look.
alter table public.wtf_stats add column if not exists look text;

-- Gharials the player has saved up. Each one stops one crocodile.
alter table public.wtf_stats add column if not exists gharials int not null default 0;

-- Progress in today's order: {day, n, set, at}. Kept here so it follows the player to any phone.
alter table public.wtf_stats add column if not exists order_prog jsonb;

-- Sea time: seconds really spent fishing in the ocean, when the last piece arrived, and the last anniversary celebrated (in months).
alter table public.wtf_stats add column if not exists sea_s bigint not null default 0;
alter table public.wtf_stats add column if not exists sea_at timestamptz;
alter table public.wtf_stats add column if not exists fete int not null default 0;
create table if not exists public.wtf_marks (name text primary key, day date not null);   -- the day a count began; written once
insert into public.wtf_marks values ('sea', (now() at time zone 'Asia/Kolkata')::date) on conflict (name) do nothing;
alter table public.wtf_marks enable row level security;
revoke all on public.wtf_marks from public, anon, authenticated;

-- The shop. All time ocean points are the money; This week is never touched by spending.
-- To change a price, edit it here and run the file again. uses: sharks, crabs or catches one purchase is good for.
create table if not exists public.wtf_goods (
  item  text primary key,
  price int not null check (price > 0),
  uses  int not null check (uses > 0)
);
insert into public.wtf_goods (item, price, uses) values
  ('syrup', 300, 1),                                   -- Shark antidote
  ('mitt',  600, 5),                                   -- Crab mitts
  ('crow', 3000, 50),                                  -- Scarecrow
  ('food',  150, 3),                                   -- Cat food: 3 meals, one a day
  ('cat_masala', 25000, 1), ('cat_malai', 25000, 1), ('cat_koyla', 25000, 1), ('cat_tux', 25000, 1), ('cat_chutney', 25000, 1),
  ('bell_gold', 200, 1), ('bell_silver', 200, 1), ('bell_blue', 200, 1),
  ('wear_bow', 400, 1), ('wear_scarf', 400, 1), ('wear_sailor', 600, 1), ('wear_rain', 800, 1),
  ('rodm', 1500, 100), ('rodw', 6000, 100),            -- Monsoon rod, Whale rod
  ('bmud',  400,  25), ('bshr', 900, 40), ('broy', 1800, 50),   -- Mud worms, Shrimp masala, Royal masala
  ('fit_rain', 3000, 1), ('fit_jumper', 3000, 1), ('fit_flower', 2500, 1), ('fit_captain', 5000, 1), ('fit_festive', 4000, 1),
  ('hat_rain', 1500, 1), ('hat_bobble', 1500, 1), ('hat_flower', 1500, 1), ('hat_captain', 2500, 1)
on conflict (item) do update set price = excluded.price, uses = excluded.uses;
-- Clothes that are only sold in their own season: 0 spring, 1 summer, 2 monsoon, 3 winter. Empty means always.
alter table public.wtf_goods add column if not exists season int;
update public.wtf_goods set season = case item when 'hat_flower' then 0 when 'fit_flower' then 1 when 'fit_rain' then 2 when 'hat_rain' then 2
  when 'fit_jumper' then 3 when 'hat_bobble' then 3 end;
create or replace function public.wtf_season(p_now timestamptz default now())      -- the same sum as in the game: a new one every Monday, India time
returns int language sql immutable set search_path = public as $$
  select ((floor((floor((extract(epoch from p_now) + 19800) / 86400) + 3) / 7))::int + 1) % 4
$$;
revoke all on function public.wtf_season(timestamptz) from public, anon, authenticated;
alter table public.wtf_goods enable row level security;
revoke all on public.wtf_goods from public, anon, authenticated;
alter table public.wtf_stats add column if not exists bag jsonb not null default '{}'::jsonb;   -- what is left of each item
alter table public.wtf_stats add column if not exists spent bigint not null default 0;          -- points ever spent
alter table public.wtf_stats add column if not exists order_day date;                           -- the last daily order collected
alter table public.wtf_stats add column if not exists last_buy text;                            -- so a retry never pays twice

-- Clothes a player has bought or won, for good.
alter table public.wtf_stats add column if not exists wardrobe jsonb not null default '[]'::jsonb;

-- Cats. have: the ones he owns, "on": the one that comes along, names, things: bells and clothes, wear: what is on, fed: when it last ate.
alter table public.wtf_stats add column if not exists cat jsonb not null default '{}'::jsonb;
-- The people who tested the game choose a cat for free, once. To give one to somebody else:
--     insert into wtf_gifts (username) values ('their_username');
create table if not exists public.wtf_gifts (
  username text primary key,
  claimed  timestamptz
);
insert into public.wtf_gifts (username) values ('abhinav'), ('uday1'), ('bond'), ('don69'), ('marcos'), ('rahul'), ('sadhna')
on conflict do nothing;
alter table public.wtf_gifts enable row level security;
revoke all on public.wtf_gifts from public, anon, authenticated;

create or replace function public.wtf_cat_add(c jsonb, p_kind text)
returns jsonb language sql stable set search_path = public as $$
  select jsonb_build_object('have', coalesce(c -> 'have', '[]'::jsonb) || to_jsonb(p_kind), 'on', p_kind, 'names', coalesce(c -> 'names', '{}'::jsonb),
    'things', coalesce(c -> 'things', '[]'::jsonb), 'wear', coalesce(c -> 'wear', '{}'::jsonb), 'fed', floor(extract(epoch from now())))
$$;
revoke all on function public.wtf_cat_add(jsonb,text) from public, anon, authenticated;

-- ------------------------------------------------------------------ sizes
-- Every catch has a size, in cm. big is the longest anyone can land; anything longer is ignored.
alter table public.wtf_species add column if not exists big numeric;
update public.wtf_species q set big = v.big from (values
  ('Prawn', 22),
  ('Tilapia', 50),
  ('Tengra', 30),
  ('Rohu', 130),
  ('Pabda', 32),
  ('Singhi', 32),
  ('Mangur', 48),
  ('Catla', 150),
  ('Murrel', 95),
  ('Golden mahseer', 210),
  ('Bangda', 38),
  ('Bombil', 40),
  ('Pomfret', 48),
  ('Rawas', 160),
  ('Surmai', 200),
  ('Hilsa', 62),
  ('Mud crab', 26),
  ('Red crab', 16),
  ('Turtle', 120),
  ('Crocodile', 620),
  ('Octopus', 130),
  ('Shark', 380),
  ('Whale', 1800),
  ('Chital', 122),
  ('Boal', 200),
  ('Tuna', 280),
  ('Sailfish', 340),
  ('Fiddler crab', 5.5),
  ('Blue crab', 24),
  ('Spider crab', 380),
  ('Pufferfish', 60),
  ('Sea cucumber', 45),
  ('Frog', 16),
  ('Snail', 12),
  ('Lobster', 64),
  ('Squid', 70),
  ('Eel', 130),
  ('Stingray', 200),
  ('Seahorse', 30),
  ('Piranha', 48),
  ('Goldfish', 42),
  ('Rainbow trout', 112),
  ('Betta', 8.5),
  ('Koi', 95),
  ('Discus', 24),
  ('Nile perch', 195),
  ('Axolotl', 42),
  ('Sturgeon', 480),
  ('Arapaima', 310),
  ('Sardine', 28),
  ('Clownfish', 16),
  ('Flying fish', 48),
  ('Parrotfish', 125),
  ('Salmon', 148),
  ('Mahi-mahi', 205),
  ('Ocean sunfish', 330),
  ('Nautilus', 27),
  ('Anglerfish', 105),
  ('Coelacanth', 200),
  ('Leech', 26),
  ('Crayfish', 40),
  ('Water bug', 12),
  ('Lamprey', 110),
  ('Snapping turtle', 78),
  ('Electric eel', 245),
  ('Jellyfish', 95),
  ('Sea urchin', 18),
  ('Mantis shrimp', 40),
  ('Crown-of-thorns', 75),
  ('Lionfish', 46),
  ('Moray eel', 300),
  ('Man-of-war', 32),
  ('Cone snail', 23),
  ('Sea snake', 275),
  ('Stonefish', 50),
  ('Guppy', 6.5),
  ('Freshwater angelfish', 18),
  ('Oscar', 45),
  ('Pike', 148),
  ('Peacock bass', 98),
  ('Paddlefish', 215),
  ('Wels catfish', 300),
  ('Alligator gar', 300),
  ('Diving beetle', 4.8),
  ('Cane toad', 26),
  ('Water snake', 145),
  ('River stingray', 240),
  ('Goliath tigerfish', 178),
  ('Tadpole', 16),
  ('Starfish', 64),
  ('Blue tang', 32),
  ('Cod', 200),
  ('Red snapper', 100),
  ('Moorish idol', 24),
  ('Cuttlefish', 58),
  ('Mandarinfish', 8.5),
  ('Halibut', 280),
  ('Barracuda', 205),
  ('Swordfish', 455),
  ('Oarfish', 1100),
  ('Hermit crab', 40),
  ('Fireworm', 36),
  ('Triggerfish', 78),
  ('Scorpionfish', 52),
  ('Box jellyfish', 34),
  ('Blue-ringed octopus', 20),
  ('Hammerhead shark', 610),
  ('Great white shark', 640),
  ('Tiger shark', 560),
  ('Bull shark', 400),
  ('Gharial', 620),
  ('Blue whale', 3300),
  ('Seal', 250),
  ('Dolphin', 390)) as v(name, big) where q.name = v.name;
alter table public.wtf_stats add column if not exists sizes jsonb not null default '{}'::jsonb;

-- What the game shows a player about themselves (internal helper).
create or replace function public.wtf_view(p_username text)
returns jsonb language sql stable security definer set search_path = public as $$
  select jsonb_build_object('ok', true, 'name', p.display_name, 'ocean', s.ocean, 'pond', s.pond, 'best', s.best,
           'games', s.games, 'parties', s.parties, 'wins', s.wins, 'catches', s.catches, 'batch', s.last_batch, 'look', s.look, 'gharials', s.gharials, 'bag', s.bag, 'spent', s.spent, 'order_day', s.order_day, 'prog', s.order_prog,
           'sea', s.sea_s, 'since', (s.created_at at time zone 'Asia/Kolkata')::date, 'fete', s.fete, 'sea_from', (select day from public.wtf_marks where name = 'sea'),
           'cat', s.cat, 'wardrobe', s.wardrobe, 'sizes', s.sizes, 'now', floor(extract(epoch from now())), 'gift', exists (select 1 from public.wtf_gifts g where g.username = s.username and g.claimed is null))
  from public.wtf_stats s join public.players p using (username) where s.username = p_username
$$;

-- Open my stats. The first time, points already caught as a guest come along (up to 1000).
create or replace function public.wtf_me(p_username text, p_hash text, p_carry int default 0)
returns jsonb language plpgsql security definer set search_path = public as $$
declare u text := lower(p_username); v_new int;
begin
  if not exists (select 1 from public.players where username = u and hash = p_hash) then
    return jsonb_build_object('ok', false, 'why', 'login');
  end if;
  insert into public.wtf_stats (username, ocean) values (u, greatest(0, least(1000, coalesce(p_carry, 0))))
  on conflict (username) do nothing;
  get diagnostics v_new = row_count;
  return public.wtf_view(u) || jsonb_build_object('fresh', v_new = 1);
end $$;

-- Save the character chosen in My profile.
create or replace function public.wtf_look(p_username text, p_hash text, p_look text)
returns jsonb language plpgsql security definer set search_path = public as $$
declare u text := lower(p_username); k text := nullif(p_look, '');
begin
  if not exists (select 1 from public.players where username = u and hash = p_hash) then
    return jsonb_build_object('ok', false, 'why', 'login');
  end if;
  if k is not null and k !~ '^[mf][0-9]{6}[0-9a-f]{30}([0a-e][0a-f])?$' then
    return jsonb_build_object('ok', false, 'why', 'bad');
  end if;
  if length(k) = 39 and exists (select 1 from (values
       ((array['fit_rain', 'fit_jumper', 'fit_flower', 'fit_captain', 'fit_festive'])[nullif(strpos('abcde', substr(k, 38, 1)), 0)]),
       ((array['hat_rain', 'hat_bobble', 'hat_flower', 'hat_captain', 'hat_explorer', 'hat_crown'])[nullif(strpos('abcdef', substr(k, 39, 1)), 0)])) w (item)
     where w.item is not null and not coalesce((select wardrobe from public.wtf_stats where username = u), '[]'::jsonb) ? w.item) then
    return jsonb_build_object('ok', false, 'why', 'bad');
  end if;
  insert into public.wtf_stats (username, look) values (u, k)
  on conflict (username) do update set look = excluded.look;
  return jsonb_build_object('ok', true);
end $$;
revoke all on function public.wtf_look(text,text,text) from public, anon, authenticated;
grant execute on function public.wtf_look(text,text,text) to anon;

-- Change the name other players see. Only the name: the Straight to the Pavilion stats on the same account are left alone.
create or replace function public.wtf_name(p_username text, p_hash text, p_name text)
returns jsonb language plpgsql security definer set search_path = public as $$
declare n text := left(btrim(regexp_replace(coalesce(p_name, ''), '[[:space:][:cntrl:]]+', ' ', 'g')), 14);
begin
  if n = '' then
    return jsonb_build_object('ok', false, 'why', 'bad');
  end if;
  update public.players set display_name = n where username = lower(p_username) and hash = p_hash;
  if not found then
    return jsonb_build_object('ok', false, 'why', 'login');
  end if;
  return jsonb_build_object('ok', true, 'name', n);
end $$;
revoke all on function public.wtf_name(text,text,text) from public, anon, authenticated;
grant execute on function public.wtf_name(text,text,text) to anon;

-- What logged-in players really did, for the line in the menu: whales, rare catches and round numbers of points.
create table if not exists public.wtf_feed (
  id       bigserial primary key,
  username text not null references public.players (username) on update cascade on delete cascade,
  kind     text not null,                               -- whale, catch or mark
  what     text not null default '',
  num      int not null default 1,
  at       timestamptz not null default now()
);
create unique index if not exists wtf_feed_marks on public.wtf_feed (username, num) where kind = 'mark';
create index if not exists wtf_feed_at on public.wtf_feed (at desc);
alter table public.wtf_feed enable row level security;
revoke all on public.wtf_feed from public, anon, authenticated;

create or replace function public.wtf_news()
returns jsonb language sql stable security definer set search_path = public as $$
  select jsonb_build_object('ok', true,
    'day', (select count(*) from public.wtf_stats where seen > now() - interval '24 hours' and catches <> '{}'::jsonb and username <> 'abhinav1'),
    'items', coalesce((select jsonb_agg(jsonb_build_object('name', x.name, 'kind', x.kind, 'what', x.what, 'n', x.num, 'ago', floor(extract(epoch from now() - x.at))) order by x.at desc)
      from (select p.display_name as name, f.kind, f.what, f.num, f.at from public.wtf_feed f join public.players p using (username)
            where f.at > now() - interval '4 days' and f.username <> 'abhinav1' order by f.at desc limit 6) x), '[]'::jsonb))
$$;
revoke all on function public.wtf_news() from public, anon, authenticated;
grant execute on function public.wtf_news() to anon;

-- Record a batch of catches, for example {"Hilsa": 1, "Red crab": 2}, and maybe a finished pond game.
-- p_used says which shop items helped, for example {"mitt": {"Red crab": 1}, "syrup": 1, "crow": 3}. Nothing counts
-- unless the player owns it and the batch really holds such a catch.
drop function if exists public.wtf_log(text,text,text,text,jsonb,jsonb);
drop function if exists public.wtf_log(text,text,text,text,jsonb,jsonb,jsonb);
create or replace function public.wtf_log(p_username text, p_hash text, p_batch text, p_world text,
  p_catches jsonb, p_game jsonb default null, p_used jsonb default null, p_sizes jsonb default null)
returns jsonb language plpgsql security definer set search_path = public as $$
declare
  u text := lower(p_username); s public.wtf_stats; k text; v jsonb; n int; pts int;
  total int := 0; whales int := 0; gained bigint := 0; c jsonb; secs numeric; t numeric; w numeric; sc int;
  b jsonb; left_n int; sharks int := 0;
begin
  if not exists (select 1 from public.players where username = u and hash = p_hash) then
    return jsonb_build_object('ok', false, 'why', 'login');
  end if;
  if p_world is null or p_world not in ('pond', 'ocean') or p_batch is null or length(p_batch) > 40
     or jsonb_typeof(coalesce(p_catches, '{}'::jsonb)) <> 'object' then
    return jsonb_build_object('ok', false, 'why', 'bad');
  end if;
  insert into public.wtf_stats (username) values (u) on conflict (username) do nothing;
  select * into s from public.wtf_stats where username = u for update;
  if s.last_batch = p_batch then return public.wtf_view(u); end if;

  c := s.catches;
  for k, v in select * from jsonb_each(coalesce(p_catches, '{}'::jsonb)) loop
    select points into pts from public.wtf_species
     where name = k and case when p_world = 'pond' then pond else ocean end;
    if not found or v::text !~ '^[0-9]{1,2}$' then return jsonb_build_object('ok', false, 'why', 'bad'); end if;
    n := (v::text)::int;
    total := total + n; gained := gained + n::bigint * pts;
    if k in ('Whale', 'Blue whale') then whales := whales + n; end if;
    if k like '%hark' then sharks := sharks + n; end if;
    c := jsonb_set(c, array[k], to_jsonb(coalesce((c ->> k)::int, 0) + n));
  end loop;
  if total > 40 or whales > 2 then return jsonb_build_object('ok', false, 'why', 'bad'); end if;

  -- one catch takes at least 3 seconds; whales are far rarer
  secs := greatest(0, extract(epoch from now() - s.seen));
  t := least(200, s.tokens + secs / 3); w := least(3, s.whale_tokens + secs / 240);
  if total > t or whales > w then return jsonb_build_object('ok', false, 'why', 'wait'); end if;

  if p_game is not null and jsonb_typeof(p_game) = 'object' and coalesce(p_game ->> 'score', '') ~ '^-?[0-9]{1,5}$'
     and (s.last_game is null or s.last_game < now() - interval '10 seconds') then
    sc := greatest(-3000, least(3000, (p_game ->> 'score')::int));
    s.games := s.games + 1; s.last_game := now(); s.best := greatest(coalesce(s.best, sc), sc);
    if p_game -> 'party' = 'true'::jsonb then
      s.parties := s.parties + 1;
      if p_game -> 'won' = 'true'::jsonb then s.wins := s.wins + 1; end if;
    end if;
  end if;

  -- the biggest of each kind, only for kinds that are in this batch
  if jsonb_typeof(p_sizes) = 'object' then
    for k, v in select * from jsonb_each(p_sizes) loop
      if p_catches ? k and jsonb_typeof(v) = 'number' and exists (select 1 from public.wtf_species where name = k and big is not null and (v::text)::numeric between 0.1 and big)
         and (v::text)::numeric > coalesce((s.sizes ->> k)::numeric, 0) then
        s.sizes := jsonb_set(s.sizes, array[k], to_jsonb(round((v::text)::numeric, 1)));
      end if;
    end loop;
  end if;

  b := s.bag;
  if jsonb_typeof(p_used) = 'object' then
    -- the friendly mermaid sends the player home with one small gift each time she is caught
    left_n := least(2, coalesce((p_catches ->> 'Friendly mermaid')::int, 0));
    if left_n > 0 and jsonb_typeof(p_used -> 'gift') = 'object' then
      foreach k in array array['syrup', 'mitt', 'gcrow'] loop
        if coalesce(p_used -> 'gift' ->> k, '') ~ '^[0-9]{1,2}$' then
          n := least(left_n, (p_used -> 'gift' ->> k)::int); left_n := left_n - n;
          b := jsonb_set(b, array[k], to_jsonb(least(999, coalesce((b ->> k)::int, 0) + n)));
        end if;
      end loop;
    end if;
    left_n := coalesce((b ->> 'gcrow')::int, 0);        -- her scarecrow waits until it has really saved a fish
    if left_n > 0 and coalesce(p_used ->> 'gcrow', '') ~ '^[0-9]{1,2}$' then
      b := jsonb_set(b, '{gcrow}', to_jsonb(left_n - least(left_n, (p_used ->> 'gcrow')::int)));
    end if;
    left_n := coalesce((b ->> 'mitt')::int, 0);         -- a crab costs nothing while the mitts last
    if left_n > 0 and jsonb_typeof(p_used -> 'mitt') = 'object' then
      for k, v in select * from jsonb_each(p_used -> 'mitt') loop
        select points into pts from public.wtf_species where name = k and name like '% crab' and points < 0;
        if found and v::text ~ '^[0-9]{1,2}$' then
          n := least(left_n, (v::text)::int, coalesce((p_catches ->> k)::int, 0));
          left_n := left_n - n; gained := gained - n::bigint * pts;
        end if;
      end loop;
      b := jsonb_set(b, '{mitt}', to_jsonb(left_n));
    end if;
    left_n := coalesce((b ->> 'syrup')::int, 0);        -- a shark spits the player out, with 40 points
    if left_n > 0 and coalesce(p_used ->> 'syrup', '') ~ '^[0-9]{1,2}$' then
      n := least(left_n, (p_used ->> 'syrup')::int, sharks);
      b := jsonb_set(b, '{syrup}', to_jsonb(left_n - n)); gained := gained + n * 40;
      if coalesce(p_used ->> 'gw', '') ~ '^[0-9]{1,2}$' then   -- and a great white takes nothing either
        gained := gained + 100 * least(n, (p_used ->> 'gw')::int, coalesce((p_catches ->> 'Great white shark')::int, 0));
      end if;
    end if;
    left_n := coalesce((b ->> 'crow')::int, 0);         -- the scarecrow lasts a number of catches
    if left_n > 0 and coalesce(p_used ->> 'crow', '') ~ '^[0-9]{1,2}$' then
      b := jsonb_set(b, '{crow}', to_jsonb(left_n - least(left_n, (p_used ->> 'crow')::int, total)));
    end if;
    foreach k in array array['rodm', 'rodw', 'bmud', 'bshr', 'broy'] loop   -- so do rods and bait
      left_n := coalesce((b ->> k)::int, 0);
      if left_n > 0 and coalesce(p_used ->> k, '') ~ '^[0-9]{1,2}$' then
        b := jsonb_set(b, array[k], to_jsonb(left_n - least(left_n, (p_used ->> k)::int, total)));
      end if;
    end loop;
  end if;

  update public.wtf_stats set
    bag = b, sizes = s.sizes,
    -- the game starts a new batch at every gharial, so within one batch gharials always come before crocodiles
    gharials = greatest(0, least(99, gharials + coalesce((p_catches ->> 'Gharial')::int, 0)) - coalesce((p_catches ->> 'Crocodile')::int, 0)),
    ocean = ocean + case when p_world = 'ocean' then gained else 0 end,
    pond  = pond  + case when p_world = 'pond'  then gained else 0 end,
    catches = c, tokens = t - total, whale_tokens = w - whales, seen = now(),
    games = s.games, parties = s.parties, wins = s.wins, best = s.best, last_game = s.last_game, last_batch = p_batch
   where username = u;
  if p_world = 'ocean' and total > 0 then
    insert into public.wtf_weeks (week, username, points) values (date_trunc('week', now() at time zone 'utc')::date, u, gained)
    on conflict (week, username) do update set points = public.wtf_weeks.points + excluded.points;
  end if;
  if p_world = 'ocean' and total > 0 then
    insert into public.wtf_hour_log (a, username, n, pts) select h.a, u, total, gained from public.wtf_hour_at(now() - interval '1 minute') h where h.a <= now()
    on conflict (a, username) do update set n = public.wtf_hour_log.n + excluded.n, pts = public.wtf_hour_log.pts + excluded.pts;
  end if;
  insert into public.wtf_feed (username, kind, what) select u, 'whale', w1 from unnest(array['Whale', 'Blue whale']) w1 where p_catches ? w1;
  insert into public.wtf_feed (username, kind, what)
    select u, 'catch', q.name from public.wtf_species q where q.points between 55 and 400 and p_catches ? q.name limit 1;
  if p_world = 'ocean' then
    insert into public.wtf_feed (username, kind, num)
      select u, 'mark', m from unnest(array[1000, 2500, 5000, 10000, 25000, 50000, 100000]) m where s.ocean < m and s.ocean + gained >= m
      on conflict do nothing;
  end if;
  delete from public.wtf_feed where kind <> 'mark' and at < now() - interval '14 days';
  return public.wtf_view(u);
end $$;

-- Everything else about a cat: claim the testers' gift, name it, choose which one comes along, dress it, feed it.
create or replace function public.wtf_cat(p_username text, p_hash text, p_do text, p_arg text default '')
returns jsonb language plpgsql security definer set search_path = public as $$
declare u text := lower(p_username); s public.wtf_stats; v text := btrim(regexp_replace(coalesce(p_arg, ''), '\s+', ' ', 'g')); slot text; n int;
begin
  if not exists (select 1 from public.players where username = u and hash = p_hash) then
    return jsonb_build_object('ok', false, 'why', 'login');
  end if;
  insert into public.wtf_stats (username) values (u) on conflict (username) do nothing;
  select * into s from public.wtf_stats where username = u for update;
  if p_do = 'claim' then
    if v not in ('masala', 'malai', 'koyla', 'tux', 'chutney') then return jsonb_build_object('ok', false, 'why', 'bad'); end if;
    update public.wtf_gifts set claimed = now() where username = u and claimed is null;
    get diagnostics n = row_count;
    if n = 0 then return jsonb_build_object('ok', false, 'why', 'gone'); end if;
    update public.wtf_stats set cat = public.wtf_cat_add(s.cat, v), bag = jsonb_set(bag, '{food}', to_jsonb(coalesce((s.bag ->> 'food')::int, 0) + 2)) where username = u;
    insert into public.wtf_feed (username, kind, what) values (u, 'cat', v);
    return public.wtf_view(u);
  end if;
  if s.cat -> 'on' is null then return jsonb_build_object('ok', false, 'why', 'nocat'); end if;
  if p_do = 'name' then
    if length(v) not between 1 and 12 or v !~ '^[[:alnum:]][[:alnum:] .''_-]*$' or public.wtf_is_rude(v) then return jsonb_build_object('ok', false, 'why', 'name'); end if;
    update public.wtf_stats set cat = jsonb_set(s.cat, '{names}', coalesce(s.cat -> 'names', '{}'::jsonb) || jsonb_build_object(s.cat ->> 'on', v)) where username = u;
  elsif p_do = 'on' then
    if not (s.cat -> 'have' ? v) then return jsonb_build_object('ok', false, 'why', 'bad'); end if;
    update public.wtf_stats set cat = jsonb_set(s.cat, '{on}', to_jsonb(v)) where username = u;
  elsif p_do = 'wear' then                              -- tapping what is on takes it off
    if not (coalesce(s.cat -> 'things', '[]'::jsonb) ? v) then return jsonb_build_object('ok', false, 'why', 'bad'); end if;
    slot := split_part(v, '_', 1);
    update public.wtf_stats set cat = jsonb_set(s.cat, '{wear}', case when s.cat -> 'wear' ->> slot = v then (s.cat -> 'wear') - slot
      else coalesce(s.cat -> 'wear', '{}'::jsonb) || jsonb_build_object(slot, v) end) where username = u;
  elsif p_do = 'feed' then                              -- one meal lasts a day, and the first 12 hours are the busy ones
    n := coalesce((s.bag ->> 'food')::int, 0);
    if n < 1 then return public.wtf_view(u) || jsonb_build_object('ok', false, 'why', 'nofood'); end if;
    if (s.cat ->> 'fed')::numeric > extract(epoch from now()) - 36000 then return public.wtf_view(u); end if;  -- not again within 10 hours
    update public.wtf_stats set bag = jsonb_set(bag, '{food}', to_jsonb(n - 1)), cat = jsonb_set(s.cat, '{fed}', to_jsonb(floor(extract(epoch from now())))) where username = u;
  else return jsonb_build_object('ok', false, 'why', 'bad'); end if;
  return public.wtf_view(u);
end $$;
revoke all on function public.wtf_cat(text,text,text,text) from public, anon, authenticated;
grant execute on function public.wtf_cat(text,text,text,text) to anon;

-- Buy one item. The points leave the All time tally and the item goes into the player's bag, together or not at all.
create or replace function public.wtf_buy(p_username text, p_hash text, p_id text, p_item text)
returns jsonb language plpgsql security definer set search_path = public as $$
declare u text := lower(p_username); s public.wtf_stats; o public.wtf_goods; have int; kind text;
begin
  if not exists (select 1 from public.players where username = u and hash = p_hash) then
    return jsonb_build_object('ok', false, 'why', 'login');
  end if;
  select * into o from public.wtf_goods where item = p_item;
  if not found or p_id is null or length(p_id) not between 8 and 40 then return jsonb_build_object('ok', false, 'why', 'bad'); end if;
  insert into public.wtf_stats (username) values (u) on conflict (username) do nothing;
  select * into s from public.wtf_stats where username = u for update;
  if s.last_buy = p_id then return public.wtf_view(u); end if;
  if s.ocean < o.price then return public.wtf_view(u) || jsonb_build_object('ok', false, 'why', 'poor', 'price', o.price); end if;
  if p_item like 'cat\_%' then                          -- a cat stays for good
    kind := substr(p_item, 5);
    if coalesce(s.cat -> 'have', '[]'::jsonb) ? kind then return jsonb_build_object('ok', false, 'why', 'have'); end if;
    update public.wtf_stats set ocean = ocean - o.price, spent = spent + o.price, last_buy = p_id, cat = public.wtf_cat_add(s.cat, kind),
      bag = jsonb_set(bag, '{food}', to_jsonb(coalesce((s.bag ->> 'food')::int, 0) + 2)) where username = u;
    insert into public.wtf_feed (username, kind, what) values (u, 'cat', kind);
    return public.wtf_view(u);
  end if;
  if p_item ~ '^(bell|wear)_' then                      -- things for the cat to wear, and it puts them on at once
    if s.cat -> 'on' is null then return jsonb_build_object('ok', false, 'why', 'nocat'); end if;
    if coalesce(s.cat -> 'things', '[]'::jsonb) ? p_item then return jsonb_build_object('ok', false, 'why', 'have'); end if;
    update public.wtf_stats set ocean = ocean - o.price, spent = spent + o.price, last_buy = p_id,
      cat = s.cat || jsonb_build_object('things', coalesce(s.cat -> 'things', '[]'::jsonb) || to_jsonb(p_item),
                                        'wear', coalesce(s.cat -> 'wear', '{}'::jsonb) || jsonb_build_object(split_part(p_item, '_', 1), p_item)) where username = u;
    return public.wtf_view(u);
  end if;
  if p_item ~ '^(fit|hat)_' then                        -- clothes for the player
    if s.wardrobe ? p_item then return jsonb_build_object('ok', false, 'why', 'have'); end if;
    if o.season is not null and o.season <> public.wtf_season() and o.season <> public.wtf_season(now() - interval '10 minutes') then
      return jsonb_build_object('ok', false, 'why', 'season');
    end if;
    update public.wtf_stats set ocean = ocean - o.price, spent = spent + o.price, last_buy = p_id, wardrobe = s.wardrobe || to_jsonb(p_item) where username = u;
    return public.wtf_view(u);
  end if;
  have := coalesce((s.bag ->> p_item)::int, 0);
  if have + o.uses > 999 then return jsonb_build_object('ok', false, 'why', 'full'); end if;
  update public.wtf_stats set ocean = ocean - o.price, spent = spent + o.price, last_buy = p_id,
    bag = jsonb_set(bag, array[p_item], to_jsonb(have + o.uses)) where username = u;
  return public.wtf_view(u);
end $$;
revoke all on function public.wtf_buy(text,text,text,text) from public, anon, authenticated;
grant execute on function public.wtf_buy(text,text,text,text) to anon;

-- What is on sale, so the game always shows the prices above.
create or replace function public.wtf_shop()
returns jsonb language sql stable security definer set search_path = public as $$
  select coalesce(jsonb_object_agg(item, jsonb_build_object('price', price, 'uses', uses, 'season', season)), '{}'::jsonb) from public.wtf_goods
$$;
revoke all on function public.wtf_shop() from public, anon, authenticated;
grant execute on function public.wtf_shop() to anon;

-- The shopkeeper's order of the day, the same for everyone, changing at midnight in India. The phone counts the progress and saves it here;
-- k says which order it is (the game has the words), and the gift takes turns.
create or replace function public.wtf_order_of(p_day date)
returns jsonb language sql immutable set search_path = public as $$
  select jsonb_build_object('day', p_day, 'k', (n * 3) % 8,
    'gift', (array['syrup', 'mitt', 'crow'])[n % 3 + 1], 'uses', (array[1, 2, 10])[n % 3 + 1]) from (select p_day - date '2026-01-01' as n) x
$$;
create or replace function public.wtf_order()
returns jsonb language sql stable security definer set search_path = public as $$
  select public.wtf_order_of((now() at time zone 'Asia/Kolkata')::date)
$$;

-- Collect the gift, once per order. Yesterday's can still be collected, so finishing just before midnight is safe.
create or replace function public.wtf_gift(p_username text, p_hash text, p_day text)
returns jsonb language plpgsql security definer set search_path = public as $$
declare u text := lower(p_username); s public.wtf_stats; o jsonb; d date; today date := (now() at time zone 'Asia/Kolkata')::date; g text;
begin
  if not exists (select 1 from public.players where username = u and hash = p_hash) then
    return jsonb_build_object('ok', false, 'why', 'login');
  end if;
  if coalesce(p_day, '') !~ '^20[0-9]{2}-[01][0-9]-[0-3][0-9]$' then return jsonb_build_object('ok', false, 'why', 'bad'); end if;
  begin d := p_day::date; exception when others then return jsonb_build_object('ok', false, 'why', 'bad'); end;
  if d not in (today, today - 1) then return jsonb_build_object('ok', false, 'why', 'late'); end if;
  insert into public.wtf_stats (username) values (u) on conflict (username) do nothing;
  select * into s from public.wtf_stats where username = u for update;
  if s.order_day is null or s.order_day < d then
    o := public.wtf_order_of(d); g := o ->> 'gift';
    update public.wtf_stats set order_day = d,
      bag = jsonb_set(bag, array[g], to_jsonb(least(999, coalesce((s.bag ->> g)::int, 0) + (o ->> 'uses')::int))) where username = u;
  end if;
  return public.wtf_view(u);
end $$;
revoke all on function public.wtf_order_of(date), public.wtf_order(), public.wtf_gift(text,text,text) from public, anon, authenticated;
grant execute on function public.wtf_order(), public.wtf_gift(text,text,text) to anon;

-- Top ocean fishers, all time or this week. Shows display names only, never usernames.
create or replace function public.wtf_top(p_week boolean default false)
returns jsonb language sql stable security definer set search_path = public as $$
  select coalesce(jsonb_agg(jsonb_build_object('name', name, 'points', points) order by points desc, name), '[]'::jsonb) from (
    (select p.display_name as name, s.ocean as points from public.wtf_stats s join public.players p using (username)
      where not coalesce(p_week, false) and s.ocean > 0 and s.username <> 'abhinav1' order by s.ocean desc limit 50)
    union all
    (select p.display_name, w.points from public.wtf_weeks w join public.players p using (username)
      where coalesce(p_week, false) and w.week = date_trunc('week', now() at time zone 'utc')::date and w.points > 0 and w.username <> 'abhinav1'
      order by w.points desc limit 50)
  ) x
$$;

-- The leaderboard, all time or this week. A player in the top 20 gets the top 20. Anyone lower gets ranks 1 to 19,
-- then their own rank with three players above and three below ("near"). Equal points share a rank.
-- Each line carries that player's character, so the game can draw their face beside the name.
create or replace function public.wtf_board(p_week boolean default false, p_username text default null, p_hash text default null)
returns jsonb language plpgsql stable security definer set search_path = public as $$
declare u text; wk date := date_trunc('week', now() at time zone 'utc')::date; r jsonb;
begin
  select username into u from public.players where username = lower(p_username) and hash = p_hash;
  with b as (
    select s.username, s.ocean as points from public.wtf_stats s where not coalesce(p_week, false) and s.ocean > 0 and s.username <> 'abhinav1'
    union all
    select w.username, w.points from public.wtf_weeks w where coalesce(p_week, false) and w.week = wk and w.points > 0 and w.username <> 'abhinav1'
  ), k as (
    select b.*, rank() over (order by b.points desc) as pos, row_number() over (order by b.points desc, b.username) as n from b
  ), m as (select k.pos, k.points, k.n from k where k.username = u
  ), x as (
    select k.n, k.n <= case when m.n > 24 then 19 else 20 end as top,
           jsonb_build_object('pos', k.pos, 'n', k.n, 'name', p.display_name, 'points', k.points, 'me', coalesce(k.username = u, false), 'look', st.look, 'sea', coalesce(st.sea_s, 0)) as line
    from k left join m on true join public.players p using (username) left join public.wtf_stats st using (username)
    where k.n <= 20 or (m.n > 20 and k.n between m.n - 3 and m.n + 3)
  )
  select jsonb_build_object(
    'sea_from', (select day from public.wtf_marks where name = 'sea'),
    'players', (select count(*) from k),
    'me', (select jsonb_build_object('pos', m.pos, 'points', m.points) from m),
    'top', coalesce((select jsonb_agg(x.line order by x.n) from x where x.top), '[]'::jsonb),
    'near', coalesce((select jsonb_agg(x.line order by x.n) from x where not x.top and (select m.n from m) between x.n - 3 and x.n + 3), '[]'::jsonb)) into r;
  return r;
end $$;

-- The shared ocean: who is fishing right now, in groups of up to 6. Rows vanish 75 seconds after a phone goes quiet.
create table if not exists public.wtf_sea (
  id    text primary key,           -- a random id for this visit, not the username
  shoal int not null,
  seen  timestamptz not null default now()
);
create index if not exists wtf_sea_shoal on public.wtf_sea (shoal);
alter table public.wtf_sea enable row level security;
revoke all on public.wtf_sea from public, anon, authenticated;

-- Called on arrival and then every 25 seconds. New arrivals join the fullest group with room;
-- someone left alone is moved to a group that has people in it.
create or replace function public.wtf_swim(p_id text, p_leave boolean default false)
returns jsonb language plpgsql security definer set search_path = public as $$
declare cur int; mates int := 0; best int;
begin
  if p_id is null or p_id !~ '^[0-9a-f]{16}$' then return jsonb_build_object('ok', false); end if;
  perform pg_advisory_xact_lock(727016);
  delete from public.wtf_sea where seen < now() - interval '75 seconds' or (p_leave and id = p_id);
  if p_leave then return jsonb_build_object('ok', true); end if;
  select shoal into cur from public.wtf_sea where id = p_id;
  if cur is not null then select count(*) into mates from public.wtf_sea where shoal = cur and id <> p_id; end if;
  if cur is null and (select count(*) from public.wtf_sea) >= 5000 then return jsonb_build_object('ok', false, 'why', 'busy'); end if;
  if mates = 0 then
    select shoal into best from public.wtf_sea where id <> p_id group by shoal
    having count(*) < 6 and (cur is null or count(*) >= 2 or shoal < cur)
    order by count(*) desc, shoal limit 1;
    cur := coalesce(best, cur, (select min(n) from generate_series(1, 5001) n
                                where not exists (select 1 from public.wtf_sea where shoal = n)));
  end if;
  insert into public.wtf_sea (id, shoal, seen) values (p_id, cur, now())
  on conflict (id) do update set shoal = excluded.shoal, seen = now();
  return jsonb_build_object('ok', true, 'shoal', cur, 'online', (select count(*) from public.wtf_sea));
end $$;

revoke all on function public.wtf_board(boolean,text,text), public.wtf_swim(text,boolean) from public, anon, authenticated;
grant execute on function public.wtf_board(boolean,text,text), public.wtf_swim(text,boolean) to anon;

revoke all on function public.wtf_view(text), public.wtf_me(text,text,int),
  public.wtf_log(text,text,text,text,jsonb,jsonb,jsonb,jsonb), public.wtf_top(boolean) from public, anon, authenticated;
grant execute on function public.wtf_me(text,text,int),
  public.wtf_log(text,text,text,text,jsonb,jsonb,jsonb,jsonb), public.wtf_top(boolean) to anon;

-- Forgotten passwords. Nobody can read a password here, not even you: only a scrambled form is stored. To help someone,
-- make a one-time code in the SQL Editor and send it to them:
--     select wtf_reset_code('their_username');
-- They tap "Forgot password?" in the game and choose a new password themselves. It changes their login for both games.
create table if not exists public.wtf_resets (
  username text primary key references public.players (username) on update cascade on delete cascade,
  code     text not null,           -- scrambled too
  tries    int not null default 0,
  expires  timestamptz not null
);
alter table public.wtf_resets enable row level security;
revoke all on public.wtf_resets from public, anon, authenticated;

create or replace function public.wtf_reset_code(p_username text)
returns text language plpgsql security definer set search_path = public as $$
declare u text := lower(trim(p_username)); c text;
begin
  if not exists (select 1 from public.players where username = u) then
    return 'There is no player with the username "' || coalesce(u, '') || '". Check the spelling in the players table.';
  end if;
  c := translate(left(gen_random_uuid()::text, 8), '0123456789abcdef', 'ABCDEFGHJKMNPRTW');
  insert into public.wtf_resets (username, code, tries, expires)
  values (u, encode(sha256(convert_to(u || ':' || c, 'UTF8')), 'hex'), 0, now() + interval '24 hours')
  on conflict (username) do update set code = excluded.code, tries = 0, expires = excluded.expires;
  return 'Code for ' || u || ':  ' || left(c, 4) || '-' || right(c, 4) || '  (works once, for 24 hours)';
end $$;

create or replace function public.wtf_reset(p_username text, p_code text, p_salt text, p_hash text)
returns jsonb language plpgsql security definer set search_path = public as $$
declare u text := lower(trim(p_username)); r public.wtf_resets;
begin
  if coalesce(p_salt, '') !~ '^[0-9a-f]{16,64}$' or coalesce(p_hash, '') !~ '^[0-9a-f]{64}$' then
    return jsonb_build_object('ok', false, 'why', 'bad');
  end if;
  select * into r from public.wtf_resets where username = u for update;
  if not found or r.expires < now() or r.tries >= 5 then return jsonb_build_object('ok', false, 'why', 'code'); end if;
  if r.code <> encode(sha256(convert_to(u || ':' || upper(regexp_replace(coalesce(p_code, ''), '[^A-Za-z]', '', 'g')), 'UTF8')), 'hex') then
    update public.wtf_resets set tries = tries + 1 where username = u;
    return jsonb_build_object('ok', false, 'why', 'code');
  end if;
  update public.players set salt = p_salt, hash = p_hash where username = u;
  delete from public.wtf_resets where username = u;
  return jsonb_build_object('ok', true);
end $$;
revoke all on function public.wtf_reset_code(text), public.wtf_reset(text,text,text,text) from public, anon, authenticated;
grant execute on function public.wtf_reset(text,text,text,text) to anon;

-- ------------------------------------------------------------------ chat
-- Everyone fishing in the ocean shares one chat, and every pond party has its own. Only a logged-in player can write, under their own display name.
-- Messages show for an hour and are deleted after a day. Players, hidden messages and reports are never sent out.
create table if not exists public.wtf_chat (
  id bigserial primary key,
  username text not null references public.players(username) on delete cascade,
  body text not null,
  sent timestamptz not null default now(),
  hidden boolean not null default false
);
alter table public.wtf_chat add column if not exists room text not null default '';   -- '' is the ocean, otherwise the code of a pond party
create index if not exists wtf_chat_sent on public.wtf_chat (sent);
create table if not exists public.wtf_chat_reports (
  id bigint not null references public.wtf_chat(id) on delete cascade,
  by_user text not null references public.players(username) on delete cascade,
  primary key (id, by_user)
);
create table if not exists public.wtf_chat_mutes (username text primary key references public.players(username) on delete cascade, until timestamptz not null);
-- Words that are refused, kept as fingerprints so that this file stays clean. inside: also refused within a longer word.
create table if not exists public.wtf_rude (h text primary key, inside boolean not null default false);
alter table public.wtf_chat enable row level security;
alter table public.wtf_chat_reports enable row level security;
alter table public.wtf_chat_mutes enable row level security;
alter table public.wtf_rude enable row level security;
revoke all on public.wtf_chat, public.wtf_chat_reports, public.wtf_chat_mutes, public.wtf_rude from public, anon, authenticated;
revoke all on sequence public.wtf_chat_id_seq from public, anon, authenticated;
insert into public.wtf_rude (h, inside) values
  ('00da35e3e57a20f7',false), ('031fae973ad356fe',false), ('035dfd8fb7d5ed22',false), ('043069d023e4b7b2',false), ('04a9747eca3f2bdf',false),
  ('060cb5d9ad3d9c4a',false), ('0750063c7df0b6cd',false), ('0a534214f0eac455',false), ('0b3bb3bc6a7c7715',false), ('0bd698f410ecf788',true),
  ('0d6de63e3aee6df8',true), ('0dee18adda1bf647',false), ('0f36e11eb27663ee',false), ('10993aee820a8c8a',true), ('11ab13e2da506260',false),
  ('128a9808b4d2b8d1',false), ('133bf11b1a7451cf',false), ('13daa6ebee21061c',false), ('1588d8ea52e5559c',false), ('161d597bb055f83e',true),
  ('18a1288d70987b5e',true), ('19475da0148244c1',false), ('1a3ea53b30d71fe2',false), ('1af0d200362e4484',true), ('1b91ca1b3c2e948e',false),
  ('1b95b01d5be34f41',false), ('1bf7c294f8a6c8ec',false), ('1c548d2ed84d964f',false), ('1cae1858b2585d41',false), ('1dc130a73adc3130',false),
  ('20ef8ef3fa654c21',false), ('213d8a9e88fef756',true), ('21e902bd44315f28',false), ('21f3c0c08edff176',false), ('221e5ad7cafc5b3d',true),
  ('244cfc997d782b9b',false), ('26c758bfc6768f1a',true), ('2773c0c709f6800e',false), ('277f9b94d4adb9c9',true), ('28085ea9f7ef2972',false),
  ('288ae79732bedeb7',false), ('2c78e5feb90057c0',true), ('2cee2ef50dda5e28',false), ('2d4c9980f817a17e',false), ('2d988df0dfeea118',false),
  ('3194e9eb1b55e80d',true), ('32294513463a42b2',true), ('3233f39025baf29d',false), ('3239bb213c965f14',true), ('338c3cbd3dc2f5b6',false),
  ('347be5a52b192e06',false), ('349e5aac4b8fbc21',false), ('366957bda9120c38',false), ('38636b8371cecb1e',true), ('3a525b986aad458d',true),
  ('3aea7b54fce8cdad',false), ('3b111a3e3ba55427',true), ('3b877c3a8ad79f42',true), ('3b8bc00419d2763f',false), ('3bed9f00be16510d',false),
  ('3c546c9dc52e345a',true), ('3cdbeaa16d475806',false), ('3fe83173047b0dff',false), ('4051319c101f8360',false), ('40983972a9d3c046',false),
  ('4256413726e01638',false), ('45ccbfb863d388ba',false), ('46b5e01d34f0bea3',true), ('470822101fcb855e',false), ('47a48a65bbd5dbaa',true),
  ('48310181165c2f16',false), ('4a75ad452b4b970d',false), ('4b11d0f11f4c25f0',false), ('4b23a68441e271f0',false), ('4b8e6f1c1f58f70e',false),
  ('4c2ef866bd0f84df',false), ('4df41a44fa7cc09a',false), ('4e0bc5ea7016f991',true), ('4f81877f8159139f',false), ('504081a2ee8dbe95',false),
  ('50575e115a621ca4',false), ('520822f8e3d15ee9',false), ('52b3be3fa40707f0',false), ('54f070dc0b822805',false), ('56a1977cb375ac9d',false),
  ('56d61e85c36ace50',true), ('5b193caca893f526',false), ('5b40dbdfbc7063d3',false), ('5b47af5a626af994',false), ('5c1676e6c68823ee',false),
  ('5fd9318f48fd3a1a',false), ('6045c94606857d85',false), ('611dec18d442bd78',false), ('61dddff24b13d8ea',false), ('62216c8a81750483',true),
  ('627711968a353b89',false), ('633121084999a0f9',false), ('644b4ec14fc7f901',false), ('65cc135b829c2a91',true), ('67bcd50672c3f20a',false),
  ('68af6d566518108c',false), ('6a500d9d78d17a94',false), ('6a6f10263c6145ab',true), ('6c7fee7efeacaf2b',false), ('6ca1456a45c6f294',false),
  ('6d18ccffa60ed292',true), ('6ee29604a1ac16d2',true), ('704a71e4499ee364',true), ('7053a0b359ede895',false), ('70bfa8734ba27c3c',false),
  ('72ab9908b182dfc6',true), ('757b90e027ce93e0',true), ('75831f409f397975',false), ('75b5b281dfd81d65',false), ('75e0f3c14a16369c',true),
  ('79718f5861693809',false), ('7bd57f557370aaba',true), ('7bf806598b6988c5',false), ('7e9058b2a585d435',false), ('80572876fb387ef1',true),
  ('80cf68bf2aebd72a',false), ('8122eaaa873d8d94',false), ('8203b7b88f117b9f',false), ('83fe33424a55fd6c',false), ('85e1e8588d19c76e',false),
  ('8834f328d7699e97',false), ('8aff56f7e942422d',false), ('8bfea892bea360bf',false), ('8ccfbe9a1881da08',true), ('8d9cc3d538ef3866',true),
  ('8e8daf1f022048c3',true), ('9083fe4cb2750790',false), ('91d722b8a3c09958',true), ('92e9c12260539293',true), ('935d47fb47c3e3dd',false),
  ('94bd3966e4a9a16a',true), ('94eefc3e432b900e',true), ('987ca1bdcb472a96',false), ('9b0fefd6502d8a3b',false), ('9ca77ee0aade78d7',false),
  ('9cf3c8c8c9449f74',true), ('9dde284dba0467f6',false), ('9eb7f4a8effb9b80',false), ('9f66154e2b557b1c',false), ('a1a79b4aa77ddc16',false),
  ('a1dddd8de9f942f3',true), ('a3cc9d4e2fc7b359',false), ('a40975f22c4deb81',false), ('a44cd00a60b21011',false), ('a4bed42251647bff',false),
  ('aaaba79b78bec4f0',false), ('ab084f2cf1ab1a6f',false), ('adaf4a26dfda8eaf',false), ('ae73c24e1db4e7aa',false), ('aedccd53179470a1',false),
  ('af016711f9481db8',true), ('b0bfb6691c89757a',false), ('b15c04ad3aa5bd4e',false), ('b34a653ce80f7dd8',true), ('b39b108c01ece21b',false),
  ('b4bf42c5346bebcb',true), ('b7155af29c0015a4',false), ('b827eb0fd9a90d4e',false), ('b9e3988ad2450fb6',true), ('c0561297b5f40d9b',true),
  ('c0b969430d8949e5',true), ('c5848be029dd7e00',false), ('c59f080d6153ade7',true), ('c83e42cb12c64579',true), ('c8d49a94d24f232d',false),
  ('c8ff0b44e698e6c2',true), ('c945663eb2f04ab7',false), ('c95e8e5ad644bc46',true), ('c962dade43afb98e',true), ('ca52b3a72ed80006',true),
  ('cc1dba69d1ae0c48',true), ('cc9463c5295e395f',true), ('cd11156f40e1c08a',false), ('cd8f0157a831f8b3',false), ('cdadbf36e298361b',false),
  ('cde37c88d7a2ae2a',false), ('ce74d1bc91b9d741',false), ('ce75ef0c9864686f',true), ('ce95c0a6125040a0',true), ('d0303b155923f535',false),
  ('d03b6bea754bb1d5',false), ('d04f6b3dccbfc53b',false), ('d0da05f3489f487e',false), ('d1e82848c3b13692',true), ('d24777531ec2a672',true),
  ('d65f169d99817c0d',true), ('d80c25027c19c5d2',true), ('d99389a0cd0e4d81',false), ('da00d7b0ef1cfcd9',false), ('da50f31e9caf69a0',true),
  ('da76f079f580eb71',false), ('dba6be0d9d65912e',false), ('dd0dcf6334d0bb28',false), ('de3a32426cfb25b9',false), ('e1f8f257d440e92d',true),
  ('e1ff0c19e067baf2',true), ('e340eb7301880686',false), ('e55a2005fe645d31',false), ('e9e0e2e9a4561a3c',false), ('ea7c364b124651b7',true),
  ('eafde3cfa0f12aa0',true), ('eb1943b7430f779c',false), ('ebbdc8652e902a4c',false), ('ec1ce79149e2fb68',false), ('ed435b14eec774d5',false),
  ('edf74b7219bdda9d',false), ('ee32bb493e249ee9',false), ('f2737a3a71ca7af1',true), ('f32e27dda423692a',false), ('f402b819620d2a97',true),
  ('f46df7bacaff6487',false), ('f5891d786328db46',false), ('f7cf3ee4a4f5789a',false), ('f972ab1fc480317b',true), ('f98fd6815a45b180',false),
  ('f9db519b79691bdf',true), ('fbb468eb44cf9aef',false), ('fd80d02016e98b26',true)
on conflict (h) do nothing;

-- For you, in the SQL editor:  select wtf_ban_word('word');            refuse one more word
--                              select wtf_mute('Display name', 24);    no chat for that player for 24 hours (0 lifts it)
--                              select * from wtf_chat_log;             the last day, with who wrote what and how often it was reported
create or replace function public.wtf_ban_word(p_word text, p_inside boolean default false)
returns text language sql security definer set search_path = public as $$
  insert into public.wtf_rude (h, inside) values (left(md5('wtf:' || lower(btrim(p_word))), 16), p_inside)
  on conflict (h) do update set inside = excluded.inside returning 'added'
$$;
create or replace function public.wtf_mute(p_name text, p_hours int default 24)
returns text language plpgsql security definer set search_path = public as $$
declare n int;
begin
  if p_hours <= 0 then
    delete from public.wtf_chat_mutes where username in (select username from public.players where lower(display_name) = lower(p_name) or username = lower(p_name));
  else
    insert into public.wtf_chat_mutes select username, now() + make_interval(hours => p_hours) from public.players
      where lower(display_name) = lower(p_name) or username = lower(p_name)
    on conflict (username) do update set until = excluded.until;
  end if;
  get diagnostics n = row_count;
  return n || ' player(s)';
end $$;
create or replace view public.wtf_chat_log with (security_invoker = true) as
  select c.id, c.sent at time zone 'Asia/Kolkata' as sent, p.display_name, c.username, c.body, c.hidden,
         (select count(*) from public.wtf_chat_reports r where r.id = c.id) as reports,
         case when c.room = '' then 'Ocean' else 'party ' || upper(c.room) end as place
  from public.wtf_chat c join public.players p using (username) order by c.id desc;
revoke all on public.wtf_chat_log from public, anon, authenticated;

-- Is there a refused word in it? Sees through capitals, st@rs, l e t t e r s and strettttched words (internal helper).
create or replace function public.wtf_is_rude(p_text text)
returns boolean language plpgsql stable security definer set search_path = public as $$
declare s text := lower(normalize(p_text, NFC)); w text; v text; t text;
begin
  s := translate(s, '@$!013457|', 'asioieastl');
  s := regexp_replace(s, '[*._''’`~^-]+', '', 'g');
  s := btrim(regexp_replace(s, '[^a-z\u0900-\u097f]+', ' ', 'g'));
  t := regexp_replace(' ' || s || ' ', '(?<= [a-z]) (?=[a-z] )', '', 'g');       -- single letters in a row become one word
  foreach w in array string_to_array(btrim(s || ' ' || btrim(t)), ' ') loop
    continue when w = '';
    foreach v in array array[w, regexp_replace(w, '(.)\1{2,}', '\1', 'g'), regexp_replace(w, '(.)\1{2,}', '\1\1', 'g'), regexp_replace(w, '(.)\1+', '\1', 'g')] loop
      if exists (select 1 from public.wtf_rude r where r.h = left(md5('wtf:' || v), 16)
                 and (r.inside or v = w or length(v) > 3)) then return true; end if;
      if length(v) > 4 and exists (
        select 1 from generate_series(1, length(v) - 3) a(i) cross join generate_series(4, least(13, length(v))) n(l)
        join public.wtf_rude r on r.inside and r.h = left(md5('wtf:' || substr(v, a.i, n.l)), 16) where a.i + n.l - 1 <= length(v)) then return true; end if;
    end loop;
  end loop;
  return false;
end $$;

-- Say something. why: login, muted, empty, long, private (links, phone numbers, addresses), rude, slow, again
drop function if exists public.wtf_say(text,text,text);
create or replace function public.wtf_say(p_username text, p_hash text, p_text text, p_room text default '')
returns jsonb language plpgsql security definer set search_path = public as $$
declare u text := lower(p_username); s text; d text; last_at timestamptz; last_body text; n int; v_id bigint;
begin
  if not exists (select 1 from public.players where username = u and hash = p_hash) then
    return jsonb_build_object('ok', false, 'why', 'login');
  end if;
  if coalesce(p_room, '') !~ '^([a-z]{4})?$' then return jsonb_build_object('ok', false, 'why', 'bad'); end if;
  if exists (select 1 from public.wtf_chat_mutes where username = u and until > now()) then return jsonb_build_object('ok', false, 'why', 'muted'); end if;
  s := btrim(regexp_replace(regexp_replace(coalesce(p_text, ''), '[\u200b\u200e\u200f\u202a-\u202e\u2060-\u2069\ufeff]', '', 'g'), '[[:space:][:cntrl:]]+', ' ', 'g'));
  if s = '' then return jsonb_build_object('ok', false, 'why', 'empty'); end if;
  if length(s) > 100 then return jsonb_build_object('ok', false, 'why', 'long'); end if;
  d := regexp_replace(translate(s, '०१२३४५६७८९', '0123456789'), '[^0-9]', '', 'g');
  if length(d) >= 7 or s ~* '(https?:|www\.|wa\.me|t\.me|[a-z0-9]\.(com|in|net|org|io|me|gg|ly|co|app|xyz|info|link|site|shop|online)([^a-z]|$)|@[a-z0-9_.]{3,}|[a-z0-9_.]{2,}@)' then
    return jsonb_build_object('ok', false, 'why', 'private');
  end if;
  if public.wtf_is_rude(s) then return jsonb_build_object('ok', false, 'why', 'rude'); end if;
  perform pg_advisory_xact_lock(hashtext('wtf_say:' || u));
  select sent, body into last_at, last_body from public.wtf_chat where username = u order by id desc limit 1;
  select count(*) into n from public.wtf_chat where username = u and sent > now() - interval '1 minute';
  if n >= 10 or last_at > now() - interval '1.5 seconds' then return jsonb_build_object('ok', false, 'why', 'slow'); end if;
  if lower(last_body) = lower(s) and last_at > now() - interval '30 seconds' then return jsonb_build_object('ok', false, 'why', 'again'); end if;
  delete from public.wtf_chat where sent < now() - interval '1 day';
  insert into public.wtf_chat (username, body, room) values (u, s, coalesce(p_room, '')) returning id into v_id;
  return jsonb_build_object('ok', true, 'id', v_id);
end $$;

-- What was said after message p_after, during the last hour, the newest 20 at most. who: a stable tag for "hide this player", not the username.
drop function if exists public.wtf_talk(bigint,text,text);
create or replace function public.wtf_talk(p_after bigint default 0, p_username text default null, p_hash text default null, p_room text default '')
returns jsonb language sql stable security definer set search_path = public as $$
  with me as (select username from public.players where username = lower(p_username) and hash = p_hash),
  m as (select c.* from public.wtf_chat c where c.room = coalesce(p_room, '') and c.sent > now() - interval '1 hour' and not c.hidden and c.id > coalesce(p_after, 0) order by c.id desc limit 20)
  select jsonb_build_object('ok', true,
    'last', coalesce((select max(id) from public.wtf_chat), 0),
    'gone', coalesce((select jsonb_agg(id) from public.wtf_chat where hidden and room = coalesce(p_room, '') and sent > now() - interval '1 hour'), '[]'::jsonb),
    'msgs', coalesce((select jsonb_agg(jsonb_build_object('id', m.id, 'name', p.display_name, 'text', m.body, 'look', s.look,
              'who', left(md5('who:' || p.salt || m.username), 12), 'me', m.username = (select username from me)) order by m.id)
            from m join public.players p using (username) left join public.wtf_stats s using (username)), '[]'::jsonb))
$$;

-- Report a message. Two different players hide it for everyone; three hidden messages in a day and the writer is muted for a day.
create or replace function public.wtf_report(p_username text, p_hash text, p_id bigint)
returns jsonb language plpgsql security definer set search_path = public as $$
declare u text := lower(p_username); w text;
begin
  if not exists (select 1 from public.players where username = u and hash = p_hash) then
    return jsonb_build_object('ok', false, 'why', 'login');
  end if;
  select username into w from public.wtf_chat where id = p_id;
  if w is null or w = u then return jsonb_build_object('ok', false, 'why', 'bad'); end if;
  insert into public.wtf_chat_reports values (p_id, u) on conflict do nothing;
  if (select count(*) from public.wtf_chat_reports where id = p_id) >= 2 then
    update public.wtf_chat set hidden = true where id = p_id;
    if (select count(*) from public.wtf_chat where username = w and hidden) >= 3 then
      insert into public.wtf_chat_mutes values (w, now() + interval '1 day') on conflict (username) do update set until = greatest(public.wtf_chat_mutes.until, excluded.until);
    end if;
  end if;
  return jsonb_build_object('ok', true);
end $$;
revoke all on function public.wtf_ban_word(text,boolean), public.wtf_mute(text,int), public.wtf_is_rude(text), public.wtf_say(text,text,text,text),
  public.wtf_talk(bigint,text,text,text), public.wtf_report(text,text,bigint) from public, anon, authenticated;
grant execute on function public.wtf_say(text,text,text,text), public.wtf_talk(bigint,text,text,text), public.wtf_report(text,text,bigint) to anon;

-- ------------------------------------------------------------------ sea time
-- The phone reports the seconds it counted. Never more is added than has really passed since the last report, and never more than an hour at once.
create or replace function public.wtf_sea_time(p_username text, p_hash text, p_secs int)
returns jsonb language plpgsql security definer set search_path = public as $$
declare u text := lower(p_username); s public.wtf_stats; n int;
begin
  if not exists (select 1 from public.players where username = u and hash = p_hash) then
    return jsonb_build_object('ok', false, 'why', 'login');
  end if;
  insert into public.wtf_stats (username) values (u) on conflict (username) do nothing;
  select * into s from public.wtf_stats where username = u for update;
  n := greatest(0, least(coalesce(p_secs, 0), 3600, case when s.sea_at is null then 3600 else floor(extract(epoch from now() - s.sea_at))::int end));
  if n > 0 then update public.wtf_stats set sea_s = sea_s + n, sea_at = now() where username = u; end if;
  return jsonb_build_object('ok', true, 'sea', s.sea_s + n);
end $$;
-- An anniversary was celebrated, so no other phone shows it again.
create or replace function public.wtf_fete(p_username text, p_hash text, p_months int)
returns jsonb language plpgsql security definer set search_path = public as $$
begin
  update public.wtf_stats s set fete = greatest(fete, least(p_months, 1200)) from public.players p
    where p.username = lower(p_username) and p.hash = p_hash and s.username = p.username;
  return jsonb_build_object('ok', found);
end $$;
-- The biggest of every kind that anyone has landed, and who did.
create or replace function public.wtf_sizes()
returns jsonb language sql stable security definer set search_path = public as $$
  select coalesce(jsonb_object_agg(x.key, jsonb_build_array(x.cm, x.display_name)), '{}'::jsonb) from (
    select distinct on (e.key) e.key, e.value::numeric as cm, p.display_name
      from public.wtf_stats t join public.players p using (username) cross join lateral jsonb_each_text(t.sizes) e
     order by e.key, e.value::numeric desc, t.created_at) x
$$;
revoke all on function public.wtf_sizes() from public, anon, authenticated;
grant execute on function public.wtf_sizes() to anon;
-- Finding 50 creatures, and finding every one of them: a hat nobody can buy, and points. Once each, counted from the catches kept here.
create or replace function public.wtf_dex(p_username text, p_hash text, p_step text)
returns jsonb language plpgsql security definer set search_path = public as $$
declare u text := lower(p_username); s public.wtf_stats; found_n int; all_n int; hat text; pts int;
begin
  if not exists (select 1 from public.players where username = u and hash = p_hash) then
    return jsonb_build_object('ok', false, 'why', 'login');
  end if;
  select * into s from public.wtf_stats where username = u for update;
  if not found or coalesce(p_step, '') not in ('50', 'all') then return jsonb_build_object('ok', false, 'why', 'bad'); end if;
  select count(*) filter (where coalesce((s.catches ->> name)::int, 0) > 0), count(*) into found_n, all_n from public.wtf_species;
  if found_n < (case p_step when '50' then 50 else all_n end) then return jsonb_build_object('ok', false, 'why', 'more', 'n', found_n); end if;
  hat := case p_step when '50' then 'hat_explorer' else 'hat_crown' end;
  pts := case p_step when '50' then 2000 else 10000 end;
  if s.wardrobe ? hat then return public.wtf_view(u) || jsonb_build_object('won', 0); end if;
  update public.wtf_stats set ocean = ocean + pts, wardrobe = s.wardrobe || to_jsonb(hat) where username = u;
  insert into public.wtf_feed (username, kind, what) values (u, 'dex', p_step);
  return public.wtf_view(u) || jsonb_build_object('won', pts);
end $$;
revoke all on function public.wtf_dex(text,text,text) from public, anon, authenticated;
grant execute on function public.wtf_dex(text,text,text) to anon;
revoke all on function public.wtf_sea_time(text,text,int), public.wtf_fete(text,text,int) from public, anon, authenticated;
grant execute on function public.wtf_sea_time(text,text,int), public.wtf_fete(text,text,int) to anon;

-- ------------------------------------------------------------------ the order's progress
create or replace function public.wtf_order_save(p_username text, p_hash text, p_day text, p_n int, p_set text default '')
returns jsonb language plpgsql security definer set search_path = public as $$
declare u text := lower(p_username); a bigint := floor(extract(epoch from clock_timestamp()) * 1000);
begin
  if not exists (select 1 from public.players where username = u and hash = p_hash) then
    return jsonb_build_object('ok', false, 'why', 'login');
  end if;
  if p_day is distinct from (now() at time zone 'Asia/Kolkata')::date::text then return jsonb_build_object('ok', false, 'why', 'late'); end if;
  if p_n is null or p_n not between 0 and 400 or length(coalesce(p_set, '')) > 300 then return jsonb_build_object('ok', false, 'why', 'bad'); end if;
  insert into public.wtf_stats (username) values (u) on conflict (username) do nothing;
  update public.wtf_stats set order_prog = jsonb_build_object('day', p_day, 'n', p_n, 'set', coalesce(p_set, ''), 'at', a) where username = u;
  return jsonb_build_object('ok', true, 'at', a);
end $$;
revoke all on function public.wtf_order_save(text,text,text,int,text) from public, anon, authenticated;
grant execute on function public.wtf_order_save(text,text,text,int,text) to anon;

-- ------------------------------------------------------------------ notifications
-- Two kinds: a reminder in the evening while the daily order is still open, and news written by hand. Nobody gets more than one a day.
-- The messages are sent by the Edge Function "wtf-notify" (database/notify-function.txt). A timer in here wakes it only when there is something to send.
--
-- TO SEND NEWS, run one of these in the SQL Editor:
--     select wtf_announce('Text of the message', 'your_username');     -- only to you, straight away, to see how it looks
--     select wtf_announce('Text of the message');                      -- to everyone with Game news on, by day where they live
create table if not exists public.wtf_push (            -- one row per phone that said yes
  endpoint  text primary key,
  username  text not null references public.players (username) on update cascade on delete cascade,
  p256dh    text not null,
  auth      text not null,
  tz        text not null default 'Asia/Kolkata',
  daily     boolean not null default true,
  news      boolean not null default true,
  made      timestamptz not null default now(),
  last_at   timestamptz,                                -- the last message
  last_day  date,                                       -- the same, as a date where the player lives
  last_post bigint not null default 0,
  ignored   int not null default 0                      -- reminders in a row without fishing afterwards; three and they stop
);
create index if not exists wtf_push_user on public.wtf_push (username);
create table if not exists public.wtf_posts (
  id bigserial primary key,
  title text not null,
  body text not null,
  only_user text,
  at timestamptz not null default now()
);
-- The keys are made here and by the sender itself, on their first run. They never leave this project, so there is nothing to copy by hand.
create table if not exists public.wtf_push_conf (
  id   int primary key default 1 check (id = 1),
  url  text not null,
  key  text not null,
  pub  text,
  priv text
);
insert into public.wtf_push_conf (url, key) values
  ('https://egcoscxhidhlktqyqtit.supabase.co/functions/v1/wtf-notify', replace(gen_random_uuid()::text || gen_random_uuid()::text, '-', ''))
on conflict (id) do update set url = excluded.url;
alter table public.wtf_push enable row level security;
alter table public.wtf_posts enable row level security;
alter table public.wtf_push_conf enable row level security;
revoke all on public.wtf_push, public.wtf_posts, public.wtf_push_conf from public, anon, authenticated, service_role;
revoke all on sequence public.wtf_posts_id_seq from public, anon, authenticated;

-- The public half of the key, which a phone needs to say yes. Empty until the sender has run once; until then the game shows no switches.
create or replace function public.wtf_push_key()
returns text language sql stable security definer set search_path = public as $$ select pub from public.wtf_push_conf $$;

-- Only the real delivery services of Google, Apple, Mozilla and Microsoft are accepted as an address.
create or replace function public.wtf_push_set(p_username text, p_hash text, p_endpoint text, p_p256dh text, p_auth text, p_tz text, p_daily boolean, p_news boolean)
returns jsonb language plpgsql security definer set search_path = public as $$
declare u text := lower(p_username); z text := 'Asia/Kolkata';
begin
  if not exists (select 1 from public.players where username = u and hash = p_hash) then
    return jsonb_build_object('ok', false, 'why', 'login');
  end if;
  if coalesce(p_endpoint, '') !~ '^https://(fcm\.googleapis\.com|([a-z0-9-]+\.)*push\.apple\.com|([a-z0-9-]+\.)*push\.services\.mozilla\.com|([a-z0-9-]+\.)*notify\.windows\.com)/[^[:space:]]+$'
     or length(p_endpoint) > 1000 or coalesce(p_p256dh, '') !~ '^[A-Za-z0-9_-]{87}$' or coalesce(p_auth, '') !~ '^[A-Za-z0-9_-]{22}$' then
    return jsonb_build_object('ok', false, 'why', 'bad');
  end if;
  if not coalesce(p_daily, false) and not coalesce(p_news, false) then
    delete from public.wtf_push where endpoint = p_endpoint;
    return jsonb_build_object('ok', true);
  end if;
  select name into z from pg_timezone_names where name = p_tz;
  z := coalesce(z, 'Asia/Kolkata');
  insert into public.wtf_push (endpoint, username, p256dh, auth, tz, daily, news)
    values (p_endpoint, u, p_p256dh, p_auth, z, coalesce(p_daily, false), coalesce(p_news, false))
  on conflict (endpoint) do update set username = u, p256dh = excluded.p256dh, auth = excluded.auth, tz = z, daily = excluded.daily, news = excluded.news;
  delete from public.wtf_push where username = u and endpoint not in (select endpoint from public.wtf_push where username = u order by made desc limit 5);
  return jsonb_build_object('ok', true);
end $$;
create or replace function public.wtf_push_off(p_endpoint text)
returns void language sql security definer set search_path = public as $$ delete from public.wtf_push where endpoint = p_endpoint $$;
revoke all on function public.wtf_push_key(), public.wtf_push_off(text), public.wtf_push_set(text,text,text,text,text,text,boolean,boolean) from public, anon, authenticated;
grant execute on function public.wtf_push_key(), public.wtf_push_off(text), public.wtf_push_set(text,text,text,text,text,text,boolean,boolean) to anon;

-- ------------------------------------------------------------------ the ocean hour
-- When everybody fishes together. Change it whenever you like; phones notice within 15 minutes:
--     update wtf_hour_plan set days = '{6}', at = '21:00', mins = 60;     -- India time. 0 = Sunday, 1 = Monday ... 6 = Saturday; '{3,6}' means two days
--     update wtf_hour_plan set live = false;                             -- switches it off, true brings it back
create table if not exists public.wtf_hour_plan (
  id   int primary key default 1 check (id = 1),
  days int[] not null default '{6}',
  at   time not null default '21:00',
  mins int not null default 60 check (mins between 10 and 720),
  live boolean not null default true
);
insert into public.wtf_hour_plan (id) values (1) on conflict (id) do nothing;
alter table public.wtf_hour_plan enable row level security;
revoke all on public.wtf_hour_plan from public, anon, authenticated;
create or replace function public.wtf_hour_at(p_now timestamptz default now())      -- the one going on, or the next one
returns table (a timestamptz, b timestamptz) language sql stable security definer set search_path = public as $$
  select x.a, x.a + make_interval(mins => x.mins) from (
    select ((p_now at time zone 'Asia/Kolkata')::date + n + h.at) at time zone 'Asia/Kolkata' as a, h.mins, h.days
      from public.wtf_hour_plan h cross join generate_series(-1, 8) n where h.live) x
   where extract(dow from x.a at time zone 'Asia/Kolkata')::int = any (x.days) and x.a + make_interval(mins => x.mins) > p_now
   order by x.a limit 1
$$;
-- Who is coming, and what everyone lands together while it lasts. a: the start of that hour.
alter table public.wtf_hour_plan add column if not exists steps int[] not null default '{100,300,600}';     -- how many catches together light each row of lanterns
alter table public.wtf_hour_plan add column if not exists gifts int[] not null default '{200,400,800}';     -- ocean points for each row, for everyone with 5 catches or more
create table if not exists public.wtf_hour_log (
  a        timestamptz not null,
  username text not null references public.players(username) on delete cascade,
  coming   boolean not null default false,
  said     timestamptz not null default now(),
  n        int not null default 0,
  pts      bigint not null default 0,
  paid     int not null default 0,
  primary key (a, username)
);
alter table public.wtf_hour_log enable row level security;
revoke all on public.wtf_hour_log from public, anon, authenticated;
create or replace function public.wtf_hour_sum(p_a timestamptz, p_username text)     -- one hour in numbers (internal helper)
returns jsonb language sql stable security definer set search_path = public as $$
  select jsonb_build_object('total', coalesce(sum(l.n), 0), 'people', count(*) filter (where l.n > 0),
    'coming', count(*) filter (where l.coming),
    'names', coalesce((select jsonb_agg(q.display_name order by q.said) from (select p.display_name, h.said from public.wtf_hour_log h join public.players p using (username)
              where h.a = p_a and h.coming and h.username is distinct from p_username order by h.said limit 3) q), '[]'::jsonb),
    'me', coalesce(bool_or(l.coming) filter (where l.username = p_username), false),
    'mine', coalesce(sum(l.n) filter (where l.username = p_username), 0), 'pts', coalesce(sum(l.pts) filter (where l.username = p_username), 0),
    'paid', coalesce(sum(l.paid) filter (where l.username = p_username), 0),
    'top', (select jsonb_build_array(p.display_name, h.n) from public.wtf_hour_log h join public.players p using (username) where h.a = p_a and h.n > 0 order by h.n desc, h.said limit 1),
    'steps', (select to_jsonb(steps) from public.wtf_hour_plan), 'gifts', (select to_jsonb(gifts) from public.wtf_hour_plan))
  from public.wtf_hour_log l where l.a = p_a
$$;
drop function if exists public.wtf_hour();
create or replace function public.wtf_hour(p_username text default null, p_hash text default null)
returns jsonb language plpgsql stable security definer set search_path = public as $$
declare u text; h record; last_a timestamptz; o jsonb;
begin
  select username into u from public.players where username = lower(p_username) and hash = p_hash;
  select * into h from public.wtf_hour_at();
  if not found then return jsonb_build_object('ok', false); end if;
  o := jsonb_build_object('ok', true, 'now', extract(epoch from now()), 'a', extract(epoch from h.a), 'b', extract(epoch from h.b)) || jsonb_build_object('all', public.wtf_hour_sum(h.a, u));
  if u is not null then                                    -- the last one this player fished in, for two days
    select max(l.a) into last_a from public.wtf_hour_log l where l.username = u and l.n > 0 and l.a < h.a and l.a > now() - interval '2 days';
    if last_a is not null then o := o || jsonb_build_object('last', public.wtf_hour_sum(last_a, u) || jsonb_build_object('a', extract(epoch from last_a))); end if;
  end if;
  return o;
end $$;
create or replace function public.wtf_hour_go(p_username text, p_hash text, p_on boolean default true)      -- I'm coming
returns jsonb language plpgsql security definer set search_path = public as $$
declare u text := lower(p_username); h record;
begin
  if not exists (select 1 from public.players where username = u and hash = p_hash) then return jsonb_build_object('ok', false, 'why', 'login'); end if;
  select * into h from public.wtf_hour_at();
  if not found then return jsonb_build_object('ok', false); end if;
  insert into public.wtf_hour_log (a, username, coming) values (h.a, u, coalesce(p_on, true))
  on conflict (a, username) do update set coming = excluded.coming, said = case when excluded.coming and not public.wtf_hour_log.coming then now() else public.wtf_hour_log.said end;
  return public.wtf_hour(p_username, p_hash);
end $$;
create or replace function public.wtf_hour_gift(p_username text, p_hash text)      -- points for the lanterns lit in an hour this player took part in, once each
returns jsonb language plpgsql security definer set search_path = public as $$
declare u text := lower(p_username); l record; pl public.wtf_hour_plan; total bigint; lit int; won bigint := 0;
begin
  if not exists (select 1 from public.players where username = u and hash = p_hash) then return jsonb_build_object('ok', false, 'why', 'login'); end if;
  select * into pl from public.wtf_hour_plan limit 1;
  for l in select * from public.wtf_hour_log where username = u and n >= 5 and a > now() - interval '3 days' for update loop
    select sum(n) into total from public.wtf_hour_log where a = l.a;
    select count(*) into lit from unnest(pl.steps) x where x <= total;
    if lit > l.paid then
      won := won + (select coalesce(sum(pl.gifts[i]), 0) from generate_series(l.paid + 1, lit) i);
      update public.wtf_hour_log set paid = lit where a = l.a and username = u;
    end if;
  end loop;
  if won > 0 then update public.wtf_stats set ocean = ocean + won where username = u; end if;
  return public.wtf_view(u) || jsonb_build_object('won', won);
end $$;
revoke all on function public.wtf_hour_at(timestamptz), public.wtf_hour_sum(timestamptz,text), public.wtf_hour(text,text), public.wtf_hour_go(text,text,boolean), public.wtf_hour_gift(text,text) from public, anon, authenticated;
grant execute on function public.wtf_hour(text,text), public.wtf_hour_go(text,text,boolean), public.wtf_hour_gift(text,text) to anon;

-- Festival mornings: a row here goes to phones with Game news on, at 7:30 am where each player lives. The row for tomorrow is put in
-- the evening before, and finished ones are taken out, together with greeting.js in the game. It doesn't use up the one message a day.
create table if not exists public.wtf_fest (
  day   date primary key,
  title text not null check (length(title) between 3 and 60),
  body  text not null check (length(body) between 3 and 180)
);
alter table public.wtf_fest enable row level security;
revoke all on public.wtf_fest from public, anon, authenticated, service_role;
alter table public.wtf_push add column if not exists last_fest date;

-- Who should get what at this moment.
create or replace function public.wtf_push_due(p_now timestamptz default now())
returns table (endpoint text, post bigint, here date, title text, body text)
language sql stable security definer set search_path = public as $$
  with t as (select (p_now at time zone 'Asia/Kolkata')::date as day),
  o as (select t.day, (public.wtf_order_of(t.day) ->> 'k')::int + 1 as k from t),
  w as (select o.day, (array['5 catches worth 30 or more', '12 catches in a row, none of them minus', 'let 5 bad ones go', '2 catches worth 50 or more',
      '2 things worth nothing', '6 different kinds worth points', '400 points of good fish', 'get eaten. For science'])[o.k] as what, (array[5, 12, 5, 2, 2, 6, 400, 1])[o.k] as m from o),
  p as (select x.*, (p_now at time zone x.tz)::date as d, (p_now at time zone x.tz)::time as h from public.wtf_push x),
  mine as (                                             -- a test, sent to one player straight away
    select distinct on (p.endpoint) p.endpoint, n.id, p.d, n.title, n.body from p join public.wtf_posts n on n.only_user = p.username
     where n.id > p.last_post and n.at > p_now - interval '1 hour' order by p.endpoint, n.id desc),
  news as (
    select distinct on (p.endpoint) p.endpoint, n.id, p.d, n.title, n.body from p join public.wtf_posts n on n.only_user is null
     where p.news and n.id > p.last_post and n.at > p.made and n.at > p_now - interval '3 days'
       and p.h >= '10:00' and p.h < '20:00' and p.last_day is distinct from p.d order by p.endpoint, n.id desc),
  fest as (
    select p.endpoint, (-1)::bigint, p.d, f.title, f.body from p join public.wtf_fest f on f.day = p.d
     where p.news and p.h >= '07:30' and p.h < '10:00' and p.last_fest is distinct from p.d
       and p.endpoint not in (select mine.endpoint from mine)),
  hr as (select h.a, h.b from public.wtf_hour_at(p_now) h),
  hour_ as (                                            -- the ocean hour, from half an hour before; it goes to phones with Game news on
    select p.endpoint, 0::bigint as id, p.d,
      case when p_now < hr.a then 'Ocean hour starts at ' || to_char(hr.a at time zone p.tz, 'FMHH12:MI am') else 'Ocean hour is on!' end,
      'Everyone fishes together, and rare visitors come closer.'
      from p join public.wtf_stats s using (username) cross join hr
     where (p.news or exists (select 1 from public.wtf_hour_log l where l.a = hr.a and l.username = p.username and l.coming)) and p_now >= hr.a - interval '30 minutes' and p_now < hr.b - interval '20 minutes'
       and p.h >= '09:00' and p.h < '22:30' and p.last_day is distinct from p.d and s.seen < p_now - interval '3 minutes'),
  daily as (
    select p.endpoint, null::bigint, p.d,
      case when g.n >= w.m then 'Your order is done!' when g.n > 0 then 'Order: ' || g.n || ' of ' || w.m || ' done' else 'The otter is waiting for his order' end,
      case when g.n >= w.m then 'Your gift is waiting in the shop. Come and collect it.' else 'Today: ' || w.what || '. ' || 'A gift is on the counter.' end
      from p join public.wtf_stats s using (username) cross join w
      cross join lateral (select case when s.order_prog ->> 'day' = w.day::text then coalesce((s.order_prog ->> 'n')::int, 0) else 0 end as n) g
     where p.daily and p.h >= '19:00' and p.h < '21:00' and p.last_day is distinct from p.d
       and (s.order_day is null or s.order_day < w.day) and s.seen < p_now - interval '20 minutes'
       and (p.ignored < 3 or s.seen > p.last_at)
       -- still one message a day: if the ocean hour is close, that message goes instead
       and not (p.news and exists (select 1 from hr where hr.b > p_now and hr.a < p_now + interval '3 hours')))
  select * from mine union all select * from fest
  union all select * from news where news.endpoint not in (select mine.endpoint from mine) and news.endpoint not in (select fest.endpoint from fest)
  union all select * from hour_ where hour_.endpoint not in (select mine.endpoint from mine) and hour_.endpoint not in (select news.endpoint from news) and hour_.endpoint not in (select fest.endpoint from fest)
  union all select * from daily where daily.endpoint not in (select mine.endpoint from mine) and daily.endpoint not in (select news.endpoint from news) and daily.endpoint not in (select fest.endpoint from fest)
$$;

-- For the sender only: it proves itself with the key above, collects a batch, and reports addresses that no longer exist.
create or replace function public.wtf_push_work(p_key text, p_do text, p_a text default null, p_b text default null)
returns jsonb language plpgsql security definer set search_path = public as $$
declare c public.wtf_push_conf; out jsonb;
begin
  select * into c from public.wtf_push_conf for update;
  if p_key is null or c.key is distinct from p_key then return jsonb_build_object('ok', false); end if;
  if p_do = 'start' then return jsonb_build_object('ok', true, 'pub', c.pub, 'priv', c.priv); end if;
  if p_do = 'keys' then
    update public.wtf_push_conf set pub = p_a, priv = p_b where pub is null returning * into c;
    select * into c from public.wtf_push_conf;
    return jsonb_build_object('ok', true, 'pub', c.pub, 'priv', c.priv);
  end if;
  if p_do = 'gone' then
    delete from public.wtf_push where endpoint in (select jsonb_array_elements_text(p_a::jsonb));
    return jsonb_build_object('ok', true);
  end if;
  with due as (select * from public.wtf_push_due() limit 200),
  sent as (
    update public.wtf_push p set last_at = now(),
      last_fest = case when due.post = -1 then due.here else p.last_fest end,
      last_day = case when due.post = -1 then p.last_day when due.post is not null and exists (select 1 from public.wtf_posts n where n.id = due.post and n.only_user is not null) then p.last_day else due.here end,
      last_post = greatest(p.last_post, coalesce(due.post, 0)),
      ignored = case when due.post is not null then p.ignored when p.last_at is null or s.seen > p.last_at then 1 else p.ignored + 1 end
      from due, public.wtf_stats s where p.endpoint = due.endpoint and s.username = p.username
    returning p.endpoint, p.p256dh, p.auth, due.title, due.body, due.post)
  select coalesce(jsonb_agg(jsonb_build_object('to', endpoint, 'p', p256dh, 'a', auth, 'title', title, 'body', body, 'tag', case when post is null then 'order' else 'news' end)), '[]'::jsonb) into out from sent;
  return jsonb_build_object('ok', true, 'jobs', out);
end $$;

-- Wakes the sender, but only when there is work.
create or replace function public.wtf_push_kick()
returns text language plpgsql security definer set search_path = public as $$
declare c public.wtf_push_conf;
begin
  select * into c from public.wtf_push_conf;
  if c.pub is not null and not exists (select 1 from public.wtf_push_due()) then return 'nothing to send'; end if;
  execute 'select net.http_post(url := $1, body := ''{}''::jsonb, headers := $2, timeout_milliseconds := 60000)'
    using c.url, jsonb_build_object('Content-Type', 'application/json', 'x-wtf-key', c.key);
  return 'sender called';
end $$;

create or replace function public.wtf_announce(p_text text, p_to text default null, p_title text default 'What the Fish!')
returns text language plpgsql security definer set search_path = public as $$
declare t text := btrim(coalesce(p_text, '')); n int;
begin
  if length(t) not between 3 and 180 then return 'Not sent. The text must have 3 to 180 letters; this one has ' || length(t) || '.'; end if;
  select count(*) into n from public.wtf_push where case when p_to is null then news else username = lower(p_to) end;
  if n = 0 then return case when p_to is null then 'Not sent. Nobody has Game news on yet.' else 'Not sent. ' || p_to || ' has no phone with notifications on.' end; end if;
  insert into public.wtf_posts (title, body, only_user) values (p_title, t, lower(p_to));
  perform public.wtf_push_kick();
  return case when p_to is null then 'On its way to ' || n || ' phone(s), between 10 am and 8 pm where each player lives.' else 'Sent to ' || p_to || '.' end;
end $$;
revoke all on function public.wtf_push_due(timestamptz), public.wtf_push_work(text,text,text,text), public.wtf_push_kick(), public.wtf_announce(text,text,text) from public, anon, authenticated, service_role;
grant execute on function public.wtf_push_work(text,text,text,text) to service_role;

-- The timer: every half hour, so it meets the evening in every time zone.
do $$ begin
  create extension if not exists pg_net with schema extensions;
  create extension if not exists pg_cron with schema pg_catalog;
  perform cron.schedule('wtf-notify', '7,37 * * * *', 'select public.wtf_push_kick()');
  perform cron.schedule('wtf-festival', '0,30 * * * *', 'select public.wtf_push_kick()');   -- on the half hour, for 7:30 am sharp
  perform public.wtf_push_kick();
exception when others then raise notice 'The notification timer could not be set: %', sqlerrm;
end $$;

-- ---------- BRING YOUR CREW: a player with a link of their own brings friends, and both get something ----------
create table if not exists public.wtf_crew (owner text primary key references public.players(username) on delete cascade, code text not null unique, goal text not null check (goal in ('cat', 'cap')),
  pitch text not null default '', paid int not null default 0, phones text[] not null default '{}', made timestamptz not null default now());
create table if not exists public.wtf_crew_in (friend text primary key references public.players(username) on delete cascade, owner text not null references public.wtf_crew(owner) on delete cascade,
  phone text not null unique, at timestamptz not null default now(), real_at timestamptz);
create index if not exists wtf_crew_in_owner on public.wtf_crew_in (owner);
alter table public.wtf_crew enable row level security; alter table public.wtf_crew_in enable row level security;
revoke all on public.wtf_crew, public.wtf_crew_in from public, anon;

-- who counts: joined with the link, 30 catches, and a catch on a later day. One friend brings royal bait, three bring the big gift.
create or replace function public.wtf_crew_settle(p_owner text) returns void language plpgsql security definer set search_path to 'public' as $$
declare c public.wtf_crew; f record; n int;
begin
  select * into c from public.wtf_crew where owner = p_owner for update;
  if not found then return; end if;
  for f in select i.friend from public.wtf_crew_in i join public.wtf_stats s on s.username = i.friend
     where i.owner = p_owner and i.real_at is null and (s.seen at time zone 'Asia/Kolkata')::date > (i.at at time zone 'Asia/Kolkata')::date
       and (select coalesce(sum(value::int), 0) from jsonb_each_text(coalesce(s.catches, '{}'::jsonb))) >= 30 loop
    update public.wtf_crew_in set real_at = now() where friend = f.friend;
    update public.wtf_stats set bag = jsonb_set(bag, '{broy}', to_jsonb(least(999, coalesce((bag ->> 'broy')::int, 0) + 50))) where username = f.friend;
  end loop;
  select count(*) into n from public.wtf_crew_in where owner = p_owner and real_at is not null;
  if n >= 1 and c.paid < 1 then
    update public.wtf_stats set bag = jsonb_set(bag, '{broy}', to_jsonb(least(999, coalesce((bag ->> 'broy')::int, 0) + 50))) where username = p_owner;
    update public.wtf_crew set paid = 1 where owner = p_owner;
  end if;
  if n >= 3 and c.paid < 2 then
    if c.goal = 'cat' then insert into public.wtf_gifts (username) values (p_owner) on conflict (username) do update set claimed = null;
    else update public.wtf_stats set wardrobe = (select coalesce(jsonb_agg(distinct x), '[]'::jsonb) from jsonb_array_elements(coalesce(wardrobe, '[]'::jsonb) || '["fit_captain", "hat_captain"]'::jsonb) x) where username = p_owner; end if;
    update public.wtf_crew set paid = 2 where owner = p_owner;
  end if;
  if n >= 3 and c.paid < 2 or n >= 1 and c.paid < 1 then
    begin perform public.wtf_announce(case when n >= 3 then 'Three friends are in. Your gift is waiting in the game!' else 'Your first friend is in! Royal masala is in your bag. ' || n || ' of 3.' end, p_owner, 'Your crew is growing');
    exception when others then null; end;
  end if;
end $$;

create or replace function public.wtf_crew_me(p_username text, p_hash text, p_phone text default '') returns jsonb language plpgsql security definer set search_path to 'public' as $$
declare u text := lower(p_username); c public.wtf_crew; i public.wtf_crew_in; r jsonb := jsonb_build_object('ok', true);
begin
  if not exists (select 1 from public.players where username = u and hash = p_hash) then return jsonb_build_object('ok', false, 'why', 'login'); end if;
  select * into i from public.wtf_crew_in where friend = u;
  if found then
    if i.real_at is null then perform public.wtf_crew_settle(i.owner); select * into i from public.wtf_crew_in where friend = u; end if;
    r := r || jsonb_build_object('from', (select display_name from public.players where username = i.owner), 'real', i.real_at is not null);
  end if;
  select * into c from public.wtf_crew where owner = u;
  if found then
    if p_phone ~ '^[0-9a-f]{16}$' and not c.phones @> array[p_phone] and coalesce(array_length(c.phones, 1), 0) < 8 then update public.wtf_crew set phones = phones || p_phone where owner = u; end if;
    perform public.wtf_crew_settle(u); select * into c from public.wtf_crew where owner = u;
    r := r || jsonb_build_object('mine', jsonb_build_object('code', c.code, 'goal', c.goal, 'pitch', c.pitch, 'paid', c.paid,
      'n', (select count(*) from public.wtf_crew_in x where x.owner = u and x.real_at is not null), 'way', (select count(*) from public.wtf_crew_in x where x.owner = u and x.real_at is null)));
  end if;
  return r;
end $$;

-- who sent this link? Only the name that other players see anyway.
create or replace function public.wtf_crew_from(p_code text) returns jsonb language sql stable security definer set search_path to 'public' as $$
  select coalesce((select jsonb_build_object('ok', true, 'name', p.display_name) from public.wtf_crew c join public.players p on p.username = c.owner where c.code = lower(p_code)), '{"ok":false}'::jsonb) $$;

create or replace function public.wtf_crew_join(p_username text, p_hash text, p_code text, p_phone text) returns jsonb language plpgsql security definer set search_path to 'public' as $$
declare u text := lower(p_username); c public.wtf_crew; s public.wtf_stats;
begin
  if not exists (select 1 from public.players where username = u and hash = p_hash) then return jsonb_build_object('ok', false, 'why', 'login'); end if;
  select * into c from public.wtf_crew where code = lower(p_code) for update;
  if not found or coalesce(p_phone, '') !~ '^[0-9a-f]{16}$' then return jsonb_build_object('ok', false, 'why', 'bad'); end if;
  if exists (select 1 from public.wtf_crew_in where friend = u) then return jsonb_build_object('ok', false, 'why', 'in'); end if;
  select * into s from public.wtf_stats where username = u;
  if c.owner = u or exists (select 1 from public.wtf_crew where owner = u) or found and (s.created_at < now() - interval '2 days'
     or (select coalesce(sum(value::int), 0) from jsonb_each_text(coalesce(s.catches, '{}'::jsonb))) >= 30) then return jsonb_build_object('ok', false, 'why', 'old'); end if;
  if c.phones @> array[p_phone] or exists (select 1 from public.wtf_crew_in where phone = p_phone) then return jsonb_build_object('ok', false, 'why', 'phone'); end if;
  if (select count(*) from public.wtf_crew_in where owner = c.owner) >= 10 then return jsonb_build_object('ok', false, 'why', 'full'); end if;
  insert into public.wtf_crew_in (friend, owner, phone) values (u, c.owner, p_phone);
  return jsonb_build_object('ok', true, 'name', (select display_name from public.players where username = c.owner));
end $$;
revoke all on function public.wtf_crew_settle(text), public.wtf_crew_me(text, text, text), public.wtf_crew_from(text), public.wtf_crew_join(text, text, text, text) from public, anon, authenticated;
grant execute on function public.wtf_crew_me(text, text, text), public.wtf_crew_from(text), public.wtf_crew_join(text, text, text, text) to anon, service_role;

alter table public.wtf_crew add column if not exists need int not null default 3;
alter table public.wtf_crew drop constraint if exists wtf_crew_goal_check;
alter table public.wtf_crew add constraint wtf_crew_goal_check check (goal in ('cat', 'cap', 'rod', 'shark'));
-- who counts: joined with the link, 30 catches, and a catch on a later day. Offers for one friend (rod, shark) give the gift at once;
-- offers for three bring royal bait for the first friend and the big gift for the third.
create or replace function public.wtf_crew_settle(p_owner text) returns void language plpgsql security definer set search_path to 'public' as $$
declare c public.wtf_crew; f record; n int; was int; g jsonb; k text;
begin
  select * into c from public.wtf_crew where owner = p_owner for update;
  if not found then return; end if;
  was := c.paid;
  for f in select i.friend from public.wtf_crew_in i join public.wtf_stats s on s.username = i.friend
     where i.owner = p_owner and i.real_at is null and (s.seen at time zone 'Asia/Kolkata')::date > (i.at at time zone 'Asia/Kolkata')::date
       and (select coalesce(sum(value::int), 0) from jsonb_each_text(coalesce(s.catches, '{}'::jsonb))) >= 30 loop
    update public.wtf_crew_in set real_at = now() where friend = f.friend;
    update public.wtf_stats set bag = jsonb_set(bag, '{broy}', to_jsonb(least(999, coalesce((bag ->> 'broy')::int, 0) + 50))) where username = f.friend;
  end loop;
  select count(*) into n from public.wtf_crew_in where owner = p_owner and real_at is not null;
  g := case when n >= c.need and was < 2 and c.goal = 'rod' then '{"rodw": 100}' when n >= c.need and was < 2 and c.goal = 'shark' then '{"syrup": 10, "crow": 50}'
            when c.goal in ('cat', 'cap') and n >= 1 and was < 1 then '{"broy": 50}' else '{}' end;
  for k in select jsonb_object_keys(g) loop
    update public.wtf_stats set bag = jsonb_set(bag, array[k], to_jsonb(least(999, coalesce((bag ->> k)::int, 0) + (g ->> k)::int))) where username = p_owner;
  end loop;
  if n >= c.need and was < 2 then
    if c.goal = 'cat' then insert into public.wtf_gifts (username) values (p_owner) on conflict (username) do update set claimed = null;
    elsif c.goal = 'cap' then update public.wtf_stats set wardrobe = (select coalesce(jsonb_agg(distinct x), '[]'::jsonb) from jsonb_array_elements(coalesce(wardrobe, '[]'::jsonb) || '["fit_captain", "hat_captain"]'::jsonb) x) where username = p_owner; end if;
    update public.wtf_crew set paid = 2 where owner = p_owner; c.paid := 2;
  elsif n >= 1 and was < 1 then update public.wtf_crew set paid = 1 where owner = p_owner; c.paid := 1; end if;
  if c.paid > was then
    begin perform public.wtf_announce(case when c.paid = 2 and c.need = 1 then 'Your friend stayed! Your gift is waiting in the game.' when c.paid = 2 then 'Three friends are in. Your gift is waiting in the game!'
      else 'Your first friend is in! Royal masala is in your bag. ' || n || ' of 3.' end, p_owner, 'Your crew is growing');
    exception when others then null; end;
  end if;
end $$;

create or replace function public.wtf_crew_me(p_username text, p_hash text, p_phone text default '') returns jsonb language plpgsql security definer set search_path to 'public' as $$
declare u text := lower(p_username); c public.wtf_crew; i public.wtf_crew_in; r jsonb := jsonb_build_object('ok', true);
begin
  if not exists (select 1 from public.players where username = u and hash = p_hash) then return jsonb_build_object('ok', false, 'why', 'login'); end if;
  select * into i from public.wtf_crew_in where friend = u;
  if found then
    if i.real_at is null then perform public.wtf_crew_settle(i.owner); select * into i from public.wtf_crew_in where friend = u; end if;
    r := r || jsonb_build_object('from', (select display_name from public.players where username = i.owner), 'real', i.real_at is not null);
  end if;
  select * into c from public.wtf_crew where owner = u;
  if found then
    if p_phone ~ '^[0-9a-f]{16}$' and not c.phones @> array[p_phone] and coalesce(array_length(c.phones, 1), 0) < 8 then update public.wtf_crew set phones = phones || p_phone where owner = u; end if;
    perform public.wtf_crew_settle(u); select * into c from public.wtf_crew where owner = u;
    r := r || jsonb_build_object('mine', jsonb_build_object('code', c.code, 'goal', c.goal, 'pitch', c.pitch, 'need', c.need, 'paid', c.paid,
      'n', (select count(*) from public.wtf_crew_in x where x.owner = u and x.real_at is not null), 'way', (select count(*) from public.wtf_crew_in x where x.owner = u and x.real_at is null)));
  end if;
  return r;
end $$;

notify pgrst, 'reload schema';

select 'What the Fish is ready' as result, count(*) as creatures, (select count(*) from public.wtf_goods) as shop_items,
  case when to_regclass('cron.job') is null then 'timer missing' else 'timer on' end as notifications from public.wtf_species;
