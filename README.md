# Trilho

Android app that keeps calendar events and tasks in one place, fully offline.

<img src="docs/screenshots/01-today.png" alt="Today screen with progress, agenda and tasks" width="320">

## Download

[Download the APK](https://github.com/BernardoPatriarca/trilho/releases/latest/download/app-arm64-v8a-release.apk) (Android 8.0+, arm64, about 21 MB). Other builds, including a universal APK, are on the [releases page](https://github.com/BernardoPatriarca/trilho/releases/latest).

It is not on the Play Store: on the first install Android asks you to allow installs from your browser. The APK is signed with a test key.

## Features

- See today's events, tasks and overdue items on one screen
- Plan in month, week, day or list view, with recurring events
- Add tasks or events in plain Portuguese: `Buscar exames segunda 9h @saude !2`
- Track checklists, tags, priorities, reminders and durations per task
- See stats for 7, 30 or 90 days: completed tasks, on-time rate, streaks
- Back up to JSON, export events to `.ics`, lock with a PIN

## Tech stack

- **App:** Flutter (Dart 3.14), Riverpod 3, go_router 18
- **Storage:** SQLite via sqflite, versioned migrations
- **Android:** min SDK 26, local notifications, no INTERNET permission
- **CI:** GitHub Actions builds and publishes the APKs

## Screenshots

| | |
|---|---|
| ![Month calendar with event dots](docs/screenshots/02-agenda-month.png) | ![Day view timeline](docs/screenshots/03-agenda-day.png) |
| Month view | Day view |
| ![Task list grouped by due date](docs/screenshots/04-tasks.png) | ![Task checklist with quantities](docs/screenshots/05-task-checklist.png) |
| Tasks | Checklist |
| ![Quick add recognizing date, time, category and priority](docs/screenshots/06-quick-add.png) | ![Weekly stats](docs/screenshots/07-stats.png) |
| Quick add | Stats |
| ![Today screen in light theme](docs/screenshots/08-today-light.png) | |
| Light theme | |

## Running locally

```bash
flutter pub get
flutter test
flutter run
```

Demo data: `docs/demo-seed/` (no login; data lives on the device). Screenshots are retaken with `docs/screenshots/capture.sh` on an emulator.

## Notes

Release signing, the icon pipeline and implementation decisions are in `LEIAME-RELEASE.md` and `docs/README.old.md` (Portuguese).
In the week view, task blocks are too narrow to show their titles.
