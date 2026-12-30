create extension if not exists pgcrypto;

create table public.companies (
  id uuid primary key default gen_random_uuid(),
  name text not null,
  email text,
  phone text,
  website text,
  industry text,
  size text,
  address text,
  country text,
  state text,
  city text,
  logo_url text,
  timezone text not null default 'Asia/Kolkata',
  created_at timestamptz not null default now(),
  updated_at timestamptz not null default now()
);

create type public.membership_role as enum ('OWNER','HR_ADMIN','MANAGER','EMPLOYEE');
create table public.memberships (
  id uuid primary key default gen_random_uuid(),
  company_id uuid not null references public.companies(id) on delete cascade,
  user_id uuid not null references auth.users(id) on delete cascade,
  role public.membership_role not null,
  active boolean not null default true,
  created_at timestamptz not null default now(),
  updated_at timestamptz not null default now(),
  unique(company_id,user_id)
);

create table public.departments (
  id uuid primary key default gen_random_uuid(), company_id uuid not null references public.companies(id) on delete cascade,
  name text not null, description text, head_user_id uuid references auth.users(id),
  status text not null default 'Active' check(status in ('Active','Inactive')),
  created_at timestamptz not null default now(), updated_at timestamptz not null default now(),
  unique(company_id,name)
);

create table public.designations (
  id uuid primary key default gen_random_uuid(), company_id uuid not null references public.companies(id) on delete cascade,
  department_id uuid references public.departments(id), name text not null,
  created_at timestamptz not null default now(), updated_at timestamptz not null default now(),
  unique(company_id,name)
);

create table public.employee_profiles (
  id uuid primary key default gen_random_uuid(), company_id uuid not null references public.companies(id) on delete cascade,
  user_id uuid references auth.users(id), employee_id text,
  full_name text not null, work_email text not null, personal_email text, phone text,
  gender text, date_of_birth date, address text, profile_picture_url text,
  department_id uuid references public.departments(id), designation_id uuid references public.designations(id),
  reporting_manager_id uuid references public.employee_profiles(id),
  employment_type text not null default 'Full Time' check(employment_type in ('Full Time','Part Time','Contract','Intern','Temporary')),
  employment_status text not null default 'Active' check(employment_status in ('Active','On Leave','Inactive','Resigned','Terminated','Archived')),
  work_location text, joining_date date,
  created_at timestamptz not null default now(), updated_at timestamptz not null default now(),
  unique(company_id,work_email), unique(company_id,employee_id)
);

create table public.employee_invitations (
  id uuid primary key default gen_random_uuid(), company_id uuid not null references public.companies(id) on delete cascade,
  email text not null, full_name text, department_id uuid references public.departments(id),
  designation_id uuid references public.designations(id), role public.membership_role not null default 'EMPLOYEE',
  token_hash text not null, expires_at timestamptz not null,
  status text not null default 'Pending' check(status in ('Pending','Accepted','Revoked','Expired')),
  invited_by uuid references auth.users(id), accepted_by uuid references auth.users(id),
  created_at timestamptz not null default now(), updated_at timestamptz not null default now(),
  unique(company_id,email)
);

create table public.attendance (
  id uuid primary key default gen_random_uuid(), company_id uuid not null references public.companies(id) on delete cascade,
  employee_id uuid not null references public.employee_profiles(id), attendance_date date not null,
  check_in_at timestamptz, check_out_at timestamptz, working_minutes integer,
  status text not null default 'Present' check(status in ('Present','Absent','Half Day','Late','On Leave','Holiday')),
  notes text, created_at timestamptz not null default now(), updated_at timestamptz not null default now(),
  unique(company_id,employee_id,attendance_date),
  check(check_out_at is null or check_in_at is null or check_out_at >= check_in_at)
);

