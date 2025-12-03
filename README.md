# Sublime HR - Candidate Profile Management App

A Flutter application for managing candidate profiles with dynamic form generation, offline support, and submission history tracking.

## 📱 Overview

Sublime HR is an enterprise-grade Flutter application that dynamically generates candidate profile forms from JSON configuration. The app features offline-first architecture, form validation, and a complete submission history system.

## ✨ Features

### Core Features
- **Dynamic Form Generation**: Forms are generated from JSON configuration files
- **Offline Support**: Full functionality works offline with local data persistence
- **Form Validation**: Comprehensive validation including email, phone numbers, and required fields
- **Submission History**: Track all submitted profiles with detailed view
- **Clean UI/UX**: Modern, enterprise-grade interface with smooth animations
- **Splash Screen**: Custom splash screen with app branding
- **Authentication**: Login system with session management

### Form Features
- **Section-based Layout**: Fields organized into logical sections (Basic Details, Location, etc.)
- **Multiple Field Types**: Text inputs, dropdowns, number fields
- **Child Sections**: Support for repeatable sections (Education, Work Experience)
- **Required Field Validation**: Visual indicators and validation rules
- **Auto-save Drafts**: Form data automatically saved as you type

## 🏗️ Architecture

The project follows **Clean Architecture** principles with **BLoC** pattern for state management:

```
lib/
├── core/                    # Core utilities and shared code
│   ├── constants/           # App constants (colors, etc.)
│   ├── theme/               # App theme configuration
│   └── widgets/             # Reusable widgets
├── features/                # Feature modules
│   ├── splash/              # Splash screen
│   ├── login/               # Authentication
│   │   ├── data/           # Data layer (repositories, data sources)
│   │   ├── domain/         # Domain layer (entities, repositories, use cases)
│   │   └── presentation/  # Presentation layer (BLoC, pages)
│   ├── profile/             # Profile form
│   └── history/            # Submission history
└── app.dart                 # App configuration and routing
```

### Architecture Layers

1. **Presentation Layer**: UI components, BLoC for state management
2. **Domain Layer**: Business logic, entities, use cases, repository interfaces
3. **Data Layer**: Repository implementations, data sources (local/remote)

## 🛠️ Tech Stack

- **Framework**: Flutter 3.24+
- **Language**: Dart 3.5.3+
- **State Management**: BLoC (flutter_bloc)
- **Local Storage**: SharedPreferences
- **Architecture**: Clean Architecture
- **Dependency Injection**: RepositoryProvider (flutter_bloc)

### Key Packages

```yaml
dependencies:
  flutter_bloc: ^8.1.6        # State management
  shared_preferences: ^2.2.2   # Local storage
  equatable: ^2.0.5           # Value equality
  intl: ^0.19.0               # Internationalization
  flutter_native_splash: ^2.4.4  # Splash screen
  flutter_launcher_icons: ^0.14.4 # App icons
```

## 📁 Project Structure

```
sublime_app/
├── lib/
│   ├── core/
│   │   ├── constants/
│   │   │   └── app_colors.dart
│   │   ├── theme/
│   │   │   └── app_theme.dart
│   │   └── widgets/
│   │       └── primary_button.dart
│   ├── features/
│   │   ├── splash/
│   │   │   └── presentation/
│   │   │       └── pages/
│   │   │           └── splash_page.dart
│   │   ├── login/
│   │   │   ├── data/
│   │   │   │   └── repositories/
│   │   │   │       └── auth_repository_impl.dart
│   │   │   ├── domain/
│   │   │   │   ├── repositories/
│   │   │   │   │   └── auth_repository.dart
│   │   │   │   └── usecases/
│   │   │   │       └── login_usecases.dart
│   │   │   └── presentation/
│   │   │       ├── bloc/
│   │   │       │   ├── login_bloc.dart
│   │   │       │   ├── login_event.dart
│   │   │       │   └── login_state.dart
│   │   │       └── pages/
│   │   │           └── login_page.dart
│   │   ├── profile/
│   │   │   ├── data/
│   │   │   │   ├── datasources/
│   │   │   │   │   ├── profile_local_data_source.dart
│   │   │   │   │   └── profile_remote_data_source.dart
│   │   │   │   └── repositories/
│   │   │   │       └── profile_repository_impl.dart
│   │   │   ├── domain/
│   │   │   │   ├── entities/
│   │   │   │   │   ├── form_schema.dart
│   │   │   │   │   └── profile_draft.dart
│   │   │   │   ├── repositories/
│   │   │   │   │   └── profile_repository.dart
│   │   │   │   └── usecases/
│   │   │   │       └── profile_usecases.dart
│   │   │   └── presentation/
│   │   │       ├── bloc/
│   │   │       │   ├── profile_bloc.dart
│   │   │       │   ├── profile_event.dart
│   │   │       │   └── profile_state.dart
│   │   │       ├── pages/
│   │   │       │   └── profile_page.dart
│   │   │       └── widgets/
│   │   │           └── profile_section_card.dart
│   │   └── history/
│   │       ├── data/
│   │       │   └── repositories/
│   │       │       └── history_repository_impl.dart
│   │       ├── domain/
│   │       │   ├── entities/
│   │       │   │   └── history_entry.dart
│   │       │   └── repositories/
│   │       │       └── history_repository.dart
│   │       └── presentation/
│   │           ├── bloc/
│   │           │   ├── history_bloc.dart
│   │           │   ├── history_event.dart
│   │           │   └── history_state.dart
│   │           └── pages/
│   │               └── history_page.dart
│   ├── app.dart
│   └── main.dart
├── asset/
│   ├── Assingment JSON.json    # Form configuration
│   └── icon_app.png            # App icon
└── pubspec.yaml
```

