# Technical Specification Document

## Daily Habit Tracker (MVP)

- **Version:** 1.0
- **Platform:** Flutter (Android & iOS)
- **Scope:** Simple MVP for learning Flutter architecture and AI-assisted development with Claude.

---

## 1. Project Overview

### Purpose

Daily Habit Tracker helps users build positive habits by allowing them to create habits and mark them as completed each day.

The application focuses on simplicity and offline-first functionality.

### Goals

- Allow users to create habits.
- Track daily completion status.
- Display current streaks.
- Store data locally.
- Provide a clean and responsive user experience.

### Non-Goals (Out of Scope for MVP)

- Authentication.
- Cloud sync.
- Social sharing.
- Habit groups.
- Advanced analytics.
- Widgets.
- Wearable support.

---

## 2. Functional Requirements

### FR-1: View Habits

**Description**

User can view all active habits.

**Acceptance Criteria**

- Habit list is displayed on the home screen.
- Empty state appears when no habits exist.

### FR-2: Create Habit

**Description**

User can create a new habit.

**Inputs**

- Habit Name (required)

**Validation**

- Name cannot be empty.
- Name length ≤ 50 characters.

**Acceptance Criteria**

- New habit appears immediately in the list.

### FR-3: Edit Habit

**Description**

User can edit an existing habit name.

**Acceptance Criteria**

- Updated name is reflected instantly.
- Existing history remains unchanged.

### FR-4: Delete Habit

**Description**

User can remove a habit.

**Acceptance Criteria**

- Habit is permanently removed.
- Completion history is removed.

### FR-5: Daily Completion

**Description**

User can mark a habit as completed for today.

**Acceptance Criteria**

- Habit can be toggled between completed and not completed.
- Status is saved locally.
- UI updates immediately.

### FR-6: Streak Calculation

**Description**

System calculates consecutive completed days.

**Rules**

- Completing today after yesterday increases streak.
- Missing a day resets streak.

**Acceptance Criteria**

- Current streak is displayed for each habit.

---

## 3. User Stories

### US-1

As a user, I want to create a habit, so that I can track it daily.

### US-2

As a user, I want to mark a habit as completed, so that I can build consistency.

### US-3

As a user, I want to see my streak, so that I stay motivated.

### US-4

As a user, I want to edit or delete habits, so that my list remains organized.

---

## 4. Application Architecture

### Architecture Style

Clean Architecture

```
lib/
│
├── core/
│   ├── constants/
│   ├── errors/
│   └── utils/
│
├── features/
│   └── habits/
│       ├── data/
│       │   ├── models/
│       │   ├── datasources/
│       │   └── repositories/
│       │
│       ├── domain/
│       │   ├── entities/
│       │   ├── repositories/
│       │   └── usecases/
│       │
│       └── presentation/
│           ├── widgets/            # widgets shared by several screens
│           ├── home/
│           │   ├── cubit/          # HomeCubit, HomeState, HomeIntent
│           │   └── view/           # HomeScreen and its own widgets
│           ├── add_habit/
│           │   ├── cubit/          # AddHabitCubit, AddHabitState, AddHabitIntent
│           │   └── view/
│           └── edit_habit/
│               ├── cubit/          # EditHabitCubit, EditHabitState, EditHabitIntent
│               └── view/
│
└── main.dart
```

---

## 5. State Management

### Solution

Flutter Bloc (Cubit) for feature state, plus `provider` for simple view models / global app-level state (e.g. theme mode, locale) that doesn't need Bloc's event/state ceremony.

### One Cubit per Screen

Each screen has its own directory under `presentation/` with a `cubit/` and a `view/`.

| Cubit            | Screen        | Responsibilities                                                                                                     |
|------------------|---------------|----------------------------------------------------------------------------------------------------------------------|
| `HomeCubit`      | Home          | Load habits, toggle completion, delete habit, show streaks, refresh on app resume and when the day changes (Rule 5) |
| `AddHabitCubit`  | Add Habit     | Create a habit (validation, unique name)                                                                             |
| `EditHabitCubit` | Edit Habit    | Load the habit by id, rename it (validation, unique name)                                                            |

### MVI Pattern

Cubits follow MVI (Model–View–Intent):

- **Intent**: the view triggers every action by sending an intent (a sealed `XIntent` class) to the cubit's single public method, `onIntent`.
- **Model**: the cubit handles each intent in a private handler and emits a new immutable state.
- **View**: the screen renders the state and reacts to one-shot UI events (snackbars, navigation).

### States

Each cubit has one immutable state class holding a `BaseState<T>` field (status initial/loading/success/failure, data, failure) per action, e.g. `HomeState.load`, `AddHabitState.save`.

---

## 6. Data Storage

### Local Database

Hive CE (Community Edition fork of Hive, more actively maintained)

**Reason**

- Lightweight
- Fast
- Works offline
- Flutter-friendly

### Habit Entity

```
Habit
├── id
├── name
├── createdAt
└── completedDates
```

### Fields

| Field          | Type         |
|----------------|--------------|
| id             | String       |
| name           | String       |
| createdAt      | DateTime     |
| completedDates | `List<Date>` |

### App Settings & Sensitive Data

`flutter_secure_storage` (separate from Hive CE, which only stores habit data):

- Persists app-level settings (theme mode, selected language) across restarts — backs `ThemeManager`/`LocaleManager`.
- Reserved for future sensitive data (e.g. a PIN/passcode app lock) — not implemented in the MVP, but the storage layer is in place for it.

---

## 7. Business Rules

### Rule 1

Habit names must be unique.

### Rule 2

A habit can only have one completion record per day.

Example:

```
2026-07-29 ✅
2026-07-29 ✅
```

