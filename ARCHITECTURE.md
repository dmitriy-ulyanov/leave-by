# Leave By: Architecture Specification

Build a simple Flutter mobile application named **Leave By**.

Purpose:
Help people who must reach an airport or station by a fixed time decide when to leave and which transport mode to use. The user enters an origin, a destination and the required arrival time. The application shows every transport option (KRL + airport train, TransJakarta, online taxi) with the latest departure time, a time cushion, travel duration, number of transits and estimated cost, and labels the fastest, cheapest and safest option. The user can save a planned trip on the device and manage the saved trips.

Use this stack:
* Framework: Flutter (Dart), Android as the target platform
* State management: Riverpod 2.x (`flutter_riverpod ^2.6.1`, `AsyncNotifier`)
* Route data: bundled JSON asset with static schedules and estimates (no real-time data)
* Local persistence: `shared_preferences` storing JSON, hidden behind a repository interface so it can be replaced by SQLite later
* Navigation: named routes defined in one `app_routes.dart` file
* Tests: `flutter_test` unit and widget tests, fake repositories injected through provider overrides
* Backend: FastAPI with SQLAlchemy, SQLite by default (folder `backend/`), REST API with JSON properties in camelCase
* HTTP client: `http` package, used by `RemoteSavedTripRepository` behind the same `SavedTripRepository` interface
* The local repository stays in the code and is selected with `--dart-define=STORAGE=local`; the default is the remote repository
* Authentication: email and password, JWT access token (HS256, 7 days) issued by the backend; passwords are stored as salted scrypt hashes
* The session (token and user) is stored on the device with `shared_preferences` behind a `SessionStore` interface
* Advanced features planned for the MVP stage: authentication (done first), location, local notifications

Code rules:
* Do not add comments unless truly necessary.
* Follow Dart naming: files in snake_case, types in PascalCase, members and local variables in camelCase.
* Keep code lines below 150 characters where practical.
* Keep responsibilities separate: widget (UI only) -> notifier (state and flow) -> repository (data). Widgets never call repositories directly.
* Domain logic, such as the departure calculation, is pure Dart and imports nothing from Flutter or Riverpod.
* Use Indonesian for all labels, buttons, messages and validation texts.
* Use a clean, feature-first folder structure.

Main entities:

1. TripRequest
   * Origin
   * Destination
   * ArriveBy

2. RouteOption
   * Id
   * Mode (`krl`, `keretaBandara`, `transjakarta`, `taksiOnline`)
   * Label
   * TravelMinutes
   * TransitCount
   * CostRupiah
   * ScheduleMinutes (empty for modes without a fixed schedule)

3. DepartureAdvice
   * Option
   * DepartAt
   * Buffer
   * Cushion
   * Tags (`fastest`, `cheapest`, `safest`)

4. SavedTrip (persisted locally)
   * Id
   * Title
   * Origin
   * Destination
   * ArriveBy
   * OptionLabel
   * DepartAt
   * Note
   * CreatedAt

5. User (server) and AuthSession (client)
   * Id
   * Email
   * Name
   * Token (client only)

Departure rules:

* `LatestDeparture = ArriveBy - (TravelMinutes + Buffer)`.
* Buffer per mode: KRL 10 minutes, airport train 15, TransJakarta 10 plus 7 per transit, online taxi 20.
* Modes without a schedule depart at `LatestDeparture`.
* Modes with a schedule depart at the last scheduled time that is not after `LatestDeparture`, on the same day as `ArriveBy`. If none exists, the option is dropped.
* Options whose departure time is already in the past are dropped.
* `Cushion = ArriveBy - (DepartAt + TravelMinutes)`.
* Tags: `fastest` is the smallest travel time, `cheapest` the smallest cost, `safest` the largest cushion.
* Results are sorted by `DepartAt`, latest first.

Persistence rules:

* A SavedTrip must have a unique `Id`.
* Updating or deleting one SavedTrip must never change or lose the other saved trips.
* Saved trips must still be available after the app is closed and opened again.
* A storage failure must surface as an error state with a retry button, never as a crash.
* Only the repository knows about `shared_preferences` and JSON encoding.

API rules:

* `GET /api/trips` returns all saved trips, newest first (an empty list when there are none).
* `PUT /api/trips/{id}` creates or replaces one trip; the id in the path and in the body must match.
* `DELETE /api/trips/{id}` removes one trip and answers 204; deleting an unknown id is not an error for the client.
* Validation errors answer 422 and unknown ids answer 404, with a message in Indonesian.
* The client maps network errors, timeouts, non-2xx answers and malformed JSON to `ApiException` with an Indonesian message, and the screen shows it with a retry button.
* `SavedTrip.fromJson` rejects missing or wrongly typed fields with a `FormatException`.

Authentication rules:

* `POST /api/auth/register` creates an account and returns a token; a duplicate email answers 409.
* `POST /api/auth/login` returns a token; a wrong email or password answers 401 with the same message for both cases.
* `GET /api/auth/me` returns the current user.
* Every `/api/trips` call needs `Authorization: Bearer <token>`; without it the answer is 401.
* A user only sees and changes their own trips; the same trip id may exist for two different users.
* A 401 answer in the app clears the saved session and returns the user to the login screen.
* Passwords need at least 8 characters; emails are trimmed and lowercased.

Features:

