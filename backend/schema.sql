-- ROBO LAB V5 - Supabase schema
-- Run in Supabase SQL Editor. Row Level Security is enabled on every user table.
-- No service_role key belongs in browser code.

create table if not exists public.profiles (
  id uuid primary key references auth.users(id) on delete cascade,
  display_name varchar(32) not null default '',
  created_at timestamptz not null default now(),
  updated_at timestamptz not null default now()
);

create table if not exists public.lesson_progress (
  user_id uuid not null references auth.users(id) on delete cascade,
  lesson_id integer not null check (lesson_id between 0 and 11),
  completed boolean not null default false,
  completed_at timestamptz,
  updated_at timestamptz not null default now(),
  primary key (user_id, lesson_id)
);

create table if not exists public.quiz_attempts (
  id bigint generated always as identity primary key,
  user_id uuid not null references auth.users(id) on delete cascade,
  score integer not null check (score between 0 and 5),
  max_score integer not null default 5 check (max_score = 5),
  attempted_at timestamptz not null default now()
);

create table if not exists public.saved_projects (
  user_id uuid not null references auth.users(id) on delete cascade,
  project_id text not null check (char_length(project_id) between 1 and 80),
  saved_at timestamptz not null default now(),
  primary key (user_id, project_id)
);

create table if not exists public.notifications (
  id bigint generated always as identity primary key,
  user_id uuid not null references auth.users(id) on delete cascade,
  title varchar(120) not null,
  body varchar(500) not null default '',
  created_at timestamptz not null default now(),
  read_at timestamptz
);

create index if not exists quiz_attempts_user_time_idx
  on public.quiz_attempts(user_id, attempted_at desc);
create index if not exists notifications_user_time_idx
  on public.notifications(user_id, created_at desc);

alter table public.profiles enable row level security;
alter table public.lesson_progress enable row level security;
alter table public.quiz_attempts enable row level security;
alter table public.saved_projects enable row level security;
alter table public.notifications enable row level security;

-- Explicit client grants; RLS remains the row-level security boundary.
revoke all on table public.profiles, public.lesson_progress, public.quiz_attempts, public.saved_projects, public.notifications from anon, authenticated;
grant select, insert, update, delete on table public.profiles to authenticated;
grant select, insert, update, delete on table public.lesson_progress to authenticated;
grant select, insert, delete on table public.quiz_attempts to authenticated;
grant select, insert, delete on table public.saved_projects to authenticated;
grant select, update on table public.notifications to authenticated;

-- Profiles: each signed-in user can access only their own profile.
drop policy if exists "profile_select_own" on public.profiles;
create policy "profile_select_own" on public.profiles
  for select to authenticated using ((select auth.uid()) = id);
drop policy if exists "profile_insert_own" on public.profiles;
create policy "profile_insert_own" on public.profiles
  for insert to authenticated with check ((select auth.uid()) = id);
drop policy if exists "profile_update_own" on public.profiles;
create policy "profile_update_own" on public.profiles
  for update to authenticated using ((select auth.uid()) = id)
  with check ((select auth.uid()) = id);

-- Lesson progress: user-owned rows only.
drop policy if exists "lesson_progress_select_own" on public.lesson_progress;
create policy "lesson_progress_select_own" on public.lesson_progress
  for select to authenticated using ((select auth.uid()) = user_id);
drop policy if exists "lesson_progress_insert_own" on public.lesson_progress;
create policy "lesson_progress_insert_own" on public.lesson_progress
  for insert to authenticated with check ((select auth.uid()) = user_id);
drop policy if exists "lesson_progress_update_own" on public.lesson_progress;
create policy "lesson_progress_update_own" on public.lesson_progress
  for update to authenticated using ((select auth.uid()) = user_id)
  with check ((select auth.uid()) = user_id);
drop policy if exists "lesson_progress_delete_own" on public.lesson_progress;
create policy "lesson_progress_delete_own" on public.lesson_progress
  for delete to authenticated using ((select auth.uid()) = user_id);

-- Quiz history: users can read and submit only their own attempts.
drop policy if exists "quiz_attempts_select_own" on public.quiz_attempts;
create policy "quiz_attempts_select_own" on public.quiz_attempts
  for select to authenticated using ((select auth.uid()) = user_id);
drop policy if exists "quiz_attempts_insert_own" on public.quiz_attempts;
create policy "quiz_attempts_insert_own" on public.quiz_attempts
  for insert to authenticated with check ((select auth.uid()) = user_id);
drop policy if exists "quiz_attempts_delete_own" on public.quiz_attempts;
create policy "quiz_attempts_delete_own" on public.quiz_attempts
  for delete to authenticated using ((select auth.uid()) = user_id);

-- Saved projects: user-owned rows only.
drop policy if exists "saved_projects_select_own" on public.saved_projects;
create policy "saved_projects_select_own" on public.saved_projects
  for select to authenticated using ((select auth.uid()) = user_id);
drop policy if exists "saved_projects_insert_own" on public.saved_projects;
create policy "saved_projects_insert_own" on public.saved_projects
  for insert to authenticated with check ((select auth.uid()) = user_id);
drop policy if exists "saved_projects_delete_own" on public.saved_projects;
create policy "saved_projects_delete_own" on public.saved_projects
  for delete to authenticated using ((select auth.uid()) = user_id);

-- Notifications: users can read their own and mark them read.
-- No client insert policy: notifications should be created by trusted server logic.
drop policy if exists "notifications_select_own" on public.notifications;
create policy "notifications_select_own" on public.notifications
  for select to authenticated using ((select auth.uid()) = user_id);
drop policy if exists "notifications_update_own" on public.notifications;
create policy "notifications_update_own" on public.notifications
  for update to authenticated using ((select auth.uid()) = user_id)
  with check ((select auth.uid()) = user_id);

-- Automatically create a private profile row when a new auth user is created.
create or replace function public.handle_new_robolab_user()
returns trigger
language plpgsql
security definer
set search_path = ''
as $$
begin
  insert into public.profiles (id, display_name)
  values (new.id, '')
  on conflict (id) do nothing;
  return new;
end;
$$;

revoke all on function public.handle_new_robolab_user() from public, anon, authenticated;

drop trigger if exists on_robolab_auth_user_created on auth.users;
create trigger on_robolab_auth_user_created
  after insert on auth.users
  for each row execute procedure public.handle_new_robolab_user();
