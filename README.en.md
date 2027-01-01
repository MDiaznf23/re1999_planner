# RE:1999 Daily Farming Planner

[Bahasa Indonesia](README.md) · **English**

An Android app for planning daily farming in Reverse: 1999. Limited events, personal goals and character upgrades all go into one daily task list.

## How it works (v3)

Everything shares **one energy pool**: events, personal goals, free routines and characters.

### 4 tabs
- **Planner**: the Kornblume Planner web inside the app. Pick an arcanist → Calculate →
  **Add to Planner**, and the character goes straight into your daily tasks, no files needed.
  If the character already exists, its plan is updated (stock & today's checks stay safe).
- **Today**: the combined task list + an energy bar. Tap = done, long-press = set the number
  of runs (− / +, or "Skip today"). A big "Mark all done" button. Every action can be
  undone with the UNDO button.
- **Progress**: character progress (estimated finish date), materials, events, goals.
  Tap any number to "+ Add" stock (e.g. you got a bonus) or set the total.
- **Manage**: a **What you're chasing** list (grouped Characters / Events / Personal, with
  progress), one **＋ Add a goal** button ("What do you want to chase?": Character, Event coins,
  Material, Something else), settings and backup. Reached goals move to **Done** and come back
  by themselves if stock drops again. The ⋮ menu on each goal: **⭐ Make priority** (chased first
  after events), Delete. Activities and the raw stock list live under **Advanced**.

### How energy is split
1. Free activities (0 energy) count as income, including for the days ahead.
2. Events (resources with an end date) get *just enough*: what is missing is spread evenly
   until the end date. Can be switched to All-in.
3. Leftover energy goes to characters, then personal goals (the order can be swapped in Settings).
4. Skipping a day creates no debt: the plan is recalculated the next day.
5. If you only manage some runs, the leftover energy automatically goes to other tasks.

### Item stock & Recalculate
**Progress → Fill in item stock**: one screen with every item your characters & goals need,
crafting ingredients included (e.g. Bifurcated Skeleton). Tap a number and enter what you have
in game. When you leave, the app offers **Recalculate**: each character's target + your stock
go to the web planner inside the app, GLPK recalculates (same as Kornblume), and the plans are
updated. Stock is used in priority order (⭐ first), so it is never counted twice. The math runs
on the phone; internet is only needed to load the planner page. Characters added before v3.11
need to be added again once from the Planner tab so their target is saved.

### Limited events & patch schedule
**Manage → Add a goal → Event coins**: name, coins (more than one type is fine) +
target, stages (energy & coins per run). The end date fills in automatically from the
patch schedule (patch end − 3 days, or end of phase 1). Finished events can be
**Reused** for the next patch (same numbers, stock starts at 0).

The patch schedule comes from `data/patches.json` on the web (cached for offline use).
Pattern: 42 days per patch, phase 2 on day 21. The Today tab shows the current version & phase.

### Material savings & Pneuma
**Manage → Add a goal → Material**: pick a material (Thoughts in Entirety included), enter an amount;
the most efficient stage is picked automatically from the web's stage data
(`data/stages.json`, same as Kornblume). Its stock is **shared with character stock**:
the target = character needs + savings, so energy is never counted twice. Direct drops
only; for materials that need crafting, use a character plan.

**Pneuma Analysis** template: In-Depth (free 2x/day: 5 Thoughts in Entirety +
9 Thought Element) and VII (25 energy: 2 Thoughts in Entirety).

Old hand-made activities that have a standard version (e.g. "Starfall Locale - 6")
are flagged on the Activities screen and can be converted with one tap; old stock moves along.

### ▶ Play & notifications (Android)
- **▶ Play** on the Today tab → **Play on this phone** (opens the Play Store version of
  Reverse: 1999) or **Play on PC** (see below). In notification mode, a **guide** notification shows your
  tasks one by one with **✓ Done**, **Skip** and **Stop** buttons, so you don't have to switch
  back to the app. The buttons work even when the app is closed.
- **Floating bubble** (default): a small bubble showing how many tasks are left floats over the
  game. Tap it → a **list** of all unfinished tasks (scrollable, next task highlighted, tap to
  check off), or **one at a time** with a **✓ Done** button (choose in Settings). **—** minimizes
  it. The bubble can be placed anywhere and remembers its position, hides itself while the app is
  open, and disappears once every task is done. It needs the **"Display over other apps"** permission (asked
  once). You can switch to notifications in **Settings → Notifications → Guide during ▶ Play**.
  While the bubble is showing, Android still shows one short notification (required by the system).
- **Play on PC** opens a big checklist screen: all of today's tasks, progress, and the phone
  screen stays on while it's open (your phone becomes a second screen next to the keyboard).
- When you come back to the app, it asks **"Did you finish everything?"** if tasks are left.
- **Manage → Settings → Notifications**: a reminder 2 hours before reset (only if tasks are
  left) and event reminders every day from 4 days before until the last day (they stop once the
  target is reached). Notification permission is only requested when you turn a feature on.
- **Battery guide**: steps per phone brand (Xiaomi/Redmi/POCO, Samsung, OPPO/realme/OnePlus,
  vivo/iQOO, Huawei/Honor, Infinix/Tecno/itel) so the system doesn't kill notifications, plus a
  **Send test** button.

### Language
The app is available in **Indonesian** (main) and **English**. The default is **Auto**:
it follows the phone's language (an Indonesian phone → Indonesian, anything else → English).
You can choose manually in **Manage → Settings → Language** (Auto / Indo / Eng).
The Planner tab (web) switches language too, and so does number formatting (1.234 vs 1,234).

### Resource types
| Type | What makes it one |
|---|---|
| Event | has an end date |
| Personal goal | target > 0, no date |
| Tracked | target 0 (stock only) |

### Importing characters
The main way is the **Planner** tab (needs internet). Offline fallback: open
[Kornblume Data Json Planner](https://mdiaznf23.github.io/kornblume_planner_json_data/)
in a browser, **Save JSON…**, then **Manage → Advanced → Import from JSON file**.
There is no limit on the number of characters. The web address is set in `lib/config.dart`.

### Backup & moving phones
**Manage → Save backup** saves all data to one file (`r1999_cadangan_DATE.json`):
characters, stock, events, activities, savings, history and settings. On a new phone (or after
reinstalling), choose **Manage → Restore backup**. You can still undo a restore with the
UNDO button right after. Old "config backup" files can be restored with the same button too
(they only replace events & activities).

> Since v3.9 the app's package name is `com.mdiaznf.r1999planner` (previously `com.example.re1999_sdk`).
> Android treats it as a new app: install it, set up permissions again, then remove the old app.

### Upgrading from 2.x
Old data (Module 1 & Module 2) is moved over automatically the first time the app opens:
stock, characters, today's progress and history. Resources whose name contains "event"
become Events ending on the old patch end date. The old data stays on the phone as a backup.

> Keep your data: install new versions as an update (`adb install -r app-release.apk`
> or tap the APK). Don't uninstall first, that deletes the data.

## Development

```
flutter pub get
flutter analyze
flutter test        # tests for the planning engine, migration, schedule, language, backup
```

## Installation

### Download the APK

Download the APK from this repository's Releases page and install it on your Android device. Enable "Install from unknown sources" in Android settings if asked.

### Build from source

Requirement: the Flutter SDK is installed.

```
git clone <this-repo-url>
cd re1999_sdk
flutter pub get
flutter build apk --release
```

The APK is at:

```
build/app/outputs/flutter-apk/app-release.apk
```

### Signing key (for APKs you share)

Without your own key, the release APK is signed with the debug key, which differs on every
computer. So other people can always install updates, create a key once:

```
keytool -genkey -v -keystore ~/keys/r1999.jks -keyalg RSA -keysize 2048 -validity 10000 -alias r1999
```

Then create `android/key.properties` (already ignored by git, never commit it):

```
storeFile=/home/NAME/keys/r1999.jks
storePassword=YOUR_PASSWORD
keyAlias=r1999
keyPassword=YOUR_PASSWORD
```

Keep the `.jks` file and its password somewhere safe (e.g. also in your private cloud). If it's
lost, the next update can't be installed over the old version and every user has to reinstall.
Without `key.properties`, release builds still work using the debug key.

## Code layout

- `lib/models/planner_state_model.dart` — one state for everything (settings, resources, activities, characters, daily progress, history)
- `lib/logic/today_planner.dart` — the daily planning engine (pure Dart, tested in `test/`)
- `lib/logic/migration.dart` — data migration from 2.x
- `lib/logic/character_plan_parser.dart` — parses JSON from the web planner
- `lib/logic/patch_schedule.dart` — patch schedule (same as `src/lib/patchSchedule.js` on the web)
- `lib/logic/event_ops.dart` — limited events: list, save, copy, delete
- `lib/logic/katalog.dart` — web stage data: best stage per material, name matching
- `lib/logic/target_material_ops.dart` — material savings, converting old activities, Pneuma template
- `lib/logic/karakter_ops.dart` — add / update plan / delete characters
- `lib/l10n/teks.dart` — every app text in two languages (`TeksId` & `TeksEn`). If a text is
  missing a translation, the app won't build, so nothing gets left behind.
- `lib/l10n/konteks.dart` — `context.tx` to get texts in a screen
- `lib/logic/hitung_ulang.dart` — Item stock list, Recalculate request & applying results
- `lib/logic/cadangan.dart` — full backup (save / restore all data)
- `lib/logic/pengingat.dart` — reminder schedule & the task shown by the guide notification
- `lib/overlay/bubble_app.dart` + `lib/services/bubble_service.dart` — floating bubble (`overlayMain` engine in `main.dart`)
- `lib/services/notif_service.dart` — notifications (guide, reminders, buttons while the app is closed)
- `lib/services/sistem_service.dart` + `MainActivity.kt` — opening the game, phone brand, battery settings
- `lib/providers/planner_provider.dart` — one provider: checks, undo, stock, import, etc.
- `lib/screens/` — `today_screen`, `progress_screen`, `kelola_screen`, `onboarding_screen`, etc.

## License

MIT LICENSE
