# Changelog

All notable commit-by-commit progressions for this project are documented in this file (most recent first).

---

## [Prompt 23] - 2026-12-31 20:08:00 IST

- **Progression**: `1cf1cdb` --> `97fe627` --> `Prompt 23 (README)`
- **Commit Message**: `docs(readme): add complete GroceryGenie (GG-001) documentation`

### Progression Summary
Created comprehensive root README.md containing all required sections: App Name, App ID, Project Description, Domain, End Users, Main Features, Technologies Used, Installation Instructions, Application Screenshots, Technical Flow, Database Structure, and Future Enhancements.

### Keylogger Report
`setup/keylogger/Windows/logs/log.txt` exists in the repository; its contents were not read.
All changes in this commit were driven by Prompt 23 (README Documentation).

---

## [Prompt 22] - 2026-12-31 20:07:00 IST

- **Progression**: `4e6fc2c` --> `d753386` --> `Prompt 22 (Responsive)`
- **Commit Message**: `feat(responsive): add mobile, tablet, and extended desktop navigation breakpoints`

### Progression Summary
Added Responsive utility defining mobile (<600px), tablet (600–1024px), and desktop (>=1024px) breakpoints and max-width constraints.
Updated GroceryGenieApp shell to use bottom NavigationBar on mobile, compact NavigationRail on tablet, and extended NavigationRail on desktop.
Verified zero static analysis issues with flutter analyze.

### Keylogger Report
`setup/keylogger/Windows/logs/log.txt` exists in the repository; its contents were not read.
All changes in this commit were driven by Prompt 22 (Responsive Design).

---

## [Prompt 21] - 2026-12-31 20:06:00 IST

- **Progression**: `f385ede` --> `49adef5` --> `Prompt 21 (Validators)`
- **Commit Message**: `feat(security): add centralized Validators and input sanitization helpers`

### Progression Summary
Added centralized Validators utility for required text, email, password strength, positive quantities, currency amounts, and control-character sanitization.
Added validators_test.dart covering valid and invalid inputs.
Verified zero static analysis issues with flutter analyze.

### Keylogger Report
`setup/keylogger/Windows/logs/log.txt` exists in the repository; its contents were not read.
All changes in this commit were driven by Prompt 21 (Validation and Security).

---

## [Prompt 20] - 2026-12-31 20:05:00 IST

- **Progression**: `bae60b2` --> `4e6ca62` --> `Prompt 20 (AppDatabase)`
- **Commit Message**: `feat(database): add schema-versioned AppDatabase with typed tables and migrations`

### Progression Summary
Added AppDatabase (schema v2) with atomic writes, migrations, and explicit tables for users, grocery_items, shopping_lists, pantry_items, expenses, purchase_history, family_members, home_tasks, and meta.
Refactored StorageService to delegate all reads and writes to AppDatabase.
Added app_database_test.dart covering schema initialization and table persistence.
Verified zero static analysis issues with flutter analyze.

### Keylogger Report
`setup/keylogger/Windows/logs/log.txt` exists in the repository; its contents were not read.
All changes in this commit were driven by Prompt 20 (Database Integration).

---

## [bae60b2] - 2026-12-31 15:35:00 IST

- **Progression**: `718d7c5` --> `5da1d49` --> `bae60b2`
- **Old Commit Hash**: `5da1d49`
- **New Commit Hash**: `bae60b2`
- **Timestamp (IST)**: `2026-12-31 15:35:00 IST`
- **Commit Message**: `feat(profile): add profile management screen and household settings`

### Progression Summary
Added ProfileSettings model for household name, currency preference, notification toggles, and theme mode.
Added updateProfile and updateProfileSettings actions in GenieStore.
Created ProfileScreen for viewing/editing account information, preferences, and signing out, linked from DashboardScreen.
Added profile unit tests in genie_store_test.dart and verified zero flutter analyze issues.

### Keylogger Report
`setup/keylogger/Windows/logs/log.txt` exists in the repository; its contents were not read.
All changes in this commit were driven by Prompt 19 (Profile Management).
The commit updates 5 files across `Source-Code/lib/` and `Source-Code/test/`.

---

## [718d7c5] - 2026-12-31 15:02:00 IST

- **Progression**: `440b9ca` --> `8e4e238` --> `718d7c5`
- **Old Commit Hash**: `8e4e238`
- **New Commit Hash**: `718d7c5`
- **Timestamp (IST)**: `2026-12-31 15:02:00 IST`
- **Commit Message**: `feat(reports): add weekly and monthly spending reports with bar charts`

