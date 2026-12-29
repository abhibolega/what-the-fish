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
  ('Whale', 200, true, true),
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
  ('Great white shark', 0, false, true),
  ('Tiger shark', 0, false, true),
  ('Bull shark', 0, true, true),
  ('Gharial', 0, true, true)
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
  ('crow', 3000, 50)                                   -- Scarecrow
on conflict (item) do update set price = excluded.price, uses = excluded.uses;
alter table public.wtf_goods enable row level security;
revoke all on public.wtf_goods from public, anon, authenticated;
alter table public.wtf_stats add column if not exists bag jsonb not null default '{}'::jsonb;   -- what is left of each item
alter table public.wtf_stats add column if not exists spent bigint not null default 0;          -- points ever spent
alter table public.wtf_stats add column if not exists order_day date;                           -- the last daily order collected
alter table public.wtf_stats add column if not exists last_buy text;                            -- so a retry never pays twice

-- What the game shows a player about themselves (internal helper).
create or replace function public.wtf_view(p_username text)
returns jsonb language sql stable security definer set search_path = public as $$
  select jsonb_build_object('ok', true, 'name', p.display_name, 'ocean', s.ocean, 'pond', s.pond, 'best', s.best,
           'games', s.games, 'parties', s.parties, 'wins', s.wins, 'catches', s.catches, 'batch', s.last_batch, 'look', s.look, 'gharials', s.gharials, 'bag', s.bag, 'spent', s.spent, 'order_day', s.order_day)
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
  if k is not null and k !~ '^[mf][0-9]{6}[0-9a-f]{30}$' then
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

-- Record a batch of catches, for example {"Hilsa": 1, "Red crab": 2}, and maybe a finished pond game.
-- p_used says which shop items helped, for example {"mitt": {"Red crab": 1}, "syrup": 1, "crow": 3}. Nothing counts
-- unless the player owns it and the batch really holds such a catch.
drop function if exists public.wtf_log(text,text,text,text,jsonb,jsonb);
create or replace function public.wtf_log(p_username text, p_hash text, p_batch text, p_world text,
  p_catches jsonb, p_game jsonb default null, p_used jsonb default null)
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
    if k = 'Whale' then whales := n; end if;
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

  b := s.bag;
  if jsonb_typeof(p_used) = 'object' then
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
    end if;
    left_n := coalesce((b ->> 'crow')::int, 0);         -- the scarecrow lasts a number of catches
    if left_n > 0 and coalesce(p_used ->> 'crow', '') ~ '^[0-9]{1,2}$' then
      b := jsonb_set(b, '{crow}', to_jsonb(left_n - least(left_n, (p_used ->> 'crow')::int, total)));
    end if;
  end if;

  update public.wtf_stats set
    bag = b,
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
  return public.wtf_view(u);
end $$;

-- Buy one item. The points leave the All time tally and the item goes into the player's bag, together or not at all.
create or replace function public.wtf_buy(p_username text, p_hash text, p_id text, p_item text)
returns jsonb language plpgsql security definer set search_path = public as $$
declare u text := lower(p_username); s public.wtf_stats; o public.wtf_goods; have int;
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
  select coalesce(jsonb_object_agg(item, jsonb_build_object('price', price, 'uses', uses)), '{}'::jsonb) from public.wtf_goods
$$;
revoke all on function public.wtf_shop() from public, anon, authenticated;
grant execute on function public.wtf_shop() to anon;

-- The shopkeeper's order of the day, the same for everyone, changing at midnight in India. The phone counts the progress;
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
      where not coalesce(p_week, false) and s.ocean > 0 order by s.ocean desc limit 50)
    union all
    (select p.display_name, w.points from public.wtf_weeks w join public.players p using (username)
      where coalesce(p_week, false) and w.week = date_trunc('week', now() at time zone 'utc')::date and w.points > 0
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
    select s.username, s.ocean as points from public.wtf_stats s where not coalesce(p_week, false) and s.ocean > 0
    union all
    select w.username, w.points from public.wtf_weeks w where coalesce(p_week, false) and w.week = wk and w.points > 0
  ), k as (
    select b.*, rank() over (order by b.points desc) as pos, row_number() over (order by b.points desc, b.username) as n from b
  ), m as (select k.pos, k.points, k.n from k where k.username = u
  ), x as (
    select k.n, k.n <= case when m.n > 24 then 19 else 20 end as top,
           jsonb_build_object('pos', k.pos, 'n', k.n, 'name', p.display_name, 'points', k.points, 'me', coalesce(k.username = u, false), 'look', st.look) as line
    from k left join m on true join public.players p using (username) left join public.wtf_stats st using (username)
    where k.n <= 20 or (m.n > 20 and k.n between m.n - 3 and m.n + 3)
  )
  select jsonb_build_object(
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
  public.wtf_log(text,text,text,text,jsonb,jsonb,jsonb), public.wtf_top(boolean) from public, anon, authenticated;
grant execute on function public.wtf_me(text,text,int),
  public.wtf_log(text,text,text,text,jsonb,jsonb,jsonb), public.wtf_top(boolean) to anon;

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

notify pgrst, 'reload schema';

select 'What the Fish is ready' as result, count(*) as creatures, (select count(*) from public.wtf_goods) as shop_items from public.wtf_species;
