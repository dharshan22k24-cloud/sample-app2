# GroceryGenie (`GG-001`)

- **App Name:** GroceryGenie
- **App ID:** `GG-001`
- **Repository:** https://github.com/dharshan22k24-cloud/sample-app2

---

## Project Description

**GroceryGenie (`GG-001`)** is a smart grocery shopping and home management application built with Flutter. It helps individuals and families organize shopping lists, share household items, track pantry stock, compare store prices, manage monthly grocery budgets, record expenses, view spending reports, and coordinate daily home tasks—all inside a clean, responsive green-and-white Material 3 interface.

---

## Domain

- **Smart Home Management & Personal Finance (Grocery Planning & Household Operations)**

---

## End Users

- **Individuals & Busy Professionals** planning weekly groceries and staying on budget.
- **Families & Shared Households** collaborating on a common shopping list and chores.
- **Budget-Conscious Shoppers** comparing prices across nearby stores and tracking expenses.

---

## Main Features

- **Authentication & Protected Pages:** Login, Registration, show/hide password toggle, Forgot Password reset dialog, salted iterated SHA-256 password hashing, constant-time comparison, session persistence, Logout, and `AuthGuard`.
- **Smart Dashboard:** Grocery Lists preview, Monthly Budget tracker with 80%/100% alerts, Recent Purchases, Suggested Items, quick navigation, and unread notification badge.
- **Grocery List CRUD:** Add, edit, delete, check off, and view grocery items with quantity, unit, estimated price, and note.
- **Shared Shopping List:** Toggle items between `Shared` and `Personal` with family member attribution (`addedBy`).
- **Standard Categories:** Organized into `Vegetables`, `Fruits`, `Dairy`, `Snacks`, `Beverages`, and `Household Essentials`.
- **Search, Filter & Sorting:** Search by item name or category, filter by scope/category chips, and sort by Name, Price (Low/High), Quantity, or Category.
- **Smart Suggestions:** Recommends items from low pantry stock and recent/repeat purchases with one-tap add.
- **Smart Pantry & Stock Reminders:** Track Fridge/Pantry/Freezer stock with +/- steppers, low-stock and expiry reminders, and one-tap restock.
- **Price Comparison:** Compare individual item prices and full basket totals across nearby sample stores (`ValueGrocer`, `FreshMart`, `GreenBasket`, `Corner Organics`).
- **Monthly Budget & Expense Tracking:** Set monthly budget targets, view warning/exceeded alerts, log manual expenses, and browse purchase history.
- **Notifications Center:** View low-stock reminders, budget alerts, shopping-list updates, and family invites with mark-read/clear actions.
- **Family Management:** Invite members, assign roles (`owner`, `editor`, `viewer`), and manage shared list permissions.
- **Spending Reports:** Weekly (7d) and Monthly (30d) spending trends with custom green-and-white bar charts and category breakdowns.
- **Profile Management:** View and update user name, email, household name, currency symbol, notification preferences, and theme mode.
- **Responsive Design:** Bottom `NavigationBar` on mobile (`< 600px`), compact `NavigationRail` on tablet (`600–1024px`), and extended `NavigationRail` on desktop (`>= 1024px`).

---

## Technologies Used

- **Framework:** Flutter `3.50.1` (`channel stable`)
- **Language:** Dart `3.14.0`
- **UI System:** Material 3 (`package:material_ui/material_ui.dart`)
- **Security:** Pure-Dart FIPS 180-4 SHA-256 salted iterated password hashing (`Random.secure()` + constant-time comparison)
- **Persistence:** Schema-versioned local JSON database (`AppDatabase` v2 with atomic writes and migrations)
- **Testing & Quality:** `flutter_test`, `flutter_lints`, `flutter analyze`
- **Version Control:** Git & GitHub

---

## Installation Instructions

1. **Clone the repository:**
   ```bash
   git clone https://github.com/dharshan22k24-cloud/sample-app2.git
   cd sample-app2/Source-Code
   ```
2. **Install dependencies:**
   ```bash
   flutter pub get
   ```
3. **Run static analysis:**
   ```bash
   flutter analyze
   ```
4. **Run automated tests:**
   ```bash
   flutter test
   ```
5. **Run the application:**
   ```bash
   flutter run
   ```

---

## Application Screenshots

> Captured UI assets can be placed in `assets/screenshots/` and embedded below:

- `01-login.png` — Login & Registration (green-and-white card UI)
- `02-dashboard.png` — Dashboard (Budget, Grocery Lists, Recent Purchases, Suggestions)
- `03-shopping-list.png` — Shared Shopping List with Categories, Search, Sort & Price Comparison
- `04-pantry.png` — Smart Pantry & Stock Reminders
- `05-reports.png` — Weekly & Monthly Spending Reports

---

## Technical Flow

```text
App Launch
  └── GroceryGenieApp (initializes GenieStore + AppDatabase v2)
        └── AuthGuard
              ├── Unauthenticated ──► LoginScreen ◄──► SignupScreen
              └── Authenticated   ──► Responsive Shell (NavigationBar / NavigationRail)
                                        ├── Genie (Dashboard)
                                        │     ├── NotificationsScreen
                                        │     ├── FamilyScreen
                                        │     ├── ProfileScreen
                                        │     └── ExpensesScreen ──► ReportsScreen
                                        ├── Shop (Shared/Personal List)
                                        │     └── PriceComparisonScreen
                                        ├── Pantry (Inventory & Stock Reminders)
                                        └── Home (Household Chores & Tasks)
```

---

## Database Structure

`AppDatabase` (`Source-Code/lib/services/app_database.dart`, Schema Version `2`) stores data atomically in `gg001_database.json` across structured collections:

| Table | Purpose | Key Fields |
| :--- | :--- | :--- |
| `users` | Registered user accounts | `name`, `email`, `salt`, `passwordHash` |
| `session` | Active signed-in session | `name`, `email` |
| `grocery_items` | Active & completed grocery items | `id`, `name`, `category`, `quantity`, `unit`, `estimatedPrice`, `isChecked`, `addedBy`, `isShared` |
| `shopping_lists` | Household shopping list metadata | `id`, `name`, `isShared` |
| `pantry_items` | Pantry/fridge/freezer inventory | `id`, `name`, `category`, `quantity`, `unit`, `minThreshold`, `location`, `expiryDate` |
| `expenses` | Recorded grocery expenses | `id`, `itemName`, `category`, `quantity`, `unit`, `totalCost`, `purchasedAt` |
| `purchase_history` | Historical restock/purchase log | `id`, `itemName`, `category`, `quantity`, `unit`, `totalCost`, `purchasedAt` |
| `family_members` | Household members & roles | `id`, `name`, `email`, `role`, `isPending` |
| `home_tasks` | Household chores & tasks | `id`, `title`, `room`, `isCompleted`, `priority`, `dueLabel` |
| `profile_settings` | User & household preferences | `householdName`, `currencySymbol`, `lowStockAlerts`, `budgetAlerts`, `preferDarkMode` |
| `meta` | Seed state & monthly budget | `seeded`, `budget` |

---

## Future Enhancements

- Cloud backend synchronization (Firebase / Supabase) for real-time multi-device family updates.
- Live supermarket price API integration and barcode/receipt OCR scanning.
- Push notifications for scheduled expiry reminders and budget thresholds.
- Meal planning module that auto-generates weekly grocery lists from recipes.
- Android release scaffold restoration to publish signed APK and AAB artifacts.
