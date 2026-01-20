# WARP.md

This file provides guidance to WARP (warp.dev) when working with code in this repository.

## Project Overview
A Flutter-based Bangla AI Calculator with bilingual support (Bengali/English), AI integration using OpenAI ChatGPT, Firebase authentication, and comprehensive calculation features including history management and todo functionality.

## Common Development Commands

### Build & Run
```bash
# Install dependencies
flutter pub get

# Run the app (debug mode)
flutter run

# Build APK
flutter build apk --release

# Build for iOS
flutter build ios --release

# Run tests
flutter test

# Run specific test
flutter test test/widget_test.dart

# Analyze code
flutter analyze

# Clean build artifacts
flutter clean
```

### Code Quality
```bash
# Check for linting issues
flutter analyze

# Format code
dart format .

# Run all tests
flutter test
```

## Architecture Overview

### Folder Structure
- **`lib/core/`** - Core application components
  - `providers/` - State management using Provider pattern (ThemeProvider, HistoryProvider, LanguageProvider, etc.)
  - `routes/` - App navigation routing definitions
  - `theme/` - App theming system with light/dark mode support

- **`lib/features/`** - Feature-based modular architecture
  - `calculator/` - Main calculator functionality with Bangla numeral support
  - `ai_integration/` - OpenAI ChatGPT integration for AI-powered math assistance
  - `auth/` - Firebase authentication (login, signup, profile)
  - `history/` - Calculation history with save/search functionality
  - `todo/` - Todo list management
  - `settings/` - App settings and permissions
  - `welcome/` - Onboarding screens
  - `drive/` - File management features

- **`lib/shared/`** - Reusable UI components
  - `widgets/` - Common widgets used across features

- **`lib/utils/`** - Utility functions and helpers
  - `helpers/` - Helper classes (SoundManager, etc.)
  - `services/` - Service classes (NotificationService, AlarmService)

- **`lib/services/`** - External service integrations

### Key Design Patterns
- **Provider Pattern** - State management across the app
- **Feature-based Architecture** - Each feature is self-contained with screens, widgets, and logic
- **Repository Pattern** - Data access abstraction (evident in providers)

## Language Support
The app supports bilingual functionality (Bengali and English):
- Bangla numerals (০১২৩৪৫৬৭৮৯) are converted to English numerals for calculations
- UI text switches based on `LanguageProvider` state
- Comments in Dart code are written in Bengali for better developer understanding

## Key Dependencies & Services

### Major Packages
- **`provider`** - State management
- **`firebase_core/firebase_auth`** - Authentication
- **`google_sign_in`** - Google OAuth integration  
- **`chat_gpt_sdk`** - OpenAI ChatGPT integration
- **`shared_preferences`** - Local data persistence
- **`audioplayers`** - Sound effects for button interactions
- **`sqflite`** - Local database for history/todo storage

### Services Setup
- Firebase configuration is in `lib/firebase_options.dart`
- AI integration requires OpenAI API key configuration (see AI_INTEGRATION_README.md)
- Sound system initializes in main.dart with error handling for non-critical failures

## Development Guidelines

### State Management
- Use Provider pattern for app-wide state
- Provider classes are in `lib/core/providers/`
- Always use `Provider.of<T>(context, listen: false)` for actions, `Consumer<T>` for UI updates

### Theming
- App supports light/dark themes via `ThemeProvider`
- Custom colors can be set dynamically
- Theme data is persisted using SharedPreferences

### Testing
- Widget tests are located in `test/` directory
- Specific test files include: `alarm_test.dart`, `storage_system_test.dart`, `permission_test.dart`
- Run `flutter test` to execute all tests

### AI Integration
- OpenAI API key configuration is handled in AI settings
- Fallback mode available when no API key is configured
- Bilingual prompt support for both Bangla and English queries
- See `AI_INTEGRATION_README.md` for detailed setup instructions

## Error Handling Patterns
- Non-critical service failures (sound, notifications) are logged but don't prevent app startup
- API failures gracefully degrade to fallback responses
- Provider state changes are wrapped with proper error boundaries

## Performance Considerations
- Calculator buttons use RepaintBoundary widgets to reduce rebuilds
- Memoization caches for digit conversion between Bangla/English numerals
- Cached button widgets to improve calculator screen performance