-- Memoria universal memory schema v1
create extension if not exists pgcrypto;
create table if not exists public.memory_records (
 id uuid primary key default gen_random_uuid(),
 user_id uuid not null default auth.uid() references auth.users(id) on delete cascade,
 title text not null,
 content text not null,
 kind text not null default 'fact',
 tags text[] not null default '{}',
 source_url text,
 metadata jsonb not null default '{}'::jsonb,
 created_at timestamptz not null default now(),
 updated_at timestamptz not null default now()
);
create index if not exists memory_records_user_updated on public.memory_records(user_id, updated_at desc);
create index if not exists memory_records_tags on public.memory_records using gin(tags);
alter table public.memory_records enable row level security;
drop policy if exists "owner reads own records" on public.memory_records;
create policy "owner reads own records" on public.memory_records for select to authenticated using (auth.uid()=user_id);
drop policy if exists "owner inserts own records" on public.memory_records;
create policy "owner inserts own records" on public.memory_records for insert to authenticated with check (auth.uid()=user_id);
drop policy if exists "owner updates own records" on public.memory_records;
create policy "owner updates own records" on public.memory_records for update to authenticated using (auth.uid()=user_id) with check (auth.uid()=user_id);
drop policy if exists "owner deletes own records" on public.memory_records;
create policy "owner deletes own records" on public.memory_records for delete to authenticated using (auth.uid()=user_id);
create table if not exists public.memory_shares (
 token uuid primary key default gen_random_uuid(),
 record_id uuid not null references public.memory_records(id) on delete cascade,
 user_id uuid not null default auth.uid() references auth.users(id) on delete cascade,
 created_at timestamptz not null default now(),
 revoked_at timestamptz
);
alter table public.memory_shares enable row level security;
create policy "owner manages shares" on public.memory_shares for all to authenticated using (auth.uid()=user_id) with check (auth.uid()=user_id);
create or replace function public.create_memory_share(record_id uuid)
returns uuid language plpgsql security definer set search_path=public as $$
declare t uuid;
begin
 if auth.uid() is null or not exists(select 1 from memory_records r where r.id=record_id and r.user_id=auth.uid()) then
  raise exception 'Record not found or not yours';
 end if;
 insert into memory_shares(record_id,user_id) values(record_id,auth.uid()) returning token into t;
 return t;
end; $$;
create or replace function public.read_memory_share(share_token uuid)
returns jsonb language sql stable security definer set search_path=public as $$
 select jsonb_build_object('id',r.id,'title',r.title,'content',r.content,'kind',r.kind,'tags',r.tags,'source_url',r.source_url,'metadata',r.metadata,'updated_at',r.updated_at)
 from memory_shares s join memory_records r on r.id=s.record_id
 where s.token=share_token and s.revoked_at is null limit 1;
$$;
revoke all on function public.read_memory_share(uuid) from public;
grant execute on function public.read_memory_share(uuid) to anon, authenticated;
grant execute on function public.create_memory_share(uuid) to authenticated;
