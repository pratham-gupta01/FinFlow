# FinFlow – Personal Finance Manager

FinFlow is a production-quality, offline-first iOS personal finance application built with **SwiftUI**, **SwiftData**, and **Clean Architecture**. It helps users understand where their money goes, build better financial habits, and track budgets, goals, and subscriptions — without connecting to banks or processing payments.

> Portfolio flagship project demonstrating senior-level iOS engineering.

---

## Highlights

- **SwiftUI + MVVM** with Coordinator-based navigation
- **Clean Architecture** with Repository and Service layers
- **SwiftData** offline-first persistence
- **Dependency Injection** via `DIContainer`
- **Financial Health Score** (0–100) with actionable recommendations
- **Monthly Financial Story** — narrative insights, not just numbers
- **Premium Apple-inspired UI** with dark mode, Dynamic Type, and VoiceOver labels
- **Unit & UI tests** with GitHub Actions CI

---

## Architecture

```
FinFlow/
├── FinFlow/                    # App layer (UI, Coordinators, Feature modules)
│   ├── App/
│   └── Features/
│       ├── Authentication/
│       ├── Dashboard/
│       ├── Transactions/
│       ├── Accounts/
│       ├── Budget/
│       ├── Analytics/
│       └── Main/
├── FinFlowCore/                # Domain + Data + Shared UI components
│   ├── Models/
│   ├── Repositories/
│   ├── Services/
│   ├── Persistence/
│   ├── Theme/
│   └── Components/
├── FinFlowTests/
└── FinFlowUITests/
```

### Layers

| Layer | Responsibility |
|-------|----------------|
| **Presentation** | SwiftUI Views + ViewModels (MVVM) |
| **Coordinator** | Auth flow & root navigation |
| **Domain** | DTOs, business rules (e.g. Financial Health Score) |
| **Data** | SwiftData models, Repositories |
| **Services** | Auth, Seed Data, Notifications (future) |

```mermaid
flowchart TB
    subgraph Presentation
        Views[SwiftUI Views]
        VM[ViewModels]
    end
    subgraph App
        Coordinator[AppCoordinator]
        DI[DIContainer]
    end
    subgraph Data
        Repos[Repositories]
        SwiftData[(SwiftData)]
    end
    subgraph Services
        Auth[AuthService]
        Seed[SeedDataService]
        Health[FinancialHealthCalculator]
    end

    Views --> VM
    VM --> Repos
    VM --> Services
    Coordinator --> Views
    DI --> Repos
    DI --> Services
    Repos --> SwiftData
```

---

## Features

### Implemented (v1.0 foundation)

- [x] Authentication (Login, Register, Forgot Password, Face ID)
- [x] Dashboard with balance, income/expense, savings rate, health score
- [x] Category breakdown & budget progress
- [x] Monthly Financial Story
- [x] Transactions list
- [x] Accounts overview
- [x] Budget tracking
- [x] Financial goals
- [x] Subscription tracker
- [x] Analytics charts
- [x] Global search
- [x] Calendar view
- [x] Settings scaffold
- [x] Seed data for demo

### Roadmap

- [ ] Add / Edit transactions with form validation
- [ ] Account transfers UI
- [ ] Recurring transaction automation
- [ ] Local notifications (budget alerts, bill reminders)
- [ ] PDF & CSV export
- [ ] Widgets & Siri Shortcuts
- [ ] iPad adaptive layout
- [ ] Localization
- [ ] Optional AI insights layer

---

## Requirements

- Xcode 16+
- iOS 17+
- Swift 5.10+

---

## Getting Started

### 1. Generate the Xcode project

```bash
brew install xcodegen   # if not installed
cd FinFlow
xcodegen generate
open FinFlow.xcodeproj
```

### 2. Run on Simulator

Select **iPhone 16** (or any iOS 17+ simulator) and press **⌘R**.

### 3. Demo credentials

On first launch, seed data is loaded automatically. Create an account via **Register**, or sign in after registering:

- Email: `demo@finflow.app`
- Password: `password123` (register first)

---

## Testing

```bash
xcodebuild test \
  -project FinFlow.xcodeproj \
  -scheme FinFlow \
  -destination 'platform=iOS Simulator,name=iPhone 16'
```

---

## Design Principles

- **Offline-first** — all data stored locally via SwiftData
- **Protocol-oriented** — repositories and services are protocol-backed for testability
- **Feature modules** — each screen lives in its own feature folder
- **Design system** — `FinFlowTypography`, `FinFlowSpacing`, `FinFlowCard`, `MetricCard`
- **Accessibility** — combined accessibility elements, Dynamic Type fonts, VoiceOver labels

---

## Financial Health Score

Score (0–100) is computed from:

| Factor | Weight |
|--------|--------|
| Savings rate | 30% |
| Budget discipline | 25% |
| Expense stability | 15% |
| Goal progress | 20% |
| Income consistency | 10% |

Recommendations adapt based on score tier.

---

## License

MIT — see [LICENSE](LICENSE) for details.

---

## Author

Built as a portfolio project to demonstrate production iOS engineering skills.
