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
