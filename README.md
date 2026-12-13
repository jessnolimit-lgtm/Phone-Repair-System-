# Fixora Phone Repair Shop System

Fixora is a Flutter application for managing a phone repair shop. The app
supports customer records, repair jobs, quotations, payments, inventory,
reports, and shop preferences.

## Run the app

Install Flutter, then run these commands from this directory:

```sh
flutter pub get
flutter run -d windows
```

The app uses Supabase for authentication. Shop records are stored in a local
SQLite database and are not synchronized to Supabase. On Windows, the database
is stored at `%LOCALAPPDATA%\PhoneFix\phonefix.db`.

## Main features

- Manage customers and their repair history.
- Track repair status, diagnosis, technician, costs, and completion dates.
- Create quotations and record payments linked to repair jobs.
- Track parts, quantities, reorder levels, and stock value.
- Review repair, revenue, balance, quotation, and inventory summaries.
- Configure currency and whether cancelled jobs affect report totals.

See [workflow.md](workflow.md) for the shop workflow, report definitions, and
current boundaries between records. Database schema changes are versioned in
`lib/database/local_database.dart`; typed SQLite models live in `lib/models/`.