### Progression Summary
Created ReportsScreen featuring Weekly (7d) and Monthly (30d) SegmentedButton toggles.
Rendered custom green-and-white vertical bar charts for daily/weekly spending trends with zero extra chart package dependencies.
Added total spent, average purchase KPIs, and horizontal category breakdown progress bars.
Linked ReportsScreen from ExpensesScreen and verified zero flutter analyze issues.

### Keylogger Report
`setup/keylogger/Windows/logs/log.txt` exists in the repository; its contents were not read.
All changes in this commit were driven by Prompt 18 (Reports).
The commit updates 2 files under `Source-Code/lib/screens/`.

---

## [440b9ca] - 2026-12-31 15:00:00 IST

- **Progression**: `44179af` --> `47f0044` --> `440b9ca`
- **Old Commit Hash**: `47f0044`
- **New Commit Hash**: `440b9ca`
- **Timestamp (IST)**: `2026-12-31 15:00:00 IST`
- **Commit Message**: `feat(family): add household invites, roles, and family management screen`

### Progression Summary
Added FamilyMember model and FamilyRole enum (owner, editor, viewer) with permission helpers.
Added familyMembers, inviteFamilyMember, updateFamilyRole, and removeFamilyMember actions in GenieStore.
Created FamilyScreen for inviting members, adjusting roles, and viewing shared list activity count.
Linked FamilyScreen from DashboardScreen and verified zero flutter analyze issues.

### Keylogger Report
`setup/keylogger/Windows/logs/log.txt` exists in the repository; its contents were not read.
All changes in this commit were driven by Prompt 17 (Family Management).
The commit updates 4 files under `Source-Code/lib/`.

---

## [44179af] - 2026-12-31 14:58:00 IST

- **Progression**: `0454144` --> `eb8b0f6` --> `44179af`
- **Old Commit Hash**: `eb8b0f6`
- **New Commit Hash**: `44179af`
- **Timestamp (IST)**: `2026-12-31 14:58:00 IST`
- **Commit Message**: `feat(notifications): add low-stock, budget, and list update notifications`

### Progression Summary
Added AppNotification model and NotificationType enum covering lowStock, budget, shoppingList, and family alerts.
Added notification queue, unread count, mark-read, mark-all-read, and clear actions in GenieStore with budget alert triggers.
Created NotificationsScreen and added a badged bell button to DashboardScreen.
Verified zero static analysis issues with flutter analyze.

### Keylogger Report
`setup/keylogger/Windows/logs/log.txt` exists in the repository; its contents were not read.
All changes in this commit were driven by Prompt 16 (Notifications).
The commit updates 4 files under `Source-Code/lib/`.

---

## [0454144] - 2026-12-31 14:56:30 IST

- **Progression**: `f93ddcc` --> `b0e9f99` --> `0454144`
- **Old Commit Hash**: `b0e9f99`
- **New Commit Hash**: `0454144`
- **Timestamp (IST)**: `2026-12-31 14:56:30 IST`
- **Commit Message**: `feat(search-sort): add category search and 5 sorting options to shopping list`

### Progression Summary
Extended ShoppingListScreen search to match both item names and category labels.
Added PopupMenuButton sorting for Name (A–Z), Price (Low to High / High to Low), Quantity, and Category.
Preserved compatibility with scope (All/Shared/Personal) and category chip filters.
Verified zero static analysis issues with flutter analyze.

### Keylogger Report
`setup/keylogger/Windows/logs/log.txt` exists in the repository; its contents were not read.
All changes in this commit were driven by Prompt 15 (Search and Filter).
The commit updates 1 file: `Source-Code/lib/screens/shopping_list_screen.dart`.

---

## [f93ddcc] - 2026-12-31 14:55:00 IST

- **Progression**: `2014947` --> `a54b12b` --> `f93ddcc`
- **Old Commit Hash**: `a54b12b`
- **New Commit Hash**: `f93ddcc`
- **Timestamp (IST)**: `2026-12-31 14:55:00 IST`
- **Commit Message**: `feat(expenses): add expense tracking and purchase history screen`

### Progression Summary
Added recordExpense and removePurchaseRecord actions in GenieStore with full JSON persistence.
Created ExpensesScreen displaying recorded totals, category filter chips, purchase history list, and manual entry sheet.
Linked ExpensesScreen from the DashboardScreen Recent Purchases header.
Added unit tests in genie_store_test.dart and verified zero flutter analyze issues.

### Keylogger Report
`setup/keylogger/Windows/logs/log.txt` exists in the repository; its contents were not read.
All changes in this commit were driven by Prompt 13 (Expense Tracking).
The commit updates 4 files across `Source-Code/lib/` and `Source-Code/test/`.

