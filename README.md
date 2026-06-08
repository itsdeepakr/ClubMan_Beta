# Clubman — Club Management System

> A cross-platform Flutter application for managing club operations: member registration, subscriptions, bar orders (KMS), guest check-ins, amenity bookings, and financial reports.

[![CI](https://github.com/itsdeepakr/ClubMan_Beta/actions/workflows/ci.yml/badge.svg)](https://github.com/itsdeepakr/ClubMan_Beta/actions/workflows/ci.yml)
[![Deploy](https://github.com/itsdeepakr/ClubMan_Beta/actions/workflows/deploy.yml/badge.svg)](https://github.com/itsdeepakr/ClubMan_Beta/actions/workflows/deploy.yml)

---

## Features

| Module | Capabilities |
|---|---|
| **Members** | Digital re-registration, QR code IDs, wallet balance |
| **Subscriptions** | Annual fee ledger (₹100/member), overdue detection, mark-paid |
| **Bar (KMS)** | Inventory, kitchen order tickets, real-time fulfilment board |
| **Guests** | Dual-zone check-in (Cards/General), dynamic day-wise fee engine |
| **Amenities** | Calendar-based slot booking (Pool, Badminton, Guest Rooms) |
| **Reports** | Daily revenue KPIs, pie chart, WhatsApp dispatch |

## Tech Stack

- **Flutter 3.x** — Android / iOS / Web
- **Firebase** — Firestore, Authentication, Hosting
- **Riverpod 2** — State management
- **GoRouter** — Declarative navigation with auth redirect
- **Responsive Framework** — Adaptive layouts

---

## Local Development

### Prerequisites

| Tool | Version |
|---|---|
| Flutter SDK | ≥ 3.22 |
| Firebase CLI | ≥ 13.x (`npm install -g firebase-tools`) |
| Java JDK | ≥ 21 (`brew install openjdk@21`) |
| Node.js | ≥ 18 |
| Chrome | Any |

### Setup

```bash
git clone https://github.com/itsdeepakr/ClubMan_Beta.git
cd ClubMan_Beta
flutter pub get
npm install
```

### Start Firebase Emulators

```bash
export JAVA_HOME=$(brew --prefix openjdk@21)

firebase emulators:start \
  --project demo-clubman \
  --only auth,firestore \
  --import ./emulator_data \
  --export-on-exit ./emulator_data
```

### Seed Demo Data

In a second terminal:

```bash
node seed_emulator.js
# Admin: admin@clubman.local / clubman123
```

### Run

```bash
flutter run -d chrome --web-port 3000
```

Emulator UI: http://localhost:4000

---

## Branch Strategy

```
main       ← production-ready (protected, requires PR + CI)
  └─ develop ← integration
       ├─ feature/<name>
       ├─ fix/<name>
       └─ chore/<name>
```

## Commit Convention ([Conventional Commits](https://www.conventionalcommits.org/))

```
feat(members): add CSV export
fix(auth): handle login timeout
chore(deps): bump firebase_core to 3.7.0
```

---

## Project Structure

```
lib/
├── core/
│   ├── constants/     # Collection names, app constants
│   ├── theme/         # Colors, text styles, theme
│   └── widgets/       # Shared UI components
├── features/
│   ├── auth/          # Login, AuthService
│   ├── members/       # CRUD, QR display
│   ├── subscriptions/ # Fee ledger, dues engine
│   ├── liquor/        # KMS inventory, orders
│   ├── guests/        # Check-in, fee rules
│   ├── amenities/     # Slot booking
│   └── reports/       # KPIs, charts, WhatsApp
├── navigation/        # GoRouter, adaptive nav shell
└── main.dart
```

---

## CI / CD

| Workflow | Trigger | Steps |
|---|---|---|
| **CI** | PR to `main`/`develop`, any push | analyze, test, build web |
| **Deploy** | Push to `main` | Build web → Firebase Hosting |

### Required GitHub Secrets

| Secret | Description |
|---|---|
| `FIREBASE_SERVICE_ACCOUNT` | Service account JSON for Firebase deployment |

---

## Security

- All Firestore access requires authentication
- Audit collections (`wallet_transactions`, `guest_entries`, `audit_logs`) are immutable
- Aadhaar numbers are never stored — redacted at the application layer
- `firebase_options.dart` contains emulator-only demo credentials; production credentials are injected via CI secrets

---

© 2026 Clubman — Private, All Rights Reserved