Should be stored only once.

### Rule 3

Dates should be normalized.

Example:

```
2026-07-29 09:00
2026-07-29 18:00
```

Stored as:

```
2026-07-29
```

### Rule 4

Current streak counts consecutive completed days backward until a missed day is found.

Today is a grace day: if today is not completed yet, counting starts from yesterday, because today isn't missed until it ends. Checking today extends the streak by 1, and unchecking it returns the streak to the count up to yesterday.

Example 1 (today completed):

```
Today       ✅
Yesterday   ✅
2 days ago  ✅
3 days ago  ❌
```

Result: `Current Streak = 3`

Example 2 (today not completed yet):

```
Today       ⬜
Yesterday   ✅
2 days ago  ✅
3 days ago  ✅
4 days ago  ❌
```

Result: `Current Streak = 3` (shown as "3-day streak · Until yesterday")

Example 3 (yesterday missed):

```
Today       ⬜
Yesterday   ❌
```

Result: `Current Streak = 0`

### Rule 5

Nothing is reset when a day ends. "Completed today" is derived: a habit is checked if today's date is in its `completedDates`. On a new day, every habit shows as unchecked, the daily progress shows 0, and streaks follow Rule 4.

The home screen must recalculate when the date changes:

- When the app returns to the foreground (`AppLifecycleState.resumed`) and the date differs from the last load, reload habits.
- While the app is open, schedule a refresh at the next local midnight.

Example: the app is open at 23:59 with "Read 10 pages" checked. At 00:00 the row becomes unchecked, shows "7-day streak · Until yesterday", and the progress card shows "0 of N completed".

---

## 8. UI Specification

### Screen 1: Home Screen

**Components**

- AppBar
- "Today" header with the current date
- Daily progress card ("X of N completed" + progress bar)
- Habit list
- Swipe hint ("Swipe a habit to edit or delete")
- Floating Action Button (extended, "Add habit")
- Empty state

**Habit Item**

```
---------------------------------
Read Books

🔥 Streak: 5

[✓]
---------------------------------
```

**Actions**

- Tap checkbox → toggle completion.
- Swipe habit item (via `flutter_slidable`) → reveal **Edit** and **Delete** action buttons.
  - Tap **Edit** → navigate to Add/Edit Habit screen.
  - Tap **Delete** → remove habit (with confirmation).

### Screen 2: Add/Edit Habit

**Components**

```
Habit Name

[________________]

[Save]
```

**Validation**

- Required field.
- Max length 50.

---

## 9. Navigation

Navigation is handled with **`go_router`**, using declarative, named routes.

```
/                 → Home Screen
/habit/add        → Add Habit Screen
/habit/:id/edit    → Edit Habit Screen
```

- Home Screen navigates to Add/Edit Habit Screen via `context.push(...)`.
- Add/Edit Habit Screen returns to Home Screen via `context.pop()`.

---

## 10. Error Handling

### Storage Failure

Display:

> Something went wrong.
> Please try again.

### Empty Habit Name

Display:

> Habit name is required.

---

## 11. Dependencies

| Package                  | Purpose                                                     |
|--------------------------|-------------------------------------------------------------|
| `flutter_bloc`           | State management (Cubit) for feature state                  |
| `provider`               | Simple view models / global app-level state (theme, locale) |
| `equatable`              | Value equality for states/entities                          |
| `hive_ce`                | Local database (Hive CE fork)                               |
| `hive_ce_flutter`        | Hive CE integration with Flutter                            |
| `path_provider`          | Resolving local storage paths for Hive                      |
| `uuid`                   | Generating unique habit IDs                                 |
| `go_router`              | App navigation and routing                                  |
| `flutter_slidable`       | Swipe-to-edit / swipe-to-delete on habit list items         |
| `get_it`                 | Service locator for dependency injection                    |
| `injectable`             | Code generation for `get_it` DI registration                |
| `flutter_localizations`  | Flutter SDK localization delegates                          |
| `intl`                   | Date/number formatting used by generated `AppLocalizations` |
| `flutter_secure_storage` | App settings (theme, language) and future sensitive data    |

---

## 12. Theme

Material Design 3

### Light Theme

- Primary: Blue
- Success: Green
- Background: White

### Dark Theme

- Primary: Blue
- Background: Dark Gray

---

## 13. Localization

Flutter's official **gen-l10n** codegen, not a third-party i18n package.

- ARB source files under `lib/l10n/` (`app_en.arb` as the template locale).
- `l10n.yaml` at project root configures `gen-l10n` (output dir, template file).
- Generates `AppLocalizations` — accessed via `AppLocalizations.of(context)!`.
- App and MaterialApp wired with `AppLocalizations.localizationsDelegates` and `AppLocalizations.supportedLocales`.
- MVP ships with `en` only; structure supports adding locales later without code changes.

---

## 14. MVP Success Criteria

The MVP is considered complete when:

- ✅ User can create a habit.
- ✅ User can edit a habit.
- ✅ User can delete a habit.
- ✅ User can mark today's completion.
- ✅ Current streak is calculated correctly.
- ✅ Data persists after app restart.
- ✅ Works completely offline.

### Suggested Development Order

1. Setup project structure.
2. Configure Hive CE.
3. Create Habit model/entity.
4. Implement local datasource.
5. Implement repository.
6. Create use cases.
7. Implement each screen's cubit.
8. Build Home Screen.
9. Build Add/Edit Screen.
10. Add streak calculation.
11. Add validations.
12. Test persistence and edge cases.

---

_This specification is intentionally small but realistic, making it an excellent foundation for practicing Clean Architecture, Bloc, Hive CE, and Claude-driven Flutter development._
