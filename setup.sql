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

begin;
create schema if not exists tn_private;
create sequence tn_private.changes;
alter table public.tn_notes add column change_no bigint;
update public.tn_notes set change_no=nextval('tn_private.changes') where change_no is null;
alter table public.tn_notes alter column change_no set not null;
create unique index tn_owner_changes on public.tn_notes(owner,change_no);
create function tn_private.stamp() returns trigger language plpgsql security definer set search_path='' as $$
begin
 if tg_op='UPDATE' and (new.id<>old.id or new.owner<>old.owner or new.rev=old.rev) then raise exception 'Invalid revision'; end if;
 if not coalesce(jsonb_typeof(new.payload->'title')='string' and jsonb_typeof(new.payload->'body')='string' and jsonb_typeof(new.payload->'folder')='string' and jsonb_typeof(new.payload->'time')='number',false) then raise exception 'Invalid note'; end if;
 perform pg_advisory_xact_lock(hashtextextended(new.owner::text,0));
 new.change_no:=nextval('tn_private.changes');
 return new;
end $$;
revoke all on function tn_private.stamp() from public,anon,authenticated;
create trigger tn_stamp before insert or update on public.tn_notes for each row execute function tn_private.stamp();
notify pgrst,'reload schema';
commit;
