# CRM Web Application Architecture

## Overview
A modern, enterprise-grade CRM web application for managing customers, companies, bank accounts, and purchase transactions with elegant UI/UX, data-rich dashboards, and clear relationship flows.

## Design Approach
**Sophisticated Monochrome with Royal Blue Accent (#2E6BE6)**
- Light Mode: Clean white backgrounds (#FFFFFF), soft blue-grey cards (#F8FAFC), subtle borders (#E8EDF2)
- Dark Mode: Deep blue-charcoal base (#0F1419), elevated surfaces (#1A1F26, #1E2430)
- Accent: Royal blue for primary actions, links, selected states, key metrics
- Flat design with no heavy shadows, generous spacing, Inter font family

## Core Features

### 1. Dashboard (Home Screen)
- **KPI Cards**: Total customers, active companies, pending invoices, total transactions
- **Charts**: Monthly transaction trends, payment type distribution, revenue analytics
- **Quick Actions**: Add Customer, Add Transaction, Generate Report buttons
- **Alerts**: Due payments, unpaid invoices notifications
- **Filters**: Date range picker, company type selector

### 2. Customer Management
- **Customer List**: Searchable table with name, phone, company, total transactions, outstanding balance
- **Add/Edit Customer Form**:
  - Basic info (name)
  - Multiple phones (number, type: personal/company)
  - Multiple addresses (text, Google Maps link, lat/long)
  - File attachments
  - Bank accounts (inline)
- **Customer Detail View** (Tabbed):
  - Overview: Summary card, recent transactions
  - Phones: Manage phone numbers
  - Addresses: Manage addresses with map integration
  - Bank Accounts: View/edit linked accounts
  - Attachments: File management with preview
  - Transaction History: Complete transaction log

### 3. Company Management
- **Company List**: Table with name, type (Supplier/Consumer), manager, branches count
- **Add/Edit Company Form**:
  - Name, type, description
  - Manager (user selector)
  - Branches (inline editor with rep assignment)
- **Company Detail View** (Tabbed):
  - Overview: Company info, stats
  - Branches: Branch list with addresses
  - Linked Customers: All customers associated
  - Transactions: Transaction history
  - Attachments: Company documents

### 4. Transaction Management
- **Transaction List**: Table with customer, company, date, payment type, amount, status
- **Add/Edit Transaction Form**:
  - Customer & Company selection
  - Branch selection
  - Transaction date picker
  - Payment type (Cash, Installment, Advance, Mixed)
  - Deposit amount, installment per month, total amount
  - Item list editor (name, quantity, unit type, price per item)
  - Auto-calculation: subtotal, taxes, grand total
  - Invoice linking (number, due date, total)
- **Transaction Detail View**:
  - Complete transaction info
  - Payment timeline (visual representation)
  - Linked invoice details
  - Payment status tracker

### 5. Invoice Management
- **Invoice List**: Table with invoice number, transaction, customer, amount, due date, status
- **Invoice Detail**: Complete breakdown, payment status, download option

### 6. Bank Account Management
- **Account List**: All accounts across customers and companies
- **Account Detail**: Owner info, transaction history, attachments

## Data Models

### User Model
```dart
- id: String
- name: String
- email: String
- role: String
- created_at: DateTime
- updated_at: DateTime
```

### Customer Model
```dart
- id: String
- name: String
- created_at: DateTime
- updated_at: DateTime
```

### CustomerPhone Model
```dart
- id: String
- customer_id: String
- phone_number: String
- phone_type: String (personal/company)
- created_at: DateTime
- updated_at: DateTime
```

### CustomerAddress Model
```dart
- id: String
- customer_id: String
- address_text: String
- google_map_link: String?
- latitude: double?
- longitude: double?
- created_at: DateTime
- updated_at: DateTime
```

### CustomerAttachment Model
```dart
- id: String
- customer_id: String
- file_name: String
- file_url: String
- uploaded_at: DateTime
```

### BankAccount Model
```dart
- id: String
- customer_id: String?
- company_id: String?
- bank_name: String
- account_number: String
- account_holder_type: String (personal/company)
- created_at: DateTime
- updated_at: DateTime
```

### Company Model
```dart
- id: String
- name: String
- company_type: String (Supplier/Consumer)
- description: String
- manager_id: String
- created_at: DateTime
- updated_at: DateTime
```

### CompanyBranch Model
```dart
- id: String
- company_id: String
- name: String
- representative_id: String
- created_at: DateTime
- updated_at: DateTime
```

### BranchAddress Model
```dart
- id: String
- branch_id: String
- address_text: String
- google_map_link: String?
- latitude: double?
- longitude: double?
- created_at: DateTime
- updated_at: DateTime
```

### Transaction Model
```dart
- id: String
- customer_id: String
- company_id: String
- branch_id: String
- transaction_date: DateTime
- payment_type: String (Cash/Installment/Advance/Mixed)
- deposit_amount: double
- installment_per_month: double
- total_amount: double
- created_at: DateTime
- updated_at: DateTime
```

### TransactionItem Model
```dart
- id: String
- transaction_id: String
- item_name: String
- quantity: int
- unit_type: String
- price_per_item: double
- total_price: double
- created_at: DateTime
- updated_at: DateTime
```

### Invoice Model
```dart
- id: String
- transaction_id: String
- invoice_number: String
- total_amount: double
- due_date: DateTime
- created_at: DateTime
- updated_at: DateTime
```

## Service Classes (Local Storage)

All services use `shared_preferences` for persistence and include sample data:

1. **UserService**: Manage users and authentication
2. **CustomerService**: CRUD operations for customers
3. **CustomerPhoneService**: Manage customer phones
4. **CustomerAddressService**: Manage customer addresses
5. **CustomerAttachmentService**: Manage customer files
6. **BankAccountService**: Manage accounts across entities
7. **CompanyService**: CRUD operations for companies
8. **CompanyBranchService**: Manage company branches
9. **BranchAddressService**: Manage branch addresses
10. **TransactionService**: CRUD operations for transactions
11. **TransactionItemService**: Manage transaction line items
12. **InvoiceService**: Generate and manage invoices

## UI Structure

### Layout Components
- **AppSidebar**: Collapsible navigation (Dashboard, Customers, Companies, Transactions, Invoices, Bank Accounts, Settings)
- **AppTopBar**: Search bar, notifications, user menu, theme toggle
- **MainLayout**: Combines sidebar + topbar + content area

### Reusable Widgets
- **KPICard**: Dashboard metric display
- **DataTable**: Sortable, searchable tables with pagination
- **FormField**: Consistent input styling
- **TabView**: Clean tab navigation
- **Modal/Drawer**: Add/edit entity forms
- **ChartWidget**: Data visualization
- **AttachmentCard**: File preview with actions
- **StatusBadge**: Visual status indicators
- **ActionButton**: Primary/secondary buttons with icons

## Implementation Steps

1. **Setup & Theme Configuration**
   - Update theme.dart with royal blue accent and monochrome palette
   - Configure responsive layout utilities

2. **Data Models Implementation**
   - Create all 12 data models in lib/models/
   - Implement toJson, fromJson, copyWith methods

3. **Service Layer Implementation**
   - Create all 12 service classes in lib/services/
   - Implement local storage with shared_preferences
   - Add comprehensive sample data

4. **Layout Components**
   - Build MainLayout with sidebar and top bar
   - Implement responsive behavior

5. **Dashboard Screen**
   - KPI cards with real data
   - Charts (transaction trends)
   - Quick actions
   - Recent activity feed

6. **Customer Screens**
   - List view with search/filter
   - Add/Edit customer form (modal)
   - Customer detail view (tabbed)
   - Sub-screens for phones, addresses, attachments

7. **Company Screens**
   - List view with search/filter
   - Add/Edit company form (modal)
   - Company detail view (tabbed)
   - Branch management sub-screens

8. **Transaction Screens**
   - List view with filters
   - Add/Edit transaction form (complex modal)
   - Transaction detail view
   - Payment timeline visualization

9. **Invoice Screens**
   - List view with status filters
   - Invoice detail view

10. **Bank Account Screens**
    - Unified account list
    - Account detail view

11. **Testing & Debugging**
    - Run compile_project
    - Fix all Dart analyzer errors
    - Verify data flow and navigation

## Navigation Structure
```
Dashboard (/)
├── Customers (/customers)
│   ├── Customer Detail (/customers/:id)
│   └── Add Customer (modal)
├── Companies (/companies)
│   ├── Company Detail (/companies/:id)
│   └── Add Company (modal)
├── Transactions (/transactions)
│   ├── Transaction Detail (/transactions/:id)
│   └── Add Transaction (modal)
├── Invoices (/invoices)
│   └── Invoice Detail (/invoices/:id)
├── Bank Accounts (/accounts)
│   └── Account Detail (/accounts/:id)
└── Settings (/settings)
```

## Key Interaction Flows

1. **Add Customer → Link to Company → Create Transaction → Generate Invoice**
2. **View Company → See Linked Customers → View Their Transactions**
3. **Dashboard KPI Click → Filtered Table View**
4. **Transaction Timeline → Payment Status Tracking**

## Design System

### Colors
- Primary: Royal Blue (#2E6BE6)
- Light Surface: White (#FFFFFF)
- Light Card: Blue-Grey (#F8FAFC)
- Light Border: Soft Grey (#E8EDF2)
- Dark Surface: Deep Charcoal (#0F1419)
- Dark Card: Elevated Grey (#1A1F26)
- Dark Border: Subtle Grey (#2A3340)
- Text Light: Near Black (#1C1C1C)
- Text Dark: Near White (#E0E0E0)

### Typography
- Font Family: Inter (via Google Fonts)
- Titles: 22-24px, Font Weight 600
- Body: 14-16px, Font Weight 400
- Labels: 12-14px, Font Weight 500

### Spacing
- Base unit: 8px
- Card padding: 24px
- Element spacing: 16px
- Section spacing: 32px

### Border Radius
- Cards: 16px
- Buttons: 12px
- Input fields: 10px
- Small elements: 8px
