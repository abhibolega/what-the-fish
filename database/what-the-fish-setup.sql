-- What the Fish: saved stats and the ocean leaderboard.
-- Run this in Supabase > SQL Editor, in the SAME project as Straight to the Pavilion.
-- It reuses that game's players table, so one username works in both games.
-- It never changes the cricket game's data. It is safe to run again later.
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
  ('Tilapia', 5, true, false),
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
  ('Crocodile', 0, true, false),
  ('Octopus', 0, false, true),
  ('Shark', 0, false, true),
  ('Whale', 200, true, true)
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

-- What the game shows a player about themselves (internal helper).
create or replace function public.wtf_view(p_username text)
returns jsonb language sql stable security definer set search_path = public as $$
  select jsonb_build_object('ok', true, 'name', p.display_name, 'ocean', s.ocean, 'pond', s.pond, 'best', s.best,
           'games', s.games, 'parties', s.parties, 'wins', s.wins, 'catches', s.catches, 'batch', s.last_batch)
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

-- Record a batch of catches, for example {"Hilsa": 1, "Red crab": 2}, and maybe a finished pond game.
create or replace function public.wtf_log(p_username text, p_hash text, p_batch text, p_world text,
  p_catches jsonb, p_game jsonb default null)
returns jsonb language plpgsql security definer set search_path = public as $$
declare
  u text := lower(p_username); s public.wtf_stats; k text; v jsonb; n int; pts int;
  total int := 0; whales int := 0; gained bigint := 0; c jsonb; secs numeric; t numeric; w numeric; sc int;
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

  update public.wtf_stats set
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

revoke all on function public.wtf_view(text), public.wtf_me(text,text,int),
  public.wtf_log(text,text,text,text,jsonb,jsonb), public.wtf_top(boolean) from public, anon, authenticated;
grant execute on function public.wtf_me(text,text,int),
  public.wtf_log(text,text,text,text,jsonb,jsonb), public.wtf_top(boolean) to anon;

select 'What the Fish is ready' as result, count(*) as creatures from public.wtf_species;
