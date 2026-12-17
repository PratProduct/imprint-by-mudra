-- Imprint, by Mudra: schema, RLS and public RPCs

create table team_members (
  email text primary key check (email = lower(email))
);

create table donors (
  id bigint generated always as identity primary key,
  name text not null,
  amt numeric not null check (amt > 0),
  phone boolean not null default false,
  paid_by text,
  project text not null default 'computer',
  token text not null unique default encode(gen_random_bytes(12), 'hex'),
  created_at timestamptz not null default now()
);

create table volunteers (
  name text primary key,
  token text not null unique default encode(gen_random_bytes(12), 'hex')
);

create table sessions (
  id bigint generated always as identity primary key,
  type text not null,
  date date not null,
  kids int not null default 0,
  by_name text not null default '',
  created_at timestamptz not null default now()
);

create table settings (
  id int primary key default 1 check (id = 1),
  stage int not null default 0,
  stamps jsonb not null default '{}',
  last_read text not null default '',
  updated boolean not null default false,
  targets jsonb not null default '{}',
  imports jsonb not null default '[]'
);
insert into settings default values;

create or replace function is_team() returns boolean
language sql stable security definer set search_path = public as $$
  select exists (select 1 from team_members where email = lower(auth.jwt() ->> 'email'));
$$;

alter table team_members enable row level security;
alter table donors       enable row level security;
alter table volunteers   enable row level security;
alter table sessions     enable row level security;
alter table settings     enable row level security;

-- Team: full access. Anonymous: no direct table access at all (RPCs only).
create policy team_all on donors     for all to authenticated using (is_team()) with check (is_team());
create policy team_all on volunteers for all to authenticated using (is_team()) with check (is_team());
create policy team_all on sessions   for all to authenticated using (is_team()) with check (is_team());
create policy team_all on settings   for all to authenticated using (is_team()) with check (is_team());
-- team_members: no policies, so only the service role / SQL editor can edit it.

-- Keep volunteers in sync with sessions so each gets a share token.
create or replace function sync_volunteer() returns trigger
language plpgsql security definer set search_path = public as $$
begin
  if new.by_name <> '' then
    insert into volunteers(name) values (new.by_name) on conflict do nothing;
  end if;
  return new;
end $$;
create trigger sessions_sync_volunteer after insert on sessions
  for each row execute function sync_volunteer();

-- Public snapshot: amounts only, no donor names or tokens.
create or replace function public_snapshot() returns jsonb
language sql stable security definer set search_path = public as $$
  select jsonb_build_object(
    'donors',   coalesce((select jsonb_agg(jsonb_build_object('amt', amt) order by id) from donors where project = 'computer'), '[]'),
    'sessions', coalesce((select jsonb_agg(jsonb_build_object('type', type, 'date', date, 'kids', kids, 'by', by_name) order by date) from sessions), '[]'),
    'stage',    (select stage  from settings where id = 1),
    'stamps',   (select stamps from settings where id = 1),
    'targets',  (select targets from settings where id = 1)
  );
$$;

-- Personal pages: one row of data per unguessable token.
create or replace function donor_page(p_token text) returns jsonb
language sql stable security definer set search_path = public as $$
  select jsonb_build_object(
    'name', d.name, 'amt', d.amt, 'paidBy', d.paid_by,
    'start', coalesce((select sum(amt) from donors o where o.id < d.id and o.project = d.project), 0)
  )
  from donors d where d.token = p_token;
$$;

create or replace function volunteer_page(p_token text) returns jsonb
language sql stable security definer set search_path = public as $$
  select jsonb_build_object(
    'name', v.name,
    'sessions', coalesce((select jsonb_agg(jsonb_build_object('type', s.type, 'date', s.date, 'kids', s.kids) order by s.date desc)
                          from sessions s where s.by_name = v.name), '[]')
  )
  from volunteers v where v.token = p_token;
$$;

revoke all on function public_snapshot(), donor_page(text), volunteer_page(text) from public;
grant execute on function public_snapshot(), donor_page(text), volunteer_page(text) to anon, authenticated;
