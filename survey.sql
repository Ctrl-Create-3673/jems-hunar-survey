-- Hunar Club survey 2026–27. Lives in the Sports Meet Supabase project and reads
-- student names and classes from sports.student_profiles by ITS.
-- Students never read tables directly: they call two functions that return or save
-- one student at a time. Only PTM-portal admins (public.admins) can see results.

create table if not exists public.hunar_survey (
  its_id text primary key check (its_id ~ '^[0-9]{8}$'),
  choice text not null check (choice in ('full_year', 'regular')),
  created_at timestamptz not null default now(),
  updated_at timestamptz not null default now()
);
alter table public.hunar_survey enable row level security;
revoke all on public.hunar_survey from anon, authenticated;

-- Name, class and any earlier answer for one ITS (null row when the ITS is unknown).
create or replace function public.hunar_lookup(p_its text)
returns table (full_name text, class_name text, division text, choice text)
language sql stable security definer set search_path = public, sports
as $$
  select s.full_name, s.class_name, s.division, h.choice
  from sports.student_profiles s left join public.hunar_survey h on h.its_id = s.its_id
  where s.its_id = trim(p_its) and s.is_active
  limit 1
$$;

-- Saves (or changes) one student's answer. One answer per ITS; the latest wins.
create or replace function public.hunar_submit(p_its text, p_choice text)
returns text
language plpgsql security definer set search_path = public, sports
as $$
begin
  if p_choice not in ('full_year', 'regular') then raise exception 'Invalid choice'; end if;
  if not exists (select 1 from sports.student_profiles where its_id = trim(p_its) and is_active) then
    raise exception 'ITS not found';
  end if;
  insert into public.hunar_survey (its_id, choice) values (trim(p_its), p_choice)
  on conflict (its_id) do update set choice = excluded.choice, updated_at = now();
  return 'ok';
end $$;

-- Every active student with their answer (null = not answered). Admins only.
create or replace function public.hunar_results()
returns table (its_id text, full_name text, class_name text, division text, choice text, updated_at timestamptz)
language plpgsql stable security definer set search_path = public, sports
as $$
begin
  if not public.is_admin() then raise exception 'Not authorised'; end if;
  return query
    select s.its_id, s.full_name, s.class_name, s.division, h.choice, h.updated_at
    from sports.student_profiles s left join public.hunar_survey h on h.its_id = s.its_id
    where s.is_active;
end $$;

revoke all on function public.hunar_lookup(text), public.hunar_submit(text, text), public.hunar_results() from public;
grant execute on function public.hunar_lookup(text), public.hunar_submit(text, text) to anon, authenticated;
grant execute on function public.hunar_results() to authenticated;