1. Trip Planner
   * Choose origin and destination from a list, enter the required arrival time as HH:mm.
   * Validate: origin and destination are required and different, the time has a valid format and is not in the past.
   * Show the advice cards with tags, or an empty state when no option can be caught.
   * Search is disabled while it runs, so a double tap cannot start two searches.
   * A button on each card saves the trip.

2. Saved Trips (the vertical feature for state management and local persistence)
   * List saved trips from local storage.
   * Create from a planner result or from the form, edit, and delete with a confirmation dialog.
   * Validate: title required, origin and destination different, note limited to 200 characters.
   * Submit is disabled while saving, so a double tap cannot create duplicates.

3. Authentication
   * Register, login and logout (logout asks for confirmation).
   * Validate: email format, password of at least 8 characters, password confirmation must match.
   * Submit is disabled while the request runs, and server messages (wrong password, email already used) are shown inline.
   * The saved session is read when the app opens; an `AuthGate` shows the login screen when there is no session.

UI states required for each feature:

* Initial loading
* Data loaded
* Empty state
* Error state with a retry button
* Form validation
* Submit loading that blocks double taps

Screens and routes:

1. Planner (behind login): `/`
2. Saved Trips list: `/saved`
3. Saved Trip form (create and edit): `/saved/form`
4. Login (shown at `/` when signed out) and Register: `/register`

UI requirements:

* Material 3, clean and responsive.
* Use cards, chips (Tercepat, Termurah, Paling aman), simple forms, a confirmation dialog before delete and empty states.
* Do not add charts, maps or animations in the first version.

Logging rules:

* The backend logs every request (method, path, status, duration, request id), authentication events and unhandled errors with stack traces; it never logs passwords, tokens, request bodies or full emails.
* Every response carries `X-Request-ID`; unhandled errors answer 500 with a JSON body that contains the same id.
* The app keeps the last 300 log entries in memory, logs API calls through a logging HTTP client, logs important actions, navigation and unhandled Flutter errors, redacts secrets, and shows the entries on a Log screen that can be copied.

Release rules:

* A release candidate is a GitHub pre-release with a debug-signed APK and its SHA256 checksum; the APK is not committed to the repository.
* The standalone APK uses `--dart-define=STORAGE=local`; the server APK uses `--dart-define=API_BASE_URL=<url>`.

UI quality rules:

* Adaptive layout: below 900 logical pixels the planner is one column; from 900 pixels the form sits on the left (420 wide) and the results on the right; content width is capped (forms 560, lists 720, planner 1200) and centered.
* Keyboard safety: every form lives in a scrollable area that dismisses the keyboard on drag, fields use `scrollPadding`, the keyboard action moves to the next field and the last field submits the form.
* Accessibility: every icon button has a tooltip that names the item it acts on, informational cards are announced as one unit, loading indicators have a label, errors and results are live regions, tap targets are at least 48 by 48, and the layouts must not overflow at 2x text scale.
* Action feedback: every action shows progress or a result (disabled button with spinner, searching text, result count, success message, undo after delete, sign-out message).

Deliverables:

* Complete Flutter source code that runs with `flutter run`.
* FastAPI backend in `backend/` with its own tests, a Dockerfile and a compose file.
* Unit tests for the API layer: valid model, invalid model, API success, empty data, HTTP failure and malformed JSON.
* `assets/data/routes.json` (data marked as sample until replaced with researched data).
* Unit tests for the departure calculator and the saved trip repository (including a persistence round trip).
* Widget tests for every UI state of both features.
* README with setup, run and test instructions.
* `docs/ai-prompts.md` with the AI prompts used and the parts reviewed or fixed by hand.
* Screenshots or a short video of the states, CRUD and persistence after restart.

Project structure:

```text
leave_by/
  lib/
    main.dart
    app.dart
    core/
      routes/app_routes.dart
      constants/buffer_rules.dart
      providers/{clock_provider.dart,id_provider.dart}
      network/api_exception.dart
      config/api_config.dart
      utils/{validators.dart,formatters.dart}
    features/
      planner/
        domain/        (TransportMode, TripRequest, RouteOption, DepartureAdvice, DepartureCalculator)
        data/          (RouteRepository, AssetRouteRepository)
        application/   (PlannerState, PlannerNotifier)
        presentation/  (PlannerScreen, widgets/RouteOptionCard)
      auth/
        domain/        (AuthSession)
        data/          (AuthRepository, RemoteAuthRepository, SessionStore, auth_json, auth_providers)
        application/   (AuthNotifier, LoginFormNotifier, RegisterFormNotifier)
        presentation/  (AuthGate, LoginScreen, RegisterScreen)
      saved_trips/
        domain/        (SavedTrip)
        data/          (SavedTripRepository, LocalSavedTripRepository, RemoteSavedTripRepository, saved_trip_json, saved_trip_providers)
        application/   (SavedTripsNotifier, SavedTripFormNotifier)
        presentation/  (SavedTripsScreen, SavedTripFormScreen, widgets/SavedTripTile)
    shared/widgets/    (ErrorView, EmptyView, ConfirmDialog)
  assets/data/routes.json
  backend/             (FastAPI app, tests, Dockerfile, docker-compose.yml)
  test/
  docs/
```

Model rules:

* Define each domain model once, under its feature's `domain` folder.
* Repositories return domain models; JSON mapping stays in the data layer.
* Widgets and notifiers never import `shared_preferences`.
* Replacing the storage (for example with SQLite) must only require a new repository implementation.
