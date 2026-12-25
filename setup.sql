begin;
create table public.tn_notes (
 owner uuid not null references auth.users(id) on delete cascade,
 id uuid not null, rev uuid not null, payload jsonb not null,
 primary key(owner,id)
);
alter table public.tn_notes enable row level security;
revoke all on public.tn_notes from public, anon, authenticated;
grant select,insert,update on public.tn_notes to authenticated;
create policy own_notes on public.tn_notes for all to authenticated
using ((select auth.uid())=owner) with check ((select auth.uid())=owner);
commit;
