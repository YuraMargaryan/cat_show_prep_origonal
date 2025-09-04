# Cat Show Prep

A comprehensive Flutter application designed to help cat owners prepare for cat shows. Built with iOS-style design using Cupertino widgets.

## Features

### 🐱 Pet Management
- Add and manage your cats with photos
- Store breed information, achievements, and vaccination records
- View detailed pet profiles

### 📅 Show Management
- Schedule and track upcoming cat shows
- Set reminders for show dates
- Store show locations and descriptions

### 📝 Notes & Preparation
- Create and organize preparation notes
- Track preparation items by categories (documents, grooming, food, accessories)
- Mark items as completed

### 🔔 Notifications
- Local notifications for show reminders
- Customizable notification settings

## Technical Stack

- **Framework**: Flutter 3.8+
- **Language**: Dart
- **Database**: SQLite with Drift ORM
- **State Management**: Provider
- **Navigation**: Auto Route
- **UI**: Cupertino (iOS-style) widgets
- **Platform**: iOS (primary), Android compatible

## Getting Started

### Prerequisites
- Flutter SDK 3.8.1 or higher
- iOS development tools (Xcode for iOS builds)
- Android Studio (for Android development)

### Installation

1. Clone the repository:
```bash
git clone <repository-url>
cd cat_show_prep
```

2. Install dependencies:
```bash
flutter pub get
```

3. Generate code:
```bash
flutter packages pub run build_runner build
```

4. Run the app:
```bash
flutter run
```

### Building for Production

#### iOS
```bash
flutter build ios
```

#### Android
```bash
flutter build apk
```

## Project Structure

```
lib/
├── main.dart                 # App entry point
├── database/                 # Database configuration
│   ├── database.dart         # Drift database setup
│   └── tables.dart           # Database schema
├── providers/               # State management
│   ├── database_provider.dart
│   ├── onboarding_provider.dart
│   └── notification_service.dart
├── router/                  # Navigation
│   └── app_router.dart
└── screens/                 # UI screens
    ├── home/
    ├── cats/
    ├── shows/
    ├── notes/
    ├── preparation/
    ├── settings/
    └── onboarding/
```

## Key Features Implementation

### Database Schema
- **Cats**: Store pet information with photos
- **Shows**: Track upcoming shows with reminders
- **Notes**: Organize preparation notes
- **PreparationItems**: Track preparation checklist items

### State Management
- **DatabaseProvider**: Manages database operations
- **OnboardingProvider**: Handles first-time user experience
- **NotificationService**: Manages local notifications

### UI/UX
- Dark theme with iOS-style design
- Swipe-to-delete functionality
- Form validation with error handling
- Responsive design for different screen sizes

## Contributing

1. Fork the repository
2. Create a feature branch
3. Make your changes
4. Add tests if applicable
5. Submit a pull request

## License

This project is licensed under the MIT License.

## Support

For support and questions, please open an issue in the repository.