create table public.leave_types (
  id uuid primary key default gen_random_uuid(), company_id uuid not null references public.companies(id) on delete cascade,
  name text not null, annual_allowance integer not null default 0 check(annual_allowance >= 0),
  paid boolean not null default true, active boolean not null default true,
  created_at timestamptz not null default now(), updated_at timestamptz not null default now(), unique(company_id,name)
);
create table public.leave_balances (
  id uuid primary key default gen_random_uuid(), company_id uuid not null references public.companies(id) on delete cascade,
  employee_id uuid not null references public.employee_profiles(id), leave_type_id uuid not null references public.leave_types(id),
  leave_year integer not null, opening_days numeric(5,2) not null default 0, used_days numeric(5,2) not null default 0,
  created_at timestamptz not null default now(), updated_at timestamptz not null default now(),
  unique(employee_id,leave_type_id,leave_year)
);
create table public.leave_requests (
  id uuid primary key default gen_random_uuid(), company_id uuid not null references public.companies(id) on delete cascade,
  employee_id uuid not null references public.employee_profiles(id), leave_type_id uuid not null references public.leave_types(id),
  start_date date not null, end_date date not null, number_of_days numeric(5,2) not null,
  reason text, attachment_url text, status text not null default 'Pending' check(status in ('Pending','Approved','Rejected','Cancelled')),
  manager_comment text, approved_by uuid references auth.users(id), approved_at timestamptz,
  created_at timestamptz not null default now(), updated_at timestamptz not null default now(),
  check(end_date >= start_date), check(number_of_days > 0)
);
create table public.holidays (
  id uuid primary key default gen_random_uuid(), company_id uuid not null references public.companies(id) on delete cascade,
  name text not null, holiday_date date not null, description text,
  holiday_type text not null default 'Public' check(holiday_type in ('Public','Company','Optional')),
  created_at timestamptz not null default now(), updated_at timestamptz not null default now(),
  unique(company_id,holiday_date,name)
);

create table public.employee_documents (
  id uuid primary key default gen_random_uuid(), company_id uuid not null references public.companies(id) on delete cascade,
  employee_id uuid not null references public.employee_profiles(id),
  name text not null, category text not null, storage_path text not null, file_type text, file_size bigint,
  uploaded_by uuid references auth.users(id), created_at timestamptz not null default now(), updated_at timestamptz not null default now()
);
create table public.notifications (
  id uuid primary key default gen_random_uuid(), company_id uuid not null references public.companies(id) on delete cascade,
  user_id uuid not null references auth.users(id), title text not null, body text, link text, read_at timestamptz,
  created_at timestamptz not null default now()
);
create table public.audit_logs (
  id uuid primary key default gen_random_uuid(), company_id uuid not null references public.companies(id) on delete cascade,
  actor_user_id uuid references auth.users(id), action text not null, target_type text not null, target_id text,
  metadata jsonb not null default '{}'::jsonb, created_at timestamptz not null default now()
);

create table public.subscription_plans (
  id text primary key, name text not null, employee_limit integer not null, monthly_price_paise integer not null,
  features jsonb not null default '[]'::jsonb
);
insert into public.subscription_plans(id,name,employee_limit,monthly_price_paise,features) values
('STARTER','Starter',10,299900,'["employees","attendance","leave"]'),
('GROWTH','Growth',50,799900,'["starter","reports","documents"]'),
('BUSINESS','Business',200,1999900,'["growth","advanced_permissions","analytics"]');

create table public.subscriptions (
  id uuid primary key default gen_random_uuid(), company_id uuid not null references public.companies(id) on delete cascade,
  plan_id text not null references public.subscription_plans(id), status text not null default 'inactive',
  current_period_start timestamptz, current_period_end timestamptz,
  razorpay_subscription_id text, created_at timestamptz not null default now(), updated_at timestamptz not null default now(),
  unique(company_id)
);
create table public.payment_transactions (
  id uuid primary key default gen_random_uuid(), company_id uuid not null references public.companies(id) on delete cascade,
  razorpay_order_id text, razorpay_payment_id text, razorpay_signature text,
  amount_paise integer not null, currency text not null default 'INR', status text not null,
  provider_event_id text, metadata jsonb not null default '{}'::jsonb,
  created_at timestamptz not null default now(), unique(razorpay_payment_id)
);
create table public.company_settings (
  company_id uuid primary key references public.companies(id) on delete cascade,
  working_days jsonb not null default '[1,2,3,4,5]'::jsonb,
  working_hours_per_day numeric(4,2) not null default 8,
  timezone text not null default 'Asia/Kolkata',
  attendance_policy jsonb not null default '{}'::jsonb,
  leave_policy jsonb not null default '{}'::jsonb,
  created_at timestamptz not null default now(), updated_at timestamptz not null default now()
);

create or replace function public.updated_at() returns trigger language plpgsql as $$
begin new.updated_at=now(); return new; end $$;
do $$ declare r record;
begin for r in select tablename from pg_tables where schemaname='public' and tablename in
('companies','memberships','departments','designations','employee_profiles','employee_invitations','attendance','leave_types','leave_balances','leave_requests','holidays','employee_documents','subscriptions','company_settings')
loop execute format('drop trigger if exists set_updated_at on public.%I; create trigger set_updated_at before update on public.%I for each row execute function public.updated_at()',r.tablename,r.tablename); end loop; end $$;

