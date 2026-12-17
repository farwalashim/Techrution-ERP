-- Techrution ERP: Courses + ADP (CS / IT / English) + Subjects
-- Supabase > SQL Editor > New query > purani SQL hata kar ye POORI paste karein > Run
-- Ye dobara chalane par bhi error nahi degi, aur pehli update wali SQL ki cheezein bhi shamil hain.

-- 1) Courses table
create table if not exists public.courses(
  seq bigint generated always as identity,
  id text primary key, name text not null, duration text default '',
  fee numeric default 0, days text default '', start_time text default '', end_time text default '');
alter table public.courses add column if not exists program text default 'main';
update public.courses set program='main' where program is null;

-- 2) Har ERP table mein program column (main = Institute, ads = ADP)
alter table public.erp_students   add column if not exists program text default 'main';
alter table public.erp_payments   add column if not exists program text default 'main';
alter table public.erp_expenses   add column if not exists program text default 'main';
alter table public.erp_bills      add column if not exists program text default 'main';
alter table public.erp_income     add column if not exists program text default 'main';
alter table public.erp_account_tx add column if not exists program text default 'main';
alter table public.erp_accounts   add column if not exists program text default 'main';
update public.erp_accounts set program='main' where program is null;

-- 3) Accounts ki primary key (program, name)
alter table public.erp_accounts drop constraint if exists erp_accounts_pkey;
alter table public.erp_accounts add primary key (program, name);

-- 4) ADP: students mein department aur subjects
alter table public.erp_students add column if not exists dept text default '';
alter table public.erp_students add column if not exists subjects text default '';

-- 5) ADP subjects table
create table if not exists public.erp_subjects(
  seq bigint generated always as identity,
  id text primary key, name text default '', dept text default '', program text default 'ads');

-- 6) Security: sirf logged-in user
alter table public.courses enable row level security;
alter table public.erp_subjects enable row level security;
drop policy if exists "admin access" on public.courses;
drop policy if exists "admin access" on public.erp_subjects;
create policy "admin access" on public.courses for all to authenticated using (true) with check (true);
create policy "admin access" on public.erp_subjects for all to authenticated using (true) with check (true);

-- 7) Live updates between devices (agar pehle se added ho to ignore hota hai)
do $$
begin
  begin alter publication supabase_realtime add table public.courses; exception when others then null; end;
  begin alter publication supabase_realtime add table public.erp_subjects; exception when others then null; end;
end $$;