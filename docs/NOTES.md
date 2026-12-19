# Notes: README, screenshots and portfolio export

## Assumptions (fields left empty in the prompt)

- Project type: mobile app (Flutter, Android only).
- Pitch: "Android app that keeps calendar events and tasks in one place, fully offline."
- Main screens: Today, month view, day view, tasks, task checklist, quick add, stats, Today in light theme.
- README language: English. The previous Portuguese README is kept as `docs/README.old.md`.
- Dark theme is the default in the screenshots (it is the app's default); one light screenshot.
- The README hero uses an `<img width="320">` tag instead of `![]()`: a full-width phone screenshot is too tall on GitHub.

## How the demo data is loaded

- `docs/demo-seed/build_demo_db_test.dart` builds a fresh `trilho.db` on the computer, using the app's own
  repositories, with fictional data (22 open tasks, about 80 completed in the last 5 weeks, 15 events).
  Dates are relative to the day it runs, and "now" is fixed at 10:30.
- `docs/screenshots/capture.sh` copies that file into the debug build on an **emulator only**
  (`run-as`, refuses to run if `ro.kernel.qemu` is not 1), sets the emulator clock to 10:30 and the
  status bar demo mode, and takes the screenshots with `adb exec-out screencap`.
- Nothing is added to the app code or to the release build. Emulator used: AVD `trilho_demo`
  (Pixel 7, Android 35, Google APIs x86_64).

## Personal data and secrets scan

Paths found (no secret is copied here):

- `android/app/build.gradle.kts`: package id `com.bernardopatriarca.trilho` (owner name; not shown on screen)
  and the test keystore password, which is public on purpose.
- `android/app/trilho-teste.keystore`: test signing key, committed on purpose (see `LEIAME-RELEASE.md`).
- `LEIAME-RELEASE.md`, `.github/workflows/apk.yml`: mention of secrets by name only (`TRILHO_KEYSTORE_*`), no values.
- No real emails, phones, CPF/CNPJ, addresses or API keys in code, seeds, fixtures or assets.
  The app's built-in seed only has category names and a grocery list template.
- `android/key.properties` (real release key) does not exist locally and is in `.gitignore`.

## Known issues seen on screen

- Fixed after the first capture: week view task blocks had no title, and the task form wrapped the
  date ("18/12/2 026"). The day view screenshot (`03-agenda-day.png`) still shows the old task band.

## Portfolio export

- The screenshots are 1080 px wide (Pixel 7 emulator), so the large WebP is `-1080.webp` instead of
  `-1600.webp`: upscaling would add size without detail. The small one is `-800.webp` as asked.
- `cover-1200x750.webp` puts three screens (month, today, tasks) on a green gradient.
