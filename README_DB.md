DB Tables and Policies

Tables

- customers: id, name, created_at, updated_at
- employees: id, name, email, phone, role, created_at, updated_at
- companies: id, name, company_type, description, manager_id, created_at, updated_at
- company_branches: id, company_id, name, representative_id, created_at, updated_at
- customer_attachments: id, owner_id, file_name, file_url, storage_path, mime_type, uploaded_at, uploaded_by
- company_attachments: id, owner_id, file_name, file_url, storage_path, mime_type, uploaded_at, uploaded_by

Foreign Keys

- company_branches.company_id → companies.id (ON DELETE CASCADE)
- company_branches.representative_id → employees.id
- customer_attachments.owner_id → customers.id (ON DELETE CASCADE)
- company_attachments.owner_id → companies.id (ON DELETE CASCADE)

Storage Paths

- attachments/customers/{customer_id}/{uuid}_{filename}
- attachments/companies/{company_id}/{uuid}_{filename}

RLS Policies (Sample)

- Enable RLS on all tables; allow select to all; insert only for authenticated.

Deletion Behavior

- Cascade delete for branches and attachments when a company or customer is deleted to keep storage and metadata consistent.

Migration SQL

- See db/migrations/2025-11-21_crm.sql and run in Supabase SQL editor.