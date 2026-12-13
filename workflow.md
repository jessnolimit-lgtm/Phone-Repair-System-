# Fixora Phone Repair Shop Workflow

## What the application does

Fixora is a Flutter app for managing the day-to-day records of a phone repair
shop. Staff can keep customer records, track repair jobs, prepare quotations,
record payments, manage parts inventory, and view dashboard and business
summary information.

## Getting into the app

1. Start Fixora.
2. If there is no active Supabase login session, sign in with the shop account.
   If a session is already active, the app opens the dashboard.
3. Use the dashboard drawer to open Customers, Repair Jobs, Inventory,
   Quotations, Payments, Reports, or Settings.
4. Return to the dashboard to see refreshed summary counts and recent repairs.

Supabase is used for authentication. The business records described below are
stored in the app's local SQLite database; they are not automatically synced to
Supabase.

## Recommended day-to-day workflow

### 1. Register the customer

Open **Customers** and add the customer with their name and phone number.
Email and address can also be recorded. Customer records can be reviewed,
edited, and deleted.

Create customer records before repair jobs: a repair job must select an
existing customer.

### 2. Record the repair request

Open **Repair Jobs** and create a job for the registered customer. Record the
device brand and model, the customer's reported problem, and any available
IMEI, diagnosis, technician, expected completion date, or notes. A new job
defaults to **Received**.

The repair job can be assigned one of these statuses:

- Received
- Diagnosing
- Waiting for Approval
- Waiting for Parts
- Approved
- In Repair
- Ready for Release
- Completed
- Released
- Cancelled

Update the job as work progresses, and use its notes and diagnosis to keep the
repair record useful. Statuses are selected on the job form; the app does not
enforce a fixed transition sequence.

### 3. Prepare and manage a quotation

Open **Quotations** and choose **New Quotation**. Enter the customer's name,
device, problem description, parts cost, labor cost, and status. The app
calculates the quotation total as:

`parts cost + labor cost = quotation total`

Quotation statuses are **Draft**, **Waiting for Approval** (the default),
**Approved**, and **Rejected**. From the quotation list, staff can change a
quotation to Approved, Rejected, or Waiting for Approval, or delete it.

### 4. Record a payment

Open **Payments** and record the customer's name, amount, payment method, and
payment status. The amount must be greater than zero. Methods include Cash,
GCash, Bank Transfer, and Card; statuses include Paid, Partially Paid, and
Unpaid. A reference number is optional.

Use a separate payment record for each transaction. A payment can optionally
be linked to a repair job; linked payment totals update that job's paid amount
and outstanding balance. Report revenue includes paid and partially paid
transactions.

### 5. Track parts and stock

Open **Inventory** to add and maintain parts. Record the part name and, where
useful, its category, compatible device, quantity, reorder level, cost price,
selling price, and supplier. The list flags items whose quantity is at or below
their reorder level. Update quantities when stock changes.

### 6. Review the shop

- **Dashboard** summarizes today's received jobs, jobs awaiting diagnosis,
  jobs in repair, jobs ready for pickup, today's paid revenue, and the five
  most recent repairs.
- **Reports** summarizes repair counts and statuses, paid revenue,
  outstanding balances, quotation and approval counts, inventory counts,
  low-stock items, and inventory value based on quantity multiplied by cost
  price. **Include Cancelled Repairs** controls whether cancelled repairs
  affect repair totals, related payments, and outstanding balances.
- **Settings** stores shop details and preferences such as currency, theme,
  default labor, warranty days, default completion days, quotation validity,
  and low-stock warning options.

Refresh the dashboard or a module's list after changes if you need to reload
its data.

## Important workflow boundaries

The screens currently manage related but separate records:

- A quotation stores a customer name as text; creating or approving it does not
  create a repair job.
- A repair job is linked to a customer record, but the repair-job form does
  not select or link a quotation.
- A payment can be linked to a repair job, but it does not select a quotation.
- Payments without a linked repair job are standalone records and do not
  affect a repair job's balance.
- Inventory quantities are maintained manually; creating a quotation,
  repair job, or payment does not deduct parts from stock.

So, for a typical repair, staff should manually keep the quotation and repair
job consistent. Link each payment to the repair job when recording it. The app
does not create a repair job when a quotation is approved or change a job's
status when a quotation is approved or a payment is entered.

## Data storage and code map

- The app uses SQLite through `LocalDatabase` for customers, repair jobs,
  quotations, payments, inventory, settings, and summary queries.
- On Windows, the database is stored at
  `%LOCALAPPDATA%\PhoneFix\phonefix.db`. Keep this file safe; deleting it
  removes the locally stored shop records.
- The Settings backup action saves a timestamped copy in
  `%LOCALAPPDATA%\PhoneFix\backups`.
- Database schema updates are versioned in `lib/database/local_database.dart`.
- `lib/main.dart` initializes the app, handles sign-in, and provides the
  dashboard and navigation drawer.
- `lib/screens/` contains the individual module screens.
- `lib/models/` contains consistent typed models for customers, repair jobs,
  quotations, payments, and inventory items.
