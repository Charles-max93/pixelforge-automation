-- PixelForge Automation starter database
-- Run this in Supabase Dashboard > SQL Editor.
create extension if not exists pgcrypto;

create table if not exists public.leads (
  id uuid primary key default gen_random_uuid(),
  owner_id uuid not null references auth.users(id) on delete cascade,
  business_name text not null,
  town text,
  province text,
  industry text,
  phone text,
  website text,
  website_status text default 'Not checked',
  source_url text,
  reason text,
  status text not null default 'New',
  consent_status text not null default 'Not recorded',
  notes text,
  created_at timestamptz not null default now(),
  updated_at timestamptz not null default now()
);

create table if not exists public.consents (
  id uuid primary key default gen_random_uuid(),
  owner_id uuid not null references auth.users(id) on delete cascade,
  lead_id uuid not null references public.leads(id) on delete cascade,
  method text not null,
  wording text not null,
  consented_at timestamptz not null,
  status text not null check (status in ('Granted','Withdrawn')),
  evidence_url text,
  created_at timestamptz not null default now()
);

create table if not exists public.message_log (
  id uuid primary key default gen_random_uuid(),
  owner_id uuid not null references auth.users(id) on delete cascade,
  lead_id uuid not null references public.leads(id) on delete cascade,
  channel text not null default 'WhatsApp',
  template_name text,
  body text not null,
  status text not null default 'Draft',
  provider_message_id text,
  created_at timestamptz not null default now()
);

create table if not exists public.suppression_list (
  id uuid primary key default gen_random_uuid(),
  owner_id uuid not null references auth.users(id) on delete cascade,
  phone text not null,
  reason text not null default 'Opted out',
  created_at timestamptz not null default now(),
  unique(owner_id, phone)
);

alter table public.leads enable row level security;
alter table public.consents enable row level security;
alter table public.message_log enable row level security;
alter table public.suppression_list enable row level security;

create policy "owners manage their leads" on public.leads
  for all using (auth.uid() = owner_id) with check (auth.uid() = owner_id);
create policy "owners manage their consent records" on public.consents
  for all using (auth.uid() = owner_id) with check (auth.uid() = owner_id);
create policy "owners manage their message logs" on public.message_log
  for all using (auth.uid() = owner_id) with check (auth.uid() = owner_id);
create policy "owners manage their suppression list" on public.suppression_list
  for all using (auth.uid() = owner_id) with check (auth.uid() = owner_id);

create index if not exists leads_owner_created_idx on public.leads(owner_id, created_at desc);
create index if not exists consents_owner_lead_idx on public.consents(owner_id, lead_id);
create index if not exists message_log_owner_created_idx on public.message_log(owner_id, created_at desc);
