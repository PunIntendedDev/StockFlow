# StockFlow

A Flutter + Firebase inventory management and point-of-sale (POS) system for small shops — built with a Firestore realtime backend, a utilitarian POS-oriented UI, and support for both light and dark themes.

**[View the Live App Here!](https://stockflow-4d198.web.app)**

## Features

- **Dashboard** — at-a-glance shop overview: product count, low-stock count, today's sales, monthly revenue, and recent transactions.
- **Inventory management** — add/edit/delete products with SKU, category, price, quantity, and low-stock threshold; search, filter by category, sort, and switch between list/grid views.
- **Categories** — organize products into categories with computed product counts and valuation.
- **POS terminal** — build a cart, apply tax/discount, and complete sales against live product stock.
- **Sales history & reports** — browse past transactions and view revenue analytics by day/week/month/year.
- **Notifications** — low-stock alerts surfaced from live inventory data.
- **Auth & profile** — email/password authentication (Firebase Auth) with a per-shop profile (shop name, owner name, currency, tax rate).
- **Light & dark themes** — a shared design system (`lib/theme.dart`) drives both.

## Tech stack

| Layer         | Choice                                  |
|---------------|------------------------------------------|
| Framework     | Flutter (web-first; also runs on Android/iOS) |
| Backend       | Firebase Auth + Cloud Firestore (realtime listeners) |
| State         | `ChangeNotifier`-based `DatabaseService` singleton + `provider` |
| Fonts         | Google Fonts (Plus Jakarta Sans) |

## Getting started

1. Install the Flutter SDK and run `flutter pub get`.
2. Set up a Firebase project (Authentication → Email/Password enabled, Cloud Firestore in production mode) and generate `lib/firebase_options.dart` via `flutterfire configure`.
3. Run the app:
   ```
   flutter run -d chrome
   ```

### Firestore network note

`main.dart` forces Firestore onto **long-polling** (`webExperimentalForceLongPolling: true`) instead of its default fetch-streaming transport. This is a deliberate workaround: some antivirus software, VPNs, and campus/corporate network filters silently block Firestore's realtime `Listen` streaming channel while leaving normal HTTPS requests untouched, which causes `.snapshots()` listeners to hang indefinitely with no visible error. If you ever see the app stuck with no data loading and a `Fetch failed loading ... Firestore/Listen/channel` error in the browser console, this is the fix — it's already applied, but worth knowing about if you fork or modify `main.dart`.

## Project structure

```
lib/
├── main.dart                 # App entry, Firebase init, theming
├── routes.dart                # Named route table
├── theme.dart                  # Design system: colors, typography, shadows, gradients
├── models/                     # Product, Category, Sale (+ SaleItem)
├── providers/                  # ThemeProvider (light/dark toggle)
├── services/database_service.dart  # Firestore realtime data layer (singleton)
├── widgets/                    # Shared UI: StatCard, EmptyState, AnimatedBottomNav, etc.
└── screens/
    ├── auth/                   # Login, register, forgot password
    ├── dashboard/               # Home tab
    ├── inventory/               # Product list, add/edit, details, categories
    ├── sales/                   # POS terminal, sales history
    ├── reports/                  # Analytics dashboard
    ├── notifications/
    ├── profile/
    └── settings/
```

## Design principles

The UI intentionally favors a **utilitarian, POS-appropriate** aesthetic over a decorative consumer-app look:
- Flat surfaces with a single border for definition, rather than layered gradients and glow shadows — cheaper to render and easier to scan quickly at a register.
- Status is only ever indicated by real computed data (e.g. an actual low-stock count), never as a hardcoded "trending up" badge.
- Both themes share the same component set; dark mode is meant for low-light retail environments, light mode for storefronts with bright ambient light.

## Known limitations / TODO

- No offline queueing for sales made while disconnected (Firestore's built-in persistence caches reads, but writes made offline are not yet surfaced distinctly in the UI).
- No barcode scanning input yet — SKU entry is manual.
- No multi-user/staff-role support — one Firebase Auth account per shop.
- No receipt printing/export.
