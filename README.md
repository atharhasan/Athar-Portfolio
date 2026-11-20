# Athar Hasan — Portfolio

An animated personal portfolio built in Flutter, running from one codebase on **Android** and **Web**.

The page is a single scrolling story: an aurora canvas, a hero with a code-drawn monogram, a
self-drawing career timeline, and a projects deck where every phone runs a live miniature of the
real app it represents.

## Toolchain

Built and verified on **Flutter 3.27.3 / Dart 3.6.1 (stable)**.

Check before building — folder names on this machine do not match their contents:

```bash
flutter --version
```

Building with a Dart 3.14 dev SDK fails in `dart2js` with
`Constant evaluation error … FontWeight … does not have a primitive operator '=='`
from inside `google_fonts`. That is a package/SDK incompatibility, not a fault in this
code: on Dart 3.6.1 pub cannot resolve `google_fonts` past 6.3.0, and 6.3.0 does not
compile on Dart 3.14+. Either build with the stable SDK, or move the whole project
forward (`flutter pub upgrade --major-versions` under the newer SDK, which pulls
`google_fonts` 8.x) and re-run the full verification below.

## Running it

```bash
flutter pub get
```

```bash
flutter run -d chrome
```

```bash
flutter run -d android
```

## Verifying it

```bash
flutter analyze
```

```bash
flutter test
```

```bash
flutter build web --release --pwa-strategy=none
```

`--pwa-strategy=none` is deliberate. The default strategy installs a service worker that
serves the previously cached build, so after a redeploy the old site keeps appearing until
the *second* visit — which reads as "my changes didn't ship". A portfolio gains nothing
from offline caching.

Note what the flag actually does: it still emits `flutter_service_worker.js` and still
registers it, but the file is **empty** (0 bytes). Nothing is intercepted, nothing is
cached. Checking for the file's absence will mislead you — check its size.

Visitors who already have the caching worker installed keep it for one more visit while
the browser picks up the replacement; after that, reloads always hit the network.

## Architecture

Strict `presentation → domain → data` layering, one folder per feature:

```
lib/
  app/                     MaterialApp, theme wiring
  core/                    shared building blocks only
    animations/            motion config, scroll reveal, counters, typewriter
    constants/             durations, spacing, asset keys
    di/                    single get_it registration file
    error/                 exceptions (data layer) + typed failures (crossing layers)
    responsive/            breakpoints and context helpers
    theme/                 palette (ThemeExtension), text styles, ThemeData
    utils/                 ApiResult, JSON readers
    widgets/               aurora background, glass card, buttons, chips…
  features/
    portfolio/             the content: profile, experience, projects, skills, credentials
    contact/               contact form, contact links, CV download
    settings/              persisted theme preference
```

Rules the code holds to (see `CLAUDE.md`):

- **Cubit only** for state; every cubit depends on use cases, never on repositories or data sources.
- **No code generation** — no Freezed, no `build_runner`. State unions are Dart 3 `sealed` classes
  with exhaustive `switch`.
- **Domain is Flutter-free.** `grep -r "package:flutter" lib/features/*/domain/` returns nothing.
- **Errors are typed.** The data layer catches exceptions and maps them to `Failure`s; use cases and
  repositories return `ApiResult<T>`; the presentation layer renders `failure.userMessage`.
- **`get_it`** wires everything in `lib/core/di/injection_container.dart`.

## Editing the content

Every string on the page comes from [`assets/data/portfolio.json`](assets/data/portfolio.json) —
profile, roles, stats, experience, projects, skills, credentials, education and contact channels.
Change the JSON, hot restart, done. No Dart edit required.

The file is parsed through a real data source, so a typo surfaces as a `DataParsingFailure` naming
the offending key rather than a blank screen. `test/features/portfolio/data/` parses the shipped
file on every test run.

## Motion

`MotionConfig` is the single switch for animation. It turns itself on/off from the OS "reduce
motion" setting, and widget tests force it off so looping animations can never hang `pumpAndSettle`.
Ambient loops (aurora, monogram ring, phone mockups, marquee) paint one static frame when motion is
reduced; the projects carousel additionally stops its tickers while scrolled off-screen.

## The CV download

`assets/docs/Athar_Hasan_Senior_Flutter_resume.pdf` is bundled, so the "Download CV" button shows in
the hero. Replace that file whenever the CV changes; if you rename it, update `profile.cvAssetPath`
in the JSON to match. When the configured file is missing the button hides itself rather than
offering a broken action.

**On Android the button stays hidden** until `profile.cvUrl` in
[`assets/data/portfolio.json`](assets/data/portfolio.json) points at a hosted copy: Android cannot
hand a bundled asset to an external PDF viewer, so the web build serves the bundled file and other
platforms need a URL. See [`assets/docs/README.md`](assets/docs/README.md).

## Contact form

The form validates in the domain layer and then opens the visitor's own mail client with the
message pre-filled. There is no backend, no third-party form service and no API key anywhere in the
repo.
