# RemoteRecruit

A small, production-quality iOS app for browsing, searching, and viewing job
openings — including remote, on-site, and hybrid roles. Built with **SwiftUI**,
**MVVM**, **async/await**, and protocol-based **dependency injection**, with a
focus on SOLID design and unit-testable business logic.

## Features

- **Job list** — title, company, location, and salary range for each opening.
- **Search** — debounced, client-side filtering by job title or company.
- **Job detail** — full description, company information, salary range, and location.
- **State handling** — explicit loading, empty, and error states (with retry).

## Setup instructions

**Requirements**

- Xcode 26+ (built with the iOS 26.2 SDK)
- Swift 5
- **Deployment target: iOS 15.6** — runs on iPhones back to iOS 15.6.
- No third-party dependencies, package managers, or accounts required.

**Run the app**

1. Clone the repository.
2. Open `RemoteRecruit.xcodeproj` in Xcode.
3. Select the **RemoteRecruit** scheme and an iOS Simulator (e.g. iPhone 17).
4. Build & run (`⌘R`).

Or from the command line:

```bash
xcodebuild -scheme RemoteRecruit \
  -destination 'platform=iOS Simulator,name=iPhone 17' build
```

**Run the tests**

In Xcode press `⌘U`, or from the command line:

```bash
xcodebuild -scheme RemoteRecruit \
  -destination 'platform=iOS Simulator,name=iPhone 17' \
  -enableCodeCoverage YES test
```

40 unit tests cover the models, view models, services, networking, mapping, and
search logic. The business-logic types (view models, models, services, mapper,
networking, filtering) sit at **90–100%** line coverage — above the 70% target.
The only intentionally low-coverage files are pure SwiftUI views.

## Architecture explanation

The app follows **MVVM** with a strict dependency rule: the presentation layer
depends only on protocols, and concrete implementations are assembled in a single
composition root (`AppContainer`). Data flows in one direction — a SwiftUI view
observes an `ObservableObject` view model, the view model calls into a `JobServicing`
abstraction to fetch domain `Job` models, and the result is reduced into a single
`ViewState<[Job]>` that the view renders (loading / loaded / empty / error).
Asynchronous work uses `async/await`, and all view models are `@MainActor`.

```
View (SwiftUI)
  → ViewModel (ObservableObject, @MainActor)
      → JobServicing            (protocol)
          ├─ BundledJobService  (default — decodes bundled jobs.json)
          └─ RemoteJobService   (live Remotive API, via HTTPClient)
      → JobFiltering            (protocol — client-side search)
```

### Project layout

| Folder | Responsibility |
| --- | --- |
| `Models/` | Domain models: `Job`, `Company`, `SalaryRange` |
| `Networking/` | `HTTPClient` protocol + `URLSession` impl, `Endpoint`, `APIError` |
| `Services/` | `JobServicing` protocol + bundled/remote/stub implementations, `ResourceLoading` |
| `Services/Remotive/` | Remotive DTOs + `RemotiveJobMapper` (wire → domain) |
| `Search/` | `JobFiltering` protocol + `JobFilter` |
| `Features/JobList/` | List view model + views |
| `Features/JobDetail/` | Detail view model + view |
| `Shared/` | `ViewState` enum + reusable loading/empty/error views |
| `App/` | `AppContainer` (composition root), app entry point |
| `Resources/` | `jobs.json` bundled data |

### SOLID notes

- **S**ingle responsibility — networking, mapping, filtering, and presentation
  are each isolated in their own focused types.
- **O**pen/closed — new data sources or search strategies plug in by conforming
  to a protocol, with no changes to consumers.
- **L**iskov — `BundledJobService`, `RemoteJobService`, and `StubJobService` are
  fully interchangeable behind `JobServicing`.
- **I**nterface segregation — small, purpose-built protocols (`JobServicing`,
  `JobFiltering`, `HTTPClient`, `ResourceLoading`).
- **D**ependency inversion — view models depend on abstractions injected via
  `AppContainer`; nothing reaches out to `URLSession` or `Bundle` directly.

## Data source

The app ships with a bundled `jobs.json` (`BundledJobService`) so every required
field — notably salary range — is always present and all UI states are reliably
demoable. The sample set spans remote, on-site, and hybrid roles across several
regions and currencies (USD, EUR, GBP, INR, JPY).

A complete live client for the public [Remotive API](https://remotive.com/api/remote-jobs)
(`RemoteJobService`, including DTO mapping and best-effort salary parsing) is also
included and fully tested. To run against live data, change one line in
`RemoteRecruitApp.swift`:

```swift
private let container = AppContainer.makeLive()   // was .makeDefault()
```

## Testing approach

The single seam the app depends on (`JobServicing`) makes the view models trivial
to test without networking. `StubJobService` simulates success/empty/failure;
`InMemoryResourceLoader` and `StubURLSession` test the data layer with no I/O.
Tests use the **Swift Testing** framework (`@Test` / `#expect`).

## Assumptions made

- **Data source.** A bundled `jobs.json` is used as the default source so that
  every required field — particularly **salary range** — is always present and
  the loading/empty/error states are reliably demoable. Most free public job APIs
  (including Remotive) return salary as a sparse, free-form string, which would
  leave the required field frequently blank. A full, tested live Remotive client
  is included and can be enabled with a one-line change.
- **Search is client-side.** The job set is small, so filtering the already-loaded
  list (by title or company, case- and diacritic-insensitive, debounced ~300ms)
  gives instant results without extra network round-trips. A `JobFiltering`
  protocol leaves room to swap in server-side search later.
- **Salary modelling.** Salary is modelled as an optional `SalaryRange` with
  optional `min`/`max` bounds, so the UI can represent fully-disclosed ranges,
  one-sided bounds ("From …", "Up to …"), and undisclosed salaries ("Not disclosed").
- **Loading delay.** `BundledJobService` adds a small artificial delay so the
  loading state is observable when running locally. It is set to zero in tests.
- **Company information.** The list API shape carries limited company detail, so
  `Company` holds a name plus an "about" blurb; the bundled data provides richer
  descriptions to populate the detail screen.
- **Pagination / favourites / apply flow** are considered out of scope for this
  assessment and are not implemented.
- **Platform.** Deployment target is **iOS 15.6** for broad device support. To
  stay compatible, the app uses `ObservableObject`/`@Published` (rather than the
  iOS 17 `@Observable` macro), `NavigationView` (rather than `NavigationStack`),
  custom empty/error placeholders (rather than `ContentUnavailableView`), and
  nanosecond-based `Task.sleep` (rather than `Duration`). State management uses
  `async/await` with `@MainActor` view models.
- **Test framework.** Swift Testing (`@Test`/`#expect`) is used instead of XCTest,
  since the project is new on Xcode 26.
