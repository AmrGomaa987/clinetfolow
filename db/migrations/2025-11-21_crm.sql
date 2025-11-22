-- Customers
create table if not exists customers (
  id uuid primary key,
  name text not null,
  created_at timestamptz not null,
  updated_at timestamptz not null
);

-- Employees
create table if not exists employees (
  id uuid primary key,
  name text not null,
  email text not null,
  phone text,
  role text not null,
  created_at timestamptz not null,
  updated_at timestamptz not null
);

-- Companies
create table if not exists companies (
  id uuid primary key,
  name text not null,
  company_type text not null,
  description text not null,
  manager_id text not null,
  created_at timestamptz not null,
  updated_at timestamptz not null
);

-- Company Branches
create table if not exists company_branches (
  id uuid primary key,
  company_id uuid not null references companies(id) on delete cascade,
  name text not null,
  representative_id uuid not null references employees(id),
  created_at timestamptz not null,
  updated_at timestamptz not null
);

-- Customer Attachments
create table if not exists customer_attachments (
  id uuid primary key,
  owner_id uuid not null references customers(id) on delete cascade,
  file_name text not null,
  file_url text not null,
  storage_path text not null,
  mime_type text not null,
  uploaded_at timestamptz not null,
  uploaded_by text not null
);

-- Company Attachments
create table if not exists company_attachments (
  id uuid primary key,
  owner_id uuid not null references companies(id) on delete cascade,
  file_name text not null,
  file_url text not null,
  storage_path text not null,
  mime_type text not null,
  uploaded_at timestamptz not null,
  uploaded_by text not null
);

-- Example RLS (enable and allow owner access)
alter table customers enable row level security;
alter table companies enable row level security;
alter table company_branches enable row level security;
alter table customer_attachments enable row level security;
alter table company_attachments enable row level security;

create policy if not exists customers_read_all on customers for select using (true);
create policy if not exists companies_read_all on companies for select using (true);
create policy if not exists company_branches_read_all on company_branches for select using (true);
create policy if not exists customer_attachments_read_all on customer_attachments for select using (true);
create policy if not exists company_attachments_read_all on company_attachments for select using (true);

create policy if not exists customers_write_authenticated on customers for insert with check (auth.role() = 'authenticated');
create policy if not exists companies_write_authenticated on companies for insert with check (auth.role() = 'authenticated');
create policy if not exists company_branches_write_authenticated on company_branches for insert with check (auth.role() = 'authenticated');
create policy if not exists customer_attachments_write_authenticated on customer_attachments for insert with check (auth.role() = 'authenticated');
create policy if not exists company_attachments_write_authenticated on company_attachments for insert with check (auth.role() = 'authenticated');