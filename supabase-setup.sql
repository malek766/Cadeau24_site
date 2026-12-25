-- CADEAU 24 — secure Supabase setup
-- Run this whole script in Supabase > SQL Editor > New query > Run.
create table if not exists public.trees (
  id text primary key,
  owner text not null check (char_length(owner) between 1 and 32),
  created_at timestamptz not null default now()
);

create table if not exists public.gifts (
  id bigint generated always as identity primary key,
  tree_id text not null references public.trees(id) on delete cascade,
  slot integer not null check (slot between 1 and 24),
  sender text not null check (char_length(sender) between 1 and 32),
  message text not null check (char_length(message) between 1 and 500),
  created_at timestamptz not null default now(),
  unique (tree_id, slot)
);

alter table public.trees enable row level security;
alter table public.gifts enable row level security;

drop policy if exists "Anyone can view trees" on public.trees;
drop policy if exists "Anyone can create trees" on public.trees;
drop policy if exists "Anyone can view gifts" on public.gifts;
drop policy if exists "Anyone can leave gifts" on public.gifts;
drop policy if exists "Read gifts after opening" on public.gifts;

create policy "Anyone can view trees"
on public.trees for select using (true);

create policy "Anyone can create trees"
on public.trees for insert with check (
  char_length(owner) between 1 and 32
);

-- Gift messages are not readable through the API until New Year's midnight in Tunisia.
create policy "Read gifts after opening"
on public.gifts for select
using (now() >= timestamptz '2026-12-31 00:00:00+01');

-- Do not allow direct public inserts. The RPC below allocates a unique slot safely.
revoke insert on public.gifts from anon, authenticated;

create or replace function public.submit_gift(
  p_tree_id text,
  p_sender text,
  p_message text
)
returns integer
language plpgsql
security definer
set search_path = public
as $$
declare
  chosen_slot integer;
begin
  if p_sender is null or char_length(trim(p_sender)) not between 1 and 32 then
    raise exception 'Invalid sender name';
  end if;
  if p_message is null or char_length(trim(p_message)) not between 1 and 500 then
    raise exception 'Invalid message';
  end if;
  if not exists (select 1 from public.trees where id = p_tree_id) then
    raise exception 'Tree not found';
  end if;

  perform pg_advisory_xact_lock(hashtext(p_tree_id));

  select s
    into chosen_slot
    from generate_series(1,24) as s
   where not exists (
     select 1 from public.gifts g
      where g.tree_id = p_tree_id and g.slot = s
   )
   order by s
   limit 1;

  if chosen_slot is null then
    raise exception 'This tree already has 24 gifts';
  end if;

  insert into public.gifts(tree_id,slot,sender,message)
  values (p_tree_id,chosen_slot,trim(p_sender),trim(p_message));

  return chosen_slot;
end;
$$;

revoke all on function public.submit_gift(text,text,text) from public;
grant execute on function public.submit_gift(text,text,text) to anon, authenticated;
grant select, insert on public.trees to anon, authenticated;
grant select on public.gifts to anon, authenticated;
