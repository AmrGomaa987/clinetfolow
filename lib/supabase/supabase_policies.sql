-- Row Level Security Policies for CRM System
-- Since this is a CRM without authentication, we'll allow all operations for simplicity
-- In production, you should implement proper authentication and refine these policies

-- Enable RLS on all tables
ALTER TABLE users ENABLE ROW LEVEL SECURITY;
ALTER TABLE customers ENABLE ROW LEVEL SECURITY;
ALTER TABLE customer_phones ENABLE ROW LEVEL SECURITY;
ALTER TABLE customer_addresses ENABLE ROW LEVEL SECURITY;
ALTER TABLE customer_attachments ENABLE ROW LEVEL SECURITY;
ALTER TABLE companies ENABLE ROW LEVEL SECURITY;
ALTER TABLE company_branches ENABLE ROW LEVEL SECURITY;
ALTER TABLE branch_addresses ENABLE ROW LEVEL SECURITY;
ALTER TABLE bank_accounts ENABLE ROW LEVEL SECURITY;
ALTER TABLE transactions ENABLE ROW LEVEL SECURITY;
ALTER TABLE transaction_items ENABLE ROW LEVEL SECURITY;
ALTER TABLE invoices ENABLE ROW LEVEL SECURITY;

-- Users table policies (allow all operations for now)
CREATE POLICY "Allow all operations on users" ON users FOR ALL USING (true) WITH CHECK (true);

-- Customers table policies
CREATE POLICY "Allow all operations on customers" ON customers FOR ALL USING (true) WITH CHECK (true);

-- Customer phones table policies
CREATE POLICY "Allow all operations on customer_phones" ON customer_phones FOR ALL USING (true) WITH CHECK (true);

-- Customer addresses table policies
CREATE POLICY "Allow all operations on customer_addresses" ON customer_addresses FOR ALL USING (true) WITH CHECK (true);

-- Customer attachments table policies
CREATE POLICY "Allow all operations on customer_attachments" ON customer_attachments FOR ALL USING (true) WITH CHECK (true);

-- Companies table policies
CREATE POLICY "Allow all operations on companies" ON companies FOR ALL USING (true) WITH CHECK (true);

-- Company branches table policies
CREATE POLICY "Allow all operations on company_branches" ON company_branches FOR ALL USING (true) WITH CHECK (true);

-- Branch addresses table policies
CREATE POLICY "Allow all operations on branch_addresses" ON branch_addresses FOR ALL USING (true) WITH CHECK (true);

-- Bank accounts table policies
CREATE POLICY "Allow all operations on bank_accounts" ON bank_accounts FOR ALL USING (true) WITH CHECK (true);

-- Transactions table policies
CREATE POLICY "Allow all operations on transactions" ON transactions FOR ALL USING (true) WITH CHECK (true);

-- Transaction items table policies
CREATE POLICY "Allow all operations on transaction_items" ON transaction_items FOR ALL USING (true) WITH CHECK (true);

-- Invoices table policies
CREATE POLICY "Allow all operations on invoices" ON invoices FOR ALL USING (true) WITH CHECK (true);
