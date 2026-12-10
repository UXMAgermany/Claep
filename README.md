# CLÄP - Jugendapp

A modern Flutter mobile application connecting young people with their municipality through events, surveys, news, and social features. One app serves several municipalities: each user picks their municipality, and the app talks only to that municipality's CMS.

CLÄP is based on [JUP!](https://github.com/UXMAgermany/JUP), the youth app of the Amt Süderbrarup (see [NOTICE](NOTICE)). The matching CMS lives in [Claep-CMS](https://github.com/UXMAgermany/Claep-CMS).

## 📱 About

CLÄP is a community engagement platform designed for young people in their local community. The app provides:

- **Events** - Discover and participate in local events with categories like sports, music, food, gaming, DIY
- **Surveys & Polls** - Vote on community topics with yes/no polls and multiple-choice surveys
- **News** - Stay updated with local news and announcements
- **Shorts** - Watch and engage with short video content
- **Groups** - Create, join, and manage community groups
- **Comments** - Discuss and interact on events, surveys, and news
- **Achievements** - Earn badges across 7 tiers through app activity and QR-code check-ins at youth plaza spots, with curated leaderboards
- **Profile & Settings** - Manage your account, avatar, and notification preferences
- **Push Notifications** - Receive updates via Firebase Cloud Messaging
- **Deep Links** - Open shared events, news, surveys, and shorts directly in the app (see [Deep Linking Guide](docs/tech-docs/DEEP_LINKING.md))

## 🏗️ Architecture

### Tech Stack

- **Framework**: Flutter (Dart)
- **State Management**: Riverpod 3.3+
- **Navigation**: AutoRoute 11+
- **Backend**: Strapi CMS (REST API)
- **Local Storage**: Flutter Secure Storage, Shared Preferences
- **UI**: Material Design 3
- **Push Notifications**: Firebase Cloud Messaging + Flutter Local Notifications
- **Analytics**: Matomo (GDPR-compliant, opt-in, pseudonymized)

### Project Structure

```
lib/
├── features/              # Feature modules
│   ├── achievements/     # Badges, leaderboards & QR check-ins
│   ├── auth/             # Authentication & user management
│   ├── events/           # Event browsing and participation
│   ├── surveys/          # Surveys and polls
│   ├── news/             # News articles
│   ├── shorts/           # Short videos
│   ├── groups/           # Community groups
│   ├── profile/          # Profile & settings
│   ├── content/          # Static/legal content (imprint, privacy, ToS)
│   └── files/            # File handling
├── router/               # AutoRoute navigation configuration
├── shared/               # Shared utilities and widgets
│   ├── controllers/      # Session management, API config
│   ├── models/          # Shared data models
│   ├── services/        # API client, notifications, deep links, Matomo
│   ├── widgets/         # Reusable UI components
│   └── utils/           # Helper functions
├── firebase_options.dart # Firebase configuration
└── main.dart            # App entry point

test/                     # Test suite
├── features/            # Feature-specific tests
└── shared/              # Shared component tests
```

## 🚀 Getting Started

### Prerequisites

- Flutter SDK 3.44 or higher
- Dart SDK 3.12 or higher
- iOS: Xcode 14+ with iOS Simulator
- Android: Android Studio with Android SDK
- Node.js (for version bumping)

**Recommended IDEs:**

- Visual Studio Code with Flutter extension
- IntelliJ IDEA / Android Studio with Flutter plugin

### Installation

1. **Clone the repository**

   ```bash
   git clone <repository-url>
   cd claep
   ```

2. **Install dependencies**

   ```bash
   flutter pub get
   ```

3. **Set up environment variables**

   Create a `.env` file in the project root:

   ```env
   # Central CMS that serves the list of Gemeinden (GET /api/tenants).
   # Locally: http://localhost:1339 — Android reaches it via adb reverse,
   # see scripts/start_devices.sh.
   TENANT_REGISTRY_URL=http://localhost:1339
   ```

   CMS URL and API token of each Gemeinde come from the central CMS, not from `.env`.

   `.env` is bundled into the app. If you also build releases locally, keep
   `.env` empty and put these values into `local.env` instead
   (`flutter run --dart-define-from-file=local.env`, picked up automatically
   by `scripts/start_devices.sh`). Release values go into `release.env`, see
   `scripts/build-playstore-release.sh`.

4. **(Optional) Configure Matomo Analytics**

   If you want to use analytics tracking, add Matomo configuration to `.env`:

   ```env
   MATOMO_URL=https://your-matomo-instance.com
   MATOMO_SITE_ID=1
   MATOMO_USER_SALT=your-secure-random-salt-here
   ```

   See [Matomo Integration Guide](docs/tech-docs/MATOMO.md) for details.

5. **Generate code** (routes, mocks)

   ```bash
   dart run build_runner build
   ```

6. **Run the app**

   ```bash
   flutter run
   ```

   To boot both simulators and launch the app in one step, see
   [Starting the simulators](#starting-the-simulators).

### iOS Setup

For iOS development, install CocoaPods dependencies:

```bash
cd ios
pod install
cd ..
```

**Troubleshooting:** If Ruby installation fails, install via Homebrew:

```bash
brew install cocoapods
```

### Starting the simulators

`scripts/start_devices.sh` boots the iOS Simulator and the Android Emulator,
waits until both are ready and then launches the app on one of them —
`flutter run` can only attach to a single device.

```bash
./scripts/start_devices.sh                  # boot both, run the app on iOS
./scripts/start_devices.sh --android        # boot both, run the app on Android
./scripts/start_devices.sh --no-run         # boot both, list devices, start nothing
./scripts/start_devices.sh "iPhone 17 Pro"  # use a different iOS simulator
```

Defaults are the `iPhone 17` simulator and the first AVD reported by
`emulator -list-avds`. Both can be overridden via environment variables:

```bash
IOS_DEVICE="iPad (A16)" AVD_NAME=Pixel_10a ./scripts/start_devices.sh
```

Devices that are already running are left alone. The script uses `fvm flutter`
when FVM is installed and falls back to a plain `flutter` otherwise. If a
`local.env` exists, the app runs with its values (`--dart-define-from-file`);
otherwise it reads `.env`.

**Note for Xcode 26+:** `Simulator.app` has been replaced by `DeviceHub.app`,
which opens on the device that was last selected by hand rather than the one
just booted. That is a display detail only — `flutter run -d` always targets
the device the script resolved.

## 🧪 Testing

The project includes comprehensive unit tests for models and controllers.

**Run all tests:**

```bash
flutter test
```

**Run specific test files:**

```bash
flutter test test/features/events/models/event_model_test.dart
flutter test test/features/surveys/controllers/surveys_controller_test.dart
```

**Test coverage includes:**

- ✅ Model tests (Events, Surveys, Comments)
- ✅ Controller smoke tests
- ✅ Business logic validation
- ✅ JSON parsing and serialization
- ✅ Edge case handling

## 🛠️ Development

### Code Generation

This project uses code generation for routing and mocking:

```bash
# Generate routes after adding new pages
dart run build_runner build

# Clean and regenerate if issues occur
dart run build_runner clean
dart run build_runner build
```

**Important:** Add `@RoutePage()` annotation to new page widgets for AutoRoute generation.

### Adding a New Feature

1. Create feature directory under `lib/features/<feature_name>/`
2. Organize into subdirectories:
   - `models/` - Data models
   - `controllers/` - State management (Riverpod providers)
   - `screens/` - UI pages
   - `widgets/` - Feature-specific widgets
3. Add routes in `lib/router/app_router.dart`
4. Run code generation
5. Write tests in `test/features/<feature_name>/`

### Shared Components

Reusable components live in `lib/shared/`:

- **Widgets**: `comment_section.dart`, `async_state_builder.dart`, `event_card_wrapper.dart`
- **Models**: `comment_model.dart` (used across features)
- **Extensions**: `padding_extension.dart` for widget helpers

### State Management Patterns

Using Riverpod with these patterns:

- `StateNotifier` / `Notifier` for complex state (lists, pagination)
- `FutureProvider` for async data fetching
- `Provider` for controllers and services
- Family modifiers for parameterized providers

Example:

```dart
final eventsListProvider =
  StateNotifierProvider<EventsListNotifier, AsyncValue<List<EventEntry>>>((ref) {
    final controller = ref.watch(eventsControllerProvider);
    return EventsListNotifier(controller);
});
```

## 📦 Building for Release

### Version Bumping

Update version following semantic versioning:

```bash
npx commit-and-tag-version
```

This updates `pubspec.yaml`, `CHANGELOG.md`, and creates a git tag.

### Manual Version Update

Edit `pubspec.yaml`:

```yaml
version: 1.2.3+4 # version+build_number
```

Then clean and rebuild:

```bash
flutter clean
flutter pub get
cd ios && pod install && cd ..
```

### Build Commands

**iOS:**

```bash
flutter build ios --release
```

**Android:**

```bash
flutter build apk --release      # APK
flutter build appbundle --release # App Bundle (recommended)
```

## 🤖 CI/CD

The release pipeline runs on GitLab CI (`lint → test → package → beta_deployment`) and is not part of the public repository. To set up your own, see the CI/CD manuals in [docs/tech-docs](docs/tech-docs).

### Flutter version pinning

The required Flutter version lives in one place: the `FLUTTER_PIN` variable. Both lanes must run exactly that version, because `flutter pub get --enforce-lockfile` fails against any SDK that pins `meta`/`vector_math` differently than `pubspec.lock`.

- **iOS** (self-hosted macOS runner): a guard aborts the job unless the runner already reports `FLUTTER_PIN`. Installing that version on the runner is an ops task.
- **Android** (Docker, `ghcr.io/cirruslabs/flutter`): cirruslabs ships no image newer than 3.44.0, so the image is kept only for its Android SDK/JDK and the bundled Flutter is checked out to `FLUTTER_PIN` in-job.

When bumping Flutter, `FLUTTER_PIN`, `pubspec.lock` (re-resolved with the new SDK) and the iOS runner's SDK all move together.

### Required CI/CD variable: `GH_TOKEN`

The Android in-job checkout runs `git fetch` against `github.com/flutter/flutter`. GitHub throttles unauthenticated downloads from shared runner IPs ("GitHub is temporarily limiting some unauthenticated downloads"), so the fetch is authenticated when `GH_TOKEN` is set.

Set it up under **Settings → CI/CD → Variables**:

- **Key:** `GH_TOKEN` (name must match exactly)
- **Value:** a GitHub Personal Access Token — **no scopes needed** (flutter/flutter is public; the token only lifts the anonymous rate limit). Prefer a team/bot GitHub account and mind the token's expiry.
- **Masked:** yes. **Protected:** only if the branch is protected — a protected variable is empty on non-protected branches, and the fetch then fails despite the token.

Without a valid `GH_TOKEN`, Android jobs may fail at the Flutter fetch under GitHub throttling.

## 🎨 Design System

The app uses Material Design 3 with custom typography:

- **Primary Font**: Work Sans (Medium 500, Regular 400)
- **Display Font**: Boldonse (Regular 400) — headline and display styles (`displayLarge/Medium/Small`, `headlineLarge/Medium/Small`)

**Custom Widgets:**

- `HeadlineSmallEmphasized`, `BodyLarge`, `LabelLarge` - Consistent text styles
- `CommentSection` - Unified commenting interface

## 🐛 Troubleshooting

### Build Runner Issues

If generated files have errors:

```bash
dart run build_runner clean
rm -rf .dart_tool
flutter clean
flutter pub get
dart run build_runner build
```

### Hot Reload Not Working

```bash
flutter clean
flutter pub get
flutter run
```

### CocoaPods Issues (iOS)

```bash
cd ios
rm -rf Pods Podfile.lock
pod install --repo-update
cd ..
```

### Environment Variables Not Loading

Ensure `.env` file exists in project root and run:

```bash
flutter clean
flutter pub get
```

## 📝 Code Style

Follow Flutter's official style guide. Key conventions:

- Use `dart format` before committing
- Follow Material Design 3 guidelines
- Keep widgets under 300 lines (extract to separate files)
- Prefer composition over inheritance
- Use const constructors where possible

## 🔐 Security

- **Never commit `.env` file** - it's in `.gitignore`
- API tokens are environment-specific
- Use Flutter Secure Storage for sensitive data
- Session tokens managed securely

## 📊 Privacy & Analytics

### Matomo Tracking (Optional, GDPR-Compliant)

The app includes **optional** Matomo analytics with strict privacy protections:

**What is tracked:**

- Screen views (page navigation)
- User sessions (with pseudonymized IDs)

**What is NOT tracked:**

- User interactions (clicks, votes, bookmarks)
- Personal data (names, emails, etc.)
- IP addresses (anonymized on server)

**Privacy Protections:**

- ✅ **Opt-in only**: Users must explicitly consent during registration
- ✅ **Age verification**: Only users 16+ can enable tracking (GDPR Art. 8)
- ✅ **Pseudonymization**: User IDs are SHA-256 hashed before sending
- ✅ **Conditional**: Checkbox only shown to users 16+
- ✅ **Transparent**: Users are informed data is "pseudonymisiert"

**For developers:**

- Matomo configuration is optional (app works without it)
- See [Matomo Integration Guide](docs/tech-docs/MATOMO.md) for details
- Configure via `.env` file (see `.env.example`)

## 📄 License

Licensed under the **European Union Public Licence v1.2 (EUPL-1.2)**. See the [LICENSE](LICENSE) file for the full text and [NOTICE](NOTICE) for origin and third-party components.

The EUPL covers the source code only. The name "CLÄP", the CLÄP logo and the app icons are trademarks of UXMA GmbH & Co. KG and are not licensed under the EUPL. If you fork this project and publish your own app, use your own name, logo, bundle identifier, signing team and CMS domain.

## 📞 Support

For issues and questions, use the issue tracker at <https://github.com/UXMAgermany/Claep> or write to info-claep@uxma.com.