---

## [2014947] - 2026-12-31 14:53:00 IST

- **Progression**: `694c10a` --> `fd5f686` --> `2014947`
- **Old Commit Hash**: `fd5f686`
- **New Commit Hash**: `2014947`
- **Timestamp (IST)**: `2026-12-31 14:53:00 IST`
- **Commit Message**: `feat(budget): add monthly budget warning/exceeded alerts and category totals`

### Progression Summary
Added budgetUsageRatio, isBudgetWarning (>=80%), isBudgetExceeded (>100%), and spendingByCategory getters in GenieStore.
Updated DashboardScreen Monthly Budget card to render visual warning and over-budget alert banners.
Added budget threshold unit test in genie_store_test.dart.
Verified zero static analysis issues with flutter analyze.

### Keylogger Report
`setup/keylogger/Windows/logs/log.txt` exists in the repository; its contents were not read.
All changes in this commit were driven by Prompt 12 (Monthly Budget).
The commit updates 3 files across `Source-Code/lib/` and `Source-Code/test/`.

---

## [694c10a] - 2026-12-31 14:51:30 IST

- **Progression**: `9418e71` --> `20d9d6c` --> `694c10a`
- **Old Commit Hash**: `20d9d6c`
- **New Commit Hash**: `694c10a`
- **Timestamp (IST)**: `2026-12-31 14:51:30 IST`
- **Commit Message**: `feat(prices): compare grocery prices across nearby sample stores`

### Progression Summary
Added PriceComparisonService with StoreQuote and ItemPriceComparison models across ValueGrocer, FreshMart, GreenBasket, and Corner Organics.
Added PriceComparisonScreen displaying the best basket deal, store totals, and per-item quote chips with savings.
Linked PriceComparisonScreen from the ShoppingListScreen app bar.
Added price_comparison_test.dart and verified zero flutter analyze issues.

### Keylogger Report
`setup/keylogger/Windows/logs/log.txt` exists in the repository; its contents were not read.
All changes in this commit were driven by Prompt 11 (Price Comparison).
The commit updates 4 files across `Source-Code/lib/` and `Source-Code/test/`.

---

## [9418e71] - 2026-12-31 14:49:30 IST

- **Progression**: `9616396` --> `613b7a1` --> `9418e71`
- **Old Commit Hash**: `613b7a1`
- **New Commit Hash**: `9418e71`
- **Timestamp (IST)**: `2026-12-31 14:49:30 IST`
- **Commit Message**: `feat(reminders): add stock reminders for low and expiring pantry items`

### Progression Summary
Added StockReminder model and GenieStore stockReminders getter with dismissReminder support.
Flagged low-stock, expiring-soon, and expired pantry items with urgency metadata.
Added a Stock Reminders banner card on PantryScreen with one-tap Restock to the shopping list.
Added stockReminders unit test in genie_store_test.dart and verified zero flutter analyze issues.

### Keylogger Report
`setup/keylogger/Windows/logs/log.txt` exists in the repository; its contents were not read.
All changes in this commit were driven by Prompt 10 (Stock Reminder).
The commit updates 4 files across `Source-Code/lib/` and `Source-Code/test/`.

---

## [9616396] - 2026-12-31 14:48:00 IST

- **Progression**: `fd8836e` --> `534e28b` --> `9616396`
- **Old Commit Hash**: `534e28b`
- **New Commit Hash**: `9616396`
- **Timestamp (IST)**: `2026-12-31 14:48:00 IST`
- **Commit Message**: `feat(suggestions): suggest groceries from buying patterns and low stock`

### Progression Summary
Added SmartSuggestion model representing recommended grocery items with reason text and suggested quantity.
Added smartSuggestions getter in GenieStore ranking low-stock pantry items and repeat/recent purchases.
Updated DashboardScreen Suggested Items cards to display suggestion reasoning, estimated unit price, and one-tap add.
Added smartSuggestions unit test in genie_store_test.dart and verified zero flutter analyze issues.

### Keylogger Report
`setup/keylogger/Windows/logs/log.txt` exists in the repository; its contents were not read.
All changes in this commit were driven by Prompt 9 (Smart Suggestions).
The commit updates 4 files across `Source-Code/lib/` and `Source-Code/test/`.

---

## [fd8836e] - 2026-12-31 14:46:00 IST

