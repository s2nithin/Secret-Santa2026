-- Secret Santa schema. Run this entire file in Supabase SQL Editor.
create extension if not exists pgcrypto;

create table if not exists public.events (
 id uuid primary key default gen_random_uuid(),
 name text not null check (char_length(name) between 1 and 80),
 budget numeric(10,2) not null check (budget > 0),
 currency text not null default 'INR',
 created_by uuid not null references auth.users(id) on delete cascade,
 invite_code text not null unique default upper(substr(encode(gen_random_bytes(8),'hex'),1,10)),
 status text not null default 'open' check(status in ('open','drawn')),
 draw_at date,
 created_at timestamptz not null default now()
);
create table if not exists public.participants (
 id uuid primary key default gen_random_uuid(),
 event_id uuid not null references public.events(id) on delete cascade,
 user_id uuid not null references auth.users(id) on delete cascade,
 display_name text not null check(char_length(display_name) between 1 and 60),
 wishlist text check(wishlist is null or char_length(wishlist)<=500),
 created_at timestamptz not null default now(),
 unique(event_id,user_id),
 unique(event_id,id)
);
create table if not exists public.assignments (
 id uuid primary key default gen_random_uuid(),
 event_id uuid not null references public.events(id) on delete cascade,
 giver_id uuid not null references public.participants(id) on delete cascade,
 recipient_id uuid not null references public.participants(id) on delete cascade,
 giver_user_id uuid not null references auth.users(id) on delete cascade,
 created_at timestamptz not null default now(),
 unique(event_id,giver_id),
 unique(event_id,recipient_id),
 foreign key(event_id,giver_id) references public.participants(event_id,id) on delete cascade,
 foreign key(event_id,recipient_id) references public.participants(event_id,id) on delete cascade,
 check(giver_id <> recipient_id)
);
alter table public.events enable row level security;
alter table public.participants enable row level security;
alter table public.assignments enable row level security;

-- Public invite lookup returns only non-sensitive event details, never participant data.
create or replace function public.get_event_by_invite_code(p_code text)
returns table(id uuid,name text,budget numeric,currency text,status text)
language sql security definer set search_path=public as $$
 select e.id,e.name,e.budget,e.currency,e.status from public.events e
 where e.invite_code=upper(p_code) and e.status='open' limit 1;
$$;
grant execute on function public.get_event_by_invite_code(text) to anon, authenticated;

-- Organisers manage their events; participants can read event basics only after joining.
create policy "organiser reads own events" on public.events for select to authenticated using(created_by=auth.uid() or exists(select 1 from participants p where p.event_id=id and p.user_id=auth.uid()));
create policy "organiser creates events" on public.events for insert to authenticated with check(created_by=auth.uid());
create policy "organiser updates own events" on public.events for update to authenticated using(created_by=auth.uid()) with check(created_by=auth.uid());

create policy "participants see members in joined event" on public.participants for select to authenticated using(user_id=auth.uid() or exists(select 1 from events e where e.id=event_id and e.created_by=auth.uid()));
create policy "users join open event" on public.participants for insert to authenticated with check(user_id=auth.uid() and exists(select 1 from events e where e.id=event_id and e.status='open'));
create policy "users update own profile" on public.participants for update to authenticated using(user_id=auth.uid()) with check(user_id=auth.uid());

-- A participant can read only the assignment they give; organiser gets no assignment-pair read access.
create policy "giver reads own assignment" on public.assignments for select to authenticated using(giver_user_id=auth.uid());

-- Security-definer function performs matching atomically and prevents self-matches.
create or replace function public.run_secret_santa_draw(p_event_id uuid)
returns void language plpgsql security definer set search_path=public as $$
declare
 v_event events%rowtype;
 v_count integer;
 v_ids uuid[];
 v_shuffled uuid[];
 i integer;
 j integer;
 tmp uuid;
begin
 select * into v_event from events where id=p_event_id for update;
 if not found or v_event.created_by <> auth.uid() then raise exception 'Only the event organiser can run this draw'; end if;
 if v_event.status <> 'open' then raise exception 'This event has already been drawn'; end if;
 select count(*) into v_count from participants where event_id=p_event_id;
 if v_count < 3 then raise exception 'At least three participants are required'; end if;
 select array_agg(id order by created_at,id) into v_ids from participants where event_id=p_event_id;
 v_shuffled := v_ids;
 -- Random cyclic rotation guarantees no self assignment and one-to-one recipients.
 -- Randomly shuffle first, then rotate by a non-zero offset.
 for i in reverse v_count..2 loop
   j:=floor(random()*i)::integer + 1;
   tmp:=v_shuffled[i];v_shuffled[i]:=v_shuffled[j];v_shuffled[j]:=tmp;
 end loop;
 i:=floor(random()*(v_count-1))::integer+1;
 for j in 1..v_count loop
   insert into assignments(event_id,giver_id,recipient_id,giver_user_id)
   select p_event_id,v_shuffled[j],v_shuffled[((j-1+i) % v_count)+1],p.user_id
   from participants p where p.id=v_shuffled[j] and p.event_id=p_event_id;
 end loop;
 update events set status='drawn' where id=p_event_id;
end; $$;
revoke all on function public.run_secret_santa_draw(uuid) from public;
grant execute on function public.run_secret_santa_draw(uuid) to authenticated;

-- Assignment rows can only be created by the trusted draw function.
revoke insert,update,delete on public.assignments from authenticated;
