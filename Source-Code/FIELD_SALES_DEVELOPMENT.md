# FieldSales Beat development baseline

This Flutter project remains the existing RainWater template. FieldSales Beat files
are additive and can be run with:

```powershell
cd Source-Code
flutter run -t lib/main_field_sales.dart
```

## Proposed structure

- `lib/field_sales/models/`: beat, customer, and visit domain types.
- `lib/field_sales/services/`: offline persistence and future API/sync adapters.
- `lib/field_sales/screens/`: beat workflow screens.
- `lib/field_sales/screens/dashboard_screen.dart`: interactive operations
  dashboard with retailer, visit, order, sales, and target summaries plus charts.
- `lib/field_sales/screens/customers_screen.dart`: retailer CRUD, search,
  category filters, persistence, and detailed profiles with purchase history.
- `lib/field_sales/screens/retailer_map_screen.dart`: location permission,
  live executive position, retailer/nearby-shop markers, addresses, and external directions.
- `lib/field_sales/screens/beat_planner_screen.dart`: daily/weekly beat planning,
  retailer scheduling, area grouping, schedule updates, and status tracking.
- `lib/field_sales/screens/route_optimizer_screen.dart`: nearest-location route
  optimization, estimated distance/travel time, map route preview, and manual reordering.
- `lib/field_sales/screens/visit_calendar_screen.dart`: daily/weekly appointment
  calendar, retailer/visit details, rescheduling, reminders, and status updates.
- `lib/field_sales/screens/visit_check_in_screen.dart`: GPS check-in/check-out,
  duration, location capture, visit notes, and completed visit history.
- `lib/field_sales/screens/visit_photo_screen.dart`: camera capture, gallery
  upload, previews, descriptions, timestamps, and visit-specific photo attachments.
- `lib/field_sales/widgets/field_sales_shell.dart`: responsive full navigation
  drawer, mobile bottom navigation, and the account menu entry.
- `lib/field_sales/widgets/`: reusable responsive shell, cards, status chips, and section headers.
- `lib/field_sales/auth/`: secure local account storage, login, registration,
  password validation, forgot-password request, and role-aware access.
- `lib/field_sales/app.dart`: FieldSales Beat app shell.
- `lib/main_field_sales.dart`: separate entry point.

## UI baseline

The FieldSales entry point uses a professional blue-and-white visual system,
responsive mobile bottom navigation, desktop navigation rail, animated screen
transitions, reusable cards, status indicators, and adaptable layouts.

Authentication uses platform secure storage and salted, iterated password
hashing. Managers receive Beat, Customers, Visits, and Sync access; sales
executives receive Beat, Customers, and Visits access. Email delivery and
server-side password reset are intentionally backend responsibilities.
Public registration creates sales-executive accounts only; manager role
assignment must come from an authenticated administrator/backend policy.

## Next implementation slices

1. Define representative beat/customer seed data and customer route ordering.
2. Add check-in/check-out flow with location and visit proof placeholders.
3. Persist beat plans and visits offline using the existing `shared_preferences`
   dependency; sync can be added behind a repository interface.
4. Add field validation, exception reasons, and status transitions.
5. Integrate authentication and server synchronization only after the API contract
   is known.

The original `RainWaterApp` entry point and existing screens remain unchanged.