- **Progression**: `1127e3a` --> `2691794` --> `fd8836e`
- **Old Commit Hash**: `2691794`
- **New Commit Hash**: `fd8836e`
- **Timestamp (IST)**: `2026-12-31 14:46:00 IST`
- **Commit Message**: `feat(shared-list): add family shared shopping list scope and toggle`

### Progression Summary
Added sharedGroceryItems getter and toggleItemShared action in GenieStore with family member attribution (addedBy).
Updated ShoppingListScreen with All/Shared/Personal SegmentedButton filter and shared-item indicator subtitles.
Added a "Share with family" switch in the add/edit item bottom sheet.
Added shared list unit test in genie_store_test.dart and verified zero flutter analyze issues.

### Keylogger Report
`setup/keylogger/Windows/logs/log.txt` exists in the repository; its contents were not read.
All changes in this commit were driven by Prompt 8 (Shared Shopping List).
The commit updates 3 files across `Source-Code/lib/` and `Source-Code/test/`.

---

## [1127e3a] - 2026-12-31 14:44:30 IST

- **Progression**: `27154f0` --> `2afbbab` --> `1127e3a`
- **Old Commit Hash**: `2afbbab`
- **New Commit Hash**: `1127e3a`
- **Timestamp (IST)**: `2026-12-31 14:44:30 IST`
- **Commit Message**: `feat(groceries): add edit/view/delete CRUD and 6 standard categories`

### Progression Summary
Standardized grocery categories in AppConstants to Vegetables, Fruits, Dairy, Snacks, Beverages, and Household Essentials.
Added updateGroceryItem in GenieStore and edit/delete actions inside ShoppingListScreen with a reusable add/edit bottom sheet.
Added addedBy and isShared fields on GroceryItem in preparation for shared household lists.
Updated genie_store_test.dart to cover editing and restocking items and verified zero flutter analyze issues.

### Keylogger Report
`setup/keylogger/Windows/logs/log.txt` exists in the repository; its contents were not read.
All changes in this commit were driven by Prompts 7 and 14 (Grocery List CRUD and Categories).
The commit updates 5 files across `Source-Code/lib/` and `Source-Code/test/`.

---

## [27154f0] - 2026-12-31 14:22:00 IST

- **Progression**: `c44a5a2` --> `1d059a4` --> `27154f0`
- **Old Commit Hash**: `1d059a4`
- **New Commit Hash**: `27154f0`
- **Timestamp (IST)**: `2026-12-31 14:22:00 IST`
- **Commit Message**: `feat(dashboard): show grocery lists, monthly budget, recent purchases, and suggested items`

### Progression Summary
Added PurchaseRecord model and recentPurchases persistence in StorageService and GenieStore.
Updated DashboardScreen with dedicated Monthly Budget, Grocery Lists, Recent Purchases, and Suggested Items cards.
Automatically records new PurchaseRecord entries whenever checked grocery items are restocked to the pantry.
Updated store and widget tests and verified zero flutter analyze issues.

### Keylogger Report
`setup/keylogger/Windows/logs/log.txt` exists in the repository; its contents were not read.
All changes in this commit were driven by the user's Dashboard request.
The commit updates 6 files across `Source-Code/lib/` and `Source-Code/test/`.

---

## [c44a5a2] - 2026-12-31 13:08:00 IST

- **Progression**: `b8f6665` --> `66bef13` --> `c44a5a2`
- **Old Commit Hash**: `66bef13`
- **New Commit Hash**: `c44a5a2`
- **Timestamp (IST)**: `2026-12-31 13:08:00 IST`
- **Commit Message**: `feat(auth): implement salted SHA-256 auth, AuthGuard, and logout`

### Progression Summary
Added AuthService and AuthUser with salted 1,000-round SHA-256 password hashing, constant-time comparison, and session persistence.
Added AuthGuard to protect all main Grocery Genie pages (Genie, Shop, Pantry, Home) behind an active session.
Wired form validation, password strength checks, inline auth error banners, and a Dashboard logout button.
Added auth_service_test.dart and updated login, signup, and widget tests; verified zero flutter analyze issues.

### Keylogger Report
`setup/keylogger/Windows/logs/log.txt` exists in the repository; its contents were not read.
All changes in this commit were driven by the user's Authentication request.
The commit updates 13 files across `Source-Code/lib/` and `Source-Code/test/`.

---

## [b8f6665] - 2026-12-31 13:04:00 IST

- **Progression**: `e574d26` --> `3b2800d` --> `2799eea` --> `b8f6665`
- **Old Commit Hash**: `2799eea`
- **New Commit Hash**: `b8f6665`
- **Timestamp (IST)**: `2026-12-31 13:04:00 IST`
- **Commit Message**: `feat(auth): add Login and Registration pages with validation and tests`

