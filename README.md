# Finora

A mobile-first personal finance portfolio project built with Flutter and Python. Finora lets users record income and expenses and see their balance at a glance.

**Status:** initial functional MVP, not a production financial service. All sample amounts are fictional. Do not connect the unauthenticated demo API to real financial data.

## Actual Flutter screens

These images are rendered from the implemented Flutter widgets at a 390 × 844 logical-pixel viewport using deterministic sample data. They are not screenshots from a physical device.

| Dashboard | Transaction entry |
| --- | --- |
| <img src="docs/screenshots/dashboard.png" width="310" alt="Finora dashboard showing fictional balance and activity"> | <img src="docs/screenshots/transaction-entry.png" width="310" alt="Finora expense entry form"> |

## Implemented

- Balance, income and expense totals; recent activity
- Validated expense and income entry with category selection
- Material 3 design, feature-based architecture, Cubit state management
- In-memory demo mode and configurable HTTP repository
- FastAPI endpoints and SQLite persistence with parameterized queries
- Integer paise for monetary calculations; no floating-point arithmetic
- Flutter widget tests, Python API tests, CI workflow

## Architecture

```text
lib/
  main.dart
  features/transactions/
    domain/         Transaction model and money utilities
    data/           Repository interface, demo and HTTP implementations
    presentation/  Dashboard, form and Cubit
backend/
  app.py            FastAPI application factory and SQLite storage
  tests/            API validation and persistence tests
test/               Flutter behavior and screenshot tests
```

## Getting started

Prerequisites: Flutter 3.47.8 / Dart 3.13.7 and Python 3.13.

```sh
flutter pub get
flutter run
```

The default mode uses fictional in-memory transactions and resets on app restart.

To use persistent storage, start the backend from the repository root:

```sh
python -m venv .venv
source .venv/bin/activate
pip install -r backend/requirements.txt
uvicorn backend.app:production_app --factory --host 127.0.0.1 --port 8000
```

For Android emulator debug builds:

```sh
flutter run --dart-define=FINORA_API_URL=http://10.0.2.2:8000
```

For other devices use an appropriately configured HTTPS development endpoint. Android cleartext networking is enabled only in debug. No authentication or multi-user isolation is implemented, so keep the server private; never enter real finance data.

API: `GET /health`, `GET /transactions`, `POST /transactions`, `GET /summary`. OpenAPI documentation: `http://127.0.0.1:8000/docs`.

## Verification

```sh
dart format --output=none --set-exit-if-changed lib test
flutter analyze
flutter test
python -m pytest -q backend/tests
```

Optional screenshot regeneration:
```sh
CAPTURE_SCREENSHOTS=1 FLUTTER_ROOT=/path/to/flutter flutter test test/screenshots_test.dart
```

## Design direction and roadmap

The following six-screen concept board illustrates planned visual direction; only the dashboard and transaction form above are implemented.

![Finora design concept, not implemented screens](docs/design/concept.png)

Planned: spending breakdowns, search and filtering, budgets, receipt OCR and AI-assisted categorization with user confirmation, authenticated accounts, PostgreSQL, and native-device integration tests. The current code has no live AI integration or OCR. Native Android/iOS builds and end-to-end device networking have not been verified.