## 🚀 Getting Started

### Prerequisites

- Flutter SDK 3.24 or higher
- Dart 3.5.3 or higher
- Android Studio / VS Code with Flutter extensions
- Android SDK / Xcode (for mobile development)

### Installation

1. **Clone the repository**
   ```bash
   git clone <repository-url>
   cd sublime_app
   ```

2. **Install dependencies**
   ```bash
   flutter pub get
   ```

3. **Generate splash screen and app icons**
   ```bash
   flutter pub run flutter_native_splash:create
   flutter pub run flutter_launcher_icons
   ```

4. **Run the app**
   ```bash
   flutter run
   ```

## 📖 Usage

### Login
- Use any email address (must contain `@`)
- Password must be at least 6 characters
- Example: `test@sublimehr.com` / `password123`

### Profile Form
1. Fill in the required fields
2. Fields are validated in real-time:
   - **Email**: Must be valid email format
   - **Mobile**: Must be exactly 10 digits
   - **Pincode**: Must be exactly 6 digits
3. Add multiple entries for Education and Work Experience sections
4. Submit the form (all validations must pass)

### History
- Tap the history icon in the profile screen
- View all submitted profiles
- Tap any entry to see full details
- Delete individual entries or clear all history

## 🎨 UI/UX Features

### Design System
- **Primary Color**: `#0093dd` (Blue)
- **Secondary Color**: `#0b1f3a` (Dark Blue)
- **Background**: White with subtle gradients
- **Typography**: Clean, readable fonts with proper hierarchy

### Key UI Components
- **Gradient Login Screen**: Modern gradient background with card-based form
- **Section Cards**: Clean cards with colored accent bars
- **Animated Splash**: Smooth scale animation with app branding
- **History Cards**: Informative cards with icons and timestamps
- **Validation Feedback**: Clear error messages and visual indicators

## 🔧 Configuration

### Form Configuration
The form structure is defined in `asset/Assingment JSON.json`. This JSON file contains:
- Field definitions (name, type, validation rules)
- Section organization
- Child sections (Education, Work Experience)
- Dropdown options (with mock data injection)

### Mock Data
Mock dropdown values are injected in `profile_remote_data_source.dart` for fields like:
- Job IDs
- Designations
- Countries, States, Cities
- Education Levels

## 📱 Offline Support

The app is fully functional offline:
- Form schema is cached in SharedPreferences
- Draft data is auto-saved locally
- Submission history is stored locally
- All data persists across app restarts

## 🧪 Testing

Run tests with:
```bash
flutter test
```

Run static analysis:
```bash
flutter analyze
```

## 📦 Building

### Android
```bash
flutter build apk --release
```

### iOS
```bash
flutter build ios --release
```

## 🔐 Data Storage

- **SharedPreferences**: Used for:
  - Form schema caching
  - Draft data storage
  - Submission history
  - Authentication state

## 🎯 Key Features Explained

### Dynamic Form Generation
Forms are generated from JSON configuration, allowing:
- Easy form structure changes without code modifications
- Support for various field types
- Flexible section organization

### BLoC Pattern
- Separation of business logic from UI
- Testable and maintainable code
- Reactive state management

### Clean Architecture
- Clear separation of concerns
- Dependency inversion
- Easy to test and maintain

## 📝 Notes

- The app uses mock API calls (simulated network delay)
- All data is stored locally using SharedPreferences
- Form validation is comprehensive and user-friendly
- History feature allows tracking all submissions

## 🤝 Contributing

1. Follow the existing architecture patterns
2. Maintain clean code principles
3. Add appropriate tests
4. Update documentation as needed

## 📄 License

This project is private and not intended for public distribution.

---

**Built with ❤️ using Flutter**