### Progression Summary
Added a green-and-white LoginScreen with email/password validation, show/hide password toggle, forgot password dialog, and login button.
Added a matching SignupScreen with full name, email, password, confirm password fields, and password-match validation.
Wired seamless navigation between Login and Registration in GroceryGenieApp before entering the main dashboard.
Added widget tests in login_screen_test.dart and signup_screen_test.dart and verified zero flutter analyze issues.

### Keylogger Report
`setup/keylogger/Windows/logs/log.txt` exists in the repository; its contents were not read.
All changes in this commit were driven by the user's Login Page and Registration Page requests.
The commit updates 6 files under `Source-Code/lib/` and `Source-Code/test/`.

---

## [7fe045d] - 2026-12-31 12:45:00 IST

- **Progression**: `a95a8d8` --> `7fe045d`
- **Old Commit Hash**: `a95a8d8`
- **New Commit Hash**: `7fe045d`
- **Timestamp (IST)**: `2026-12-31 12:45:00 IST`
- **Commit Message**: `feat(app): build Grocery Genie (GG-001) with green-and-white responsive UI`

### Progression Summary
Replaced the RainWater template with the Grocery Genie (GG-001) smart grocery shopping and home management application.
Added models, local JSON storage service, and ChangeNotifier state store for grocery lists, pantry stock, and home tasks.
Designed a green-and-white Material 3 theme with responsive NavigationBar/NavigationRail and dashboard KPI cards.
Added unit and widget tests covering store operations and tab navigation, and verified zero static analysis issues.

### Keylogger Report
`setup/keylogger/Windows/logs/log.txt` exists in the repository; its contents were not read.
All changes in this commit were driven by the user's Grocery Genie (GG-001) build and UI design prompts.
The commit covers 25 changed files under `Source-Code/` including app configuration, screens, models, and tests.

---

## [a2b4a70] - 2026-12-10 23:51:22 IST

- **Progression**: `a46535e` --> `57bde24` --> `a2b4a70`
- **Old Commit Hash**: `a46535e`
- **New Commit Hash**: `a2b4a70`
- **Timestamp (IST)**: `2026-12-10 23:51:22 IST`
- **Commit Message**: `chore(template): single-copy agent layout and 5-step build prompt`

### Progression Summary
Removed the duplicate root .agents/, keylogger/ and .opencode/commands copies so setup/ is the single home for the agent.
Added a root opencode.json that registers the nested skill, loads setup/AGENTS.md and defines /commit from setup/COMMIT_COMMAND.md.
Renamed the app folder SRC/ to Source-Code/ and rewrote PROMPT.md as a five-step build plan with commit checkpoints, screenshots, APK and AAB output.
Deleted the 53.63 MB apk/app-release.apk artifact and repointed setup docs, SKILL.md and update_changelog.py to setup/ paths.

### Keylogger Report
setup/keylogger/Windows/logs/2026-12-10__22-20-26.log (6.8 KB) covers this session in VS Code on application-02.
It records the OpenCode chat asking which files matter, the request to stop duplicating the agent, and the SRC to Source-Code rename.
It also shows edits to PROMPT.md, README.md and COMMIT_COMMAND.md, plus typing /commit.
A newer log, 2026-12-10__23-00-00.log, is empty, and no root keylogger/ logs exist because that folder was removed.

---

## [a46535e] - 2026-12-10 22:34:40 IST

- **Progression**: `None (Initial Commit)` --> `a46535e`
- **Old Commit Hash**: `None (Initial Commit)`
- **New Commit Hash**: `a46535e`
- **Timestamp (IST)**: `2026-12-10 22:34:40 IST`
- **Commit Message**: `first commit on the opencode`

### Progression Summary
Added the commit-progression-changelog-builder skill and the /commit slash command.
Documented the mandatory two-commit changelog workflow in AGENTS.md and PROMPT.md.
Promoted the keylogger to keylogger/ with logs/.gitkeep tracked and binaries/logs ignored.
Captured the initial project template (docs, assets, APK) in the repository's first commit.

### Keylogger Report
keylogger/Windows/logs/ contains only .gitkeep; no promoted-keylogger .log exists for this session.
The active keylogger is klog_main.exe (pid 11636) running from setup/keylogger/Windows/, writing to setup logs.
Its newest log, 2026-12-10__22-20-26.log, records the VS Code edits and git add/commit typing behind this commit.
No root-path keylog matched this commit; start the promoted keylogger/Windows copy to populate that folder.

---
