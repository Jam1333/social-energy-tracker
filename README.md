# Social Energy Tracker

A Flutter app for tracking how social interactions affect your energy.

## Stack
- Flutter
- Riverpod
- go_router
- SQLite (sqflite)
- fl_chart

## Setup

1. Create a new Flutter project:
   ```bash
   flutter create social_energy_tracker
   cd social_energy_tracker
   ```

2. Replace the generated `pubspec.yaml` and `lib/` folder with the files from this project package.

3. Install dependencies:
   ```bash
   flutter pub get
   ```

4. Run the app:
   ```bash
   flutter run
   ```

## Notes
- The project is local-first and uses SQLite only.
- The UI uses gradients, glass cards, bottom navigation, and animated sections.
- Data lives on the device only.

## Structure
- `lib/app` — theme and router
- `lib/core` — shared utilities and widgets
- `lib/features` — app features and database access

## Showcase

![Home](img/home.png)

![People](img/people.png)

![Insights](img/insights.png)
