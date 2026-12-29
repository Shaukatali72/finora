# Finora

A mobile-first personal finance portfolio project built with Flutter and Python. Finora lets users record income and expenses and see their balance at a glance.

**Status:** reviewable functional demo, not a production financial service. All sample amounts are fictional. Do not connect the unauthenticated demo API to real financial data.

## Actual Flutter screens

These images are rendered from the implemented Flutter widgets at a 390 × 844 logical-pixel viewport using deterministic sample data. They are not screenshots from a physical device.

| Dashboard | Transaction entry | Receipt review |
| --- | --- | --- |
| <img src="docs/screenshots/dashboard.png" width="230" alt="Dashboard"/> | <img src="docs/screenshots/transaction-entry.png" width="230" alt="Transaction entry"/> | <img src="docs/screenshots/receipt.png" width="230" alt="Receipt review"/> |

| Transactions | Budget | Analysis |
| --- | --- | --- |
| <img src="docs/screenshots/transactions.png" width="230" alt="Transactions"/> | <img src="docs/screenshots/budget.png" width="230" alt="Budget"/> | <img src="docs/screenshots/analysis.png" width="230" alt="Analysis"/> |

## Implemented

- Balance, income and expense totals; recent activity
- Validated expense and income entry with category selection
- Material 3 design, feature-based architecture, Cubit state management
- In-memory demo mode and configurable HTTP repository
- FastAPI endpoints and SQLite persistence with parameterized queries
- Integer paise for monetary calculations; no floating-point arithmetic
- Search and filter transactions, category analysis and editable session budget.
- Optional receipt image extraction using OpenAI vision; explicit user-initiated extraction and confirmation before saving.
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

API: `GET /health`, `GET /transactions`, `POST /transactions`, `GET /summary`, `POST /receipt/parse` (optional configured model). OpenAPI documentation: `http://127.0.0.1:8000/docs`.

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

The following six-screen concept board illustrates planned visual direction; it is not an exact image of the current implementation.

![Finora design concept, not implemented screens](docs/design/concept.png)

Planned: persistent budgets, authenticated accounts, PostgreSQL, and native-device integration tests. Receipt extraction requires server-side OpenAI credentials; the screenshot shows a fictional sample, not a live prediction. Gallery integration on native Android/iOS, device networking and live model calls have not been verified. Do not submit sensitive financial records.

## Hosted reviewer sandbox

Python service code stays in `backend/` in this repository; Flutter remains in `lib/`. See [deployment instructions](DEPLOYMENT.md) and the [Render Blueprint](render.yaml). The protected HTTPS gateway is deployed as a free Docker web service on Render. [Live health check](https://shaukatali-finora-api.onrender.com/health). Verified HTTP 200 for health and HTTP 401 for an unauthenticated application request on 29 December 2026. Live OpenAI calls and native-device connections have not been verified. Configure model/key only in server environment secrets. Free Render instances have ephemeral storage and cold starts.

**Verification scope:** Flutter static analysis, widget tests and deterministic screen captures; no claim of physical-device release certification or complete concept-board parity.