create or replace function public.current_company_id() returns uuid language sql stable security definer set search_path=public as $$
select company_id from public.memberships where user_id=auth.uid() and active=true order by created_at limit 1
$$;
create or replace function public.has_company_role(required_role text) returns boolean language sql stable security definer set search_path=public as $$
select exists(select 1 from public.memberships where company_id=public.current_company_id() and user_id=auth.uid()
and active=true and role::text=required_role)
$$;

create or replace function public.create_company_for_owner(company_name text) returns uuid
language plpgsql security definer set search_path=public as $$
declare new_company_id uuid;
begin
  if auth.uid() is null then raise exception 'Authentication required'; end if;
  if nullif(trim(company_name),'') is null then raise exception 'Company name is required'; end if;
  insert into public.companies(name) values(trim(company_name)) returning id into new_company_id;
  insert into public.memberships(company_id,user_id,role) values(new_company_id,auth.uid(),'OWNER');
  insert into public.company_settings(company_id) values(new_company_id);
  insert into public.subscriptions(company_id,plan_id,status) values(new_company_id,'STARTER','inactive');
  insert into public.audit_logs(company_id,actor_user_id,action,target_type,target_id)
  values(new_company_id,auth.uid(),'company.created','company',new_company_id::text);
  return new_company_id;
exception when others then
  raise;
end $$;
revoke all on function public.create_company_for_owner(text) from public;
grant execute on function public.create_company_for_owner(text) to authenticated;

alter table public.companies enable row level security;
alter table public.memberships enable row level security;
alter table public.departments enable row level security;
alter table public.designations enable row level security;
alter table public.employee_profiles enable row level security;
alter table public.employee_invitations enable row level security;
alter table public.attendance enable row level security;
alter table public.leave_types enable row level security;
alter table public.leave_balances enable row level security;
alter table public.leave_requests enable row level security;
alter table public.holidays enable row level security;
alter table public.employee_documents enable row level security;
alter table public.notifications enable row level security;
alter table public.audit_logs enable row level security;
alter table public.subscriptions enable row level security;
alter table public.payment_transactions enable row level security;
alter table public.company_settings enable row level security;

-- Membership visibility and company-wide read policies
create policy "members_view_own_membership" on public.memberships for select using(user_id=auth.uid());
create policy "owner_view_company_memberships" on public.memberships for select using(company_id=public.current_company_id() and public.has_company_role('OWNER'));
create policy "owner_manage_memberships" on public.memberships for all using(company_id=public.current_company_id() and public.has_company_role('OWNER')) with check(company_id=public.current_company_id() and public.has_company_role('OWNER'));

do $$ declare t text;
begin
foreach t in array array['departments','designations','leave_types','holidays']
loop
execute format('create policy "%1$s_company_select" on public.%1$s for select using(company_id=public.current_company_id())',t);
end loop;
end $$;

-- Role-specific mutations
create policy "hr_manage_departments" on public.departments for all
  using(company_id=public.current_company_id() and (public.has_company_role('OWNER') or public.has_company_role('HR_ADMIN')))
  with check(company_id=public.current_company_id() and (public.has_company_role('OWNER') or public.has_company_role('HR_ADMIN')));
create policy "hr_manage_designations" on public.designations for all
  using(company_id=public.current_company_id() and (public.has_company_role('OWNER') or public.has_company_role('HR_ADMIN')))
  with check(company_id=public.current_company_id() and (public.has_company_role('OWNER') or public.has_company_role('HR_ADMIN')));
create policy "hr_manage_employees" on public.employee_profiles for all
  using(company_id=public.current_company_id() and (public.has_company_role('OWNER') or public.has_company_role('HR_ADMIN')))
  with check(company_id=public.current_company_id() and (public.has_company_role('OWNER') or public.has_company_role('HR_ADMIN')));
create policy "employee_view_self" on public.employee_profiles for select
  using(company_id=public.current_company_id() and user_id=auth.uid());
create policy "hr_manage_invitations" on public.employee_invitations for all
  using(company_id=public.current_company_id() and (public.has_company_role('OWNER') or public.has_company_role('HR_ADMIN')))
  with check(company_id=public.current_company_id() and (public.has_company_role('OWNER') or public.has_company_role('HR_ADMIN')));
create policy "hr_manage_attendance" on public.attendance for all
  using(company_id=public.current_company_id() and (public.has_company_role('OWNER') or public.has_company_role('HR_ADMIN')))
  with check(company_id=public.current_company_id() and (public.has_company_role('OWNER') or public.has_company_role('HR_ADMIN')));
