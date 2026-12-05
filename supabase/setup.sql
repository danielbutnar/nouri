-- Nouri cloud sync: run once in Supabase → SQL Editor → New query → Run.
-- Stores one encrypted blob per user. The server never sees the passphrase or the plain data.

create table if not exists public.vaults (
  user_id    uuid primary key references auth.users(id) on delete cascade,
  salt       text not null,
  iv         text not null,
  data       text not null check (length(data) < 2000000),
  updated_at timestamptz not null default now()
);

alter table public.vaults enable row level security;

grant select, insert, update, delete on public.vaults to authenticated;
revoke all on public.vaults from anon;

drop policy if exists "read own vault"   on public.vaults;
drop policy if exists "insert own vault" on public.vaults;
drop policy if exists "update own vault" on public.vaults;
drop policy if exists "delete own vault" on public.vaults;

create policy "read own vault"   on public.vaults for select to authenticated using ((select auth.uid()) = user_id);
create policy "insert own vault" on public.vaults for insert to authenticated with check ((select auth.uid()) = user_id);
create policy "update own vault" on public.vaults for update to authenticated using ((select auth.uid()) = user_id) with check ((select auth.uid()) = user_id);
create policy "delete own vault" on public.vaults for delete to authenticated using ((select auth.uid()) = user_id);

-- "Delete account" button: removes the user's login; the vault row goes with it (on delete cascade).
create or replace function public.delete_me()
returns void
language sql
security definer
set search_path = ''
as $$
  delete from auth.users where id = (select auth.uid());
$$;

revoke all on function public.delete_me() from public, anon;
grant execute on function public.delete_me() to authenticated;
