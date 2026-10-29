# GastroGit (Flutter App)

GastroGit — version control for recipes.

## Getting Started

### Prerequisites
- Flutter SDK (>=3.37.0) / Dart SDK (>=3.10.0)

### Running the App
Run with environment configuration using `--dart-define-from-file`:

```powershell
# Local environment (points to http://localhost:8080 or http://10.0.2.2:8080 on Android)
flutter run --dart-define-from-file=env/local.json

# Staging environment
flutter run --dart-define-from-file=env/staging.json

# Production environment
flutter run --dart-define-from-file=env/prod.json
```

Or select **GastroGit (Local)**, **GastroGit (Staging)**, or **GastroGit (Prod)** from the VS Code / Android Studio Run & Debug menu.

### Code Generation & Localisation

```powershell
# Run build_runner (freezed, riverpod, json_serializable)
dart run build_runner build --delete-conflicting-outputs

# Generate localisation files from ARB
flutter gen-l10n

# Analyze and test
flutter analyze
flutter test
```

### Golden Tests

GastroGit uses `alchemist` for pixel-level visual regression and token harness tests.

```powershell
# Run unit & widget tests (excluding goldens)
flutter test --exclude-tags golden

# Run golden tests
flutter test --tags golden

# Update golden master baselines
flutter test --tags golden --update-goldens
```

> **Note:** Only CI mode goldens (`test/**/goldens/ci/*.png`) are committed to version control. Platform goldens (`goldens/windows/`, `goldens/macos/`, `goldens/linux/`) are git-ignored and used for local inspection only.

### Component Catalogue (Widgetbook)

Widgetbook lives in `app/widgetbook` as an isolated package that showcases the design system components, tokens, and layouts.

```powershell
cd widgetbook

# Install dependencies and regenerate directories
flutter pub get
dart run build_runner build --delete-conflicting-outputs

# Run Widgetbook in Chrome
flutter run -d chrome

# Build static release for web
flutter build web --release --base-href /
```