create policy "employee_view_attendance" on public.attendance for select
  using(company_id=public.current_company_id() and exists(
    select 1 from public.employee_profiles ep where ep.id=attendance.employee_id and ep.user_id=auth.uid()
  ));
create policy "hr_manage_leave_types" on public.leave_types for all
  using(company_id=public.current_company_id() and (public.has_company_role('OWNER') or public.has_company_role('HR_ADMIN')))
  with check(company_id=public.current_company_id() and (public.has_company_role('OWNER') or public.has_company_role('HR_ADMIN')));
create policy "employee_view_leave_balance" on public.leave_balances for select
  using(company_id=public.current_company_id() and exists(
    select 1 from public.employee_profiles ep where ep.id=leave_balances.employee_id and ep.user_id=auth.uid()
  ));
create policy "hr_manage_leave_balance" on public.leave_balances for all
  using(company_id=public.current_company_id() and (public.has_company_role('OWNER') or public.has_company_role('HR_ADMIN')))
  with check(company_id=public.current_company_id() and (public.has_company_role('OWNER') or public.has_company_role('HR_ADMIN')));
create policy "employee_create_leave" on public.leave_requests for insert
  with check(company_id=public.current_company_id() and exists(
    select 1 from public.employee_profiles ep where ep.id=leave_requests.employee_id and ep.user_id=auth.uid()
  ));
create policy "employee_view_leave" on public.leave_requests for select
  using(company_id=public.current_company_id() and exists(
    select 1 from public.employee_profiles ep where ep.id=leave_requests.employee_id and ep.user_id=auth.uid()
  ));
create policy "hr_manage_leave" on public.leave_requests for all
  using(company_id=public.current_company_id() and (public.has_company_role('OWNER') or public.has_company_role('HR_ADMIN')))
  with check(company_id=public.current_company_id() and (public.has_company_role('OWNER') or public.has_company_role('HR_ADMIN')));
create policy "hr_manage_holidays" on public.holidays for all
  using(company_id=public.current_company_id() and (public.has_company_role('OWNER') or public.has_company_role('HR_ADMIN')))
  with check(company_id=public.current_company_id() and (public.has_company_role('OWNER') or public.has_company_role('HR_ADMIN')));
create policy "hr_manage_documents" on public.employee_documents for all
  using(company_id=public.current_company_id() and (public.has_company_role('OWNER') or public.has_company_role('HR_ADMIN')))
  with check(company_id=public.current_company_id() and (public.has_company_role('OWNER') or public.has_company_role('HR_ADMIN')));
create policy "employee_view_documents" on public.employee_documents for select
  using(company_id=public.current_company_id() and exists(
    select 1 from public.employee_profiles ep where ep.id=employee_documents.employee_id and ep.user_id=auth.uid()
  ));
create policy "audit_view" on public.audit_logs for select
  using(company_id=public.current_company_id() and (public.has_company_role('OWNER') or public.has_company_role('HR_ADMIN')));
create policy "subscription_owner_select" on public.subscriptions for select
  using(company_id=public.current_company_id() and public.has_company_role('OWNER'));
create policy "subscription_owner_update" on public.subscriptions for update
  using(company_id=public.current_company_id() and public.has_company_role('OWNER'))
  with check(company_id=public.current_company_id() and public.has_company_role('OWNER'));
create policy "settings_owner_manage" on public.company_settings for all
  using(company_id=public.current_company_id() and public.has_company_role('OWNER'))
  with check(company_id=public.current_company_id() and public.has_company_role('OWNER'));

create policy "members_view_companies" on public.companies for select using(id=public.current_company_id());
create policy "owners_update_companies" on public.companies for update using(id=public.current_company_id() and public.has_company_role('OWNER')) with check(id=public.current_company_id());
create policy "own_notifications" on public.notifications for all using(user_id=auth.uid()) with check(user_id=auth.uid());

insert into storage.buckets(id,name,public) values('employee-documents','employee-documents',false) on conflict(id) do nothing;
create policy "authorized_document_download" on storage.objects for select using(bucket_id='employee-documents'
and exists(select 1 from public.employee_documents d where d.storage_path=name and d.company_id=public.current_company_id()));
create policy "authorized_document_upload" on storage.objects for insert with check(bucket_id='employee-documents'
and (public.has_company_role('OWNER') or public.has_company_role('HR_ADMIN')));
create policy "authorized_document_delete" on storage.objects for delete using(bucket_id='employee-documents'
and (public.has_company_role('OWNER') or public.has_company_role('HR_ADMIN')));
