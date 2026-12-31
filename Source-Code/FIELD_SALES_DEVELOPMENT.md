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
- `lib/field_sales/app.dart`: FieldSales Beat app shell.
- `lib/main_field_sales.dart`: separate entry point.

## Next implementation slices

1. Define representative beat/customer seed data and customer route ordering.
2. Add check-in/check-out flow with location and visit proof placeholders.
3. Persist beat plans and visits offline using the existing `shared_preferences`
   dependency; sync can be added behind a repository interface.
4. Add field validation, exception reasons, and status transitions.
5. Integrate authentication and server synchronization only after the API contract
   is known.

The original `RainWaterApp` entry point and existing screens remain unchanged.
