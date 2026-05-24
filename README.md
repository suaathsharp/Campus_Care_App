# Campus Care App 🏫

**Campus Care** is a smart campus issue reporting and resolution system built with **Flutter** and **Dart**. It enables students, staff, and administrators to report, track, and resolve campus-related issues efficiently.

## 📋 Features

- 🎯 **Easy Issue Reporting**: Report campus issues with photos and detailed descriptions
- 📊 **Real-time Tracking**: Track the status of reported complaints in real-time
- 👥 **Multi-Role Support**: Students, Staff, and Admin roles with specific permissions
- 📱 **Cross-Platform**: Works on Android, iOS, and Web
- 🔔 **Smart Notifications**: Get updates on complaint status changes
- 🏆 **Admin Dashboard**: Comprehensive dashboard for administrators
- 📈 **Statistics**: View complaint statistics and trends

## 🛠️ Technology Stack

- **Frontend**: Flutter + Dart
- **State Management**: Provider
- **Package Manager**: Flutter Pub
- **Version Control**: Git & GitHub

### Key Dependencies

```
flutter: ^3.0.0
provider: ^6.1.1
uuid: ^4.3.3
intl: ^0.19.0
image_picker: ^1.0.7
share_plus: ^7.2.2
path_provider: ^2.1.2
```

## 📂 Project Structure

```
lib/
├── core/                    # Shared utilities and constants
│   ├── constants/          # App colors, spacing, strings
│   ├── theme/              # App theming
│   ├── utils/              # Helper utilities
│   └── widgets/            # Reusable widgets
│
├── data/                   # Data layer
│   └── category_data.dart  # Complaint categories
│
├── features/               # Feature modules
│   ├── auth/               # Authentication
│   ├── complaints/         # Complaint management
│   ├── admin/              # Admin features
│   ├── dashboard/          # Dashboard
│   ├── profile/            # User profile
│   └── tracking/           # Issue tracking
│
├── models/                 # Data models
├── navigation/             # App navigation
├── routes/                 # Route definitions
└── main.dart              # App entry point
```

## 🚀 Getting Started

### Prerequisites

- Flutter SDK (>= 3.0.0)
- Dart SDK
- Android Studio or Xcode (for native builds)
- VS Code or Android Studio

### Installation

1. **Clone the repository**
   ```bash
   git clone https://github.com/suaathsharp/Campus_Care_App.git
   cd Campus_Care_App
   ```

2. **Install dependencies**
   ```bash
   flutter pub get
   ```

3. **Run the app**
   ```bash
   # For Android
   flutter run -d android
   
   # For iOS
   flutter run -d ios
   
   # For Web
   flutter run -d web
   ```

4. **Build APK (Android)**
   ```bash
   flutter build apk --release
   ```

5. **Build for iOS**
   ```bash
   flutter build ios --release
   ```

## 📋 Development Workflow

### Creating a New Feature

1. **Create a feature branch**
   ```bash
   git checkout -b feature/your-feature-name
   ```

2. **Make your changes** and test thoroughly

3. **Stage and commit**
   ```bash
   git add .
   git commit -m "Add your feature description"
   ```

4. **Push to GitHub**
   ```bash
   git push -u origin feature/your-feature-name
   ```

5. **Create Pull Request** on GitHub

6. **Merge to main** after code review

### Commit Message Guidelines

Follow this format for clear commit history:

```
[TYPE] Short description

Detailed explanation of changes (optional)

- Bullet point 1
- Bullet point 2
```

**Types:**
- `[FEATURE]` - New feature
- `[FIX]` - Bug fix
- `[REFACTOR]` - Code restructuring
- `[DOCS]` - Documentation
- `[TEST]` - Tests
- `[STYLE]` - Code style (formatting)

**Example:**
```
[FEATURE] Add user profile screen
- Implement profile UI with user details
- Add profile edit functionality
- Add profile picture upload
```

## 🔐 Environment Setup

### Managing Secrets

**Never commit sensitive files:**
- `.env` - Environment variables
- `google-services.json` - Firebase config (Android)
- `GoogleService-Info.plist` - Firebase config (iOS)
- `*.keystore` - Signing keys

**Instead:**
1. Add them to `.gitignore`
2. Create `.env.example` with placeholders
3. Share real files securely with team members

**Example `.env.example`:**
```
API_URL=https://api.example.com
API_KEY=YOUR_API_KEY_HERE
FIREBASE_PROJECT_ID=YOUR_PROJECT_ID
```

## 📊 Testing

Run tests to ensure code quality:

```bash
# Run all tests
flutter test

# Run tests with coverage
flutter test --coverage

# Run specific test file
flutter test test/unit/models/user_model_test.dart
```

## 🔍 Code Quality

### Format Code
```bash
dart format lib/
```

### Analyze Code
```bash
flutter analyze
```

### Fix Issues Automatically
```bash
dart fix --apply
```

## 🤝 Contributing

1. Fork the repository
2. Create a feature branch (`git checkout -b feature/AmazingFeature`)
3. Commit changes (`git commit -m '[FEATURE] Add AmazingFeature'`)
4. Push to branch (`git push origin feature/AmazingFeature`)
5. Open a Pull Request

### Development Guidelines

- Follow Dart/Flutter style guide
- Add tests for new features
- Update documentation
- Keep commits small and focused
- Write clear commit messages

## 🐛 Troubleshooting

### Common Issues

**Build fails with "Package not found"**
```bash
flutter clean
flutter pub get
flutter pub upgrade
```

**Android build errors**
```bash
cd android
./gradlew clean
cd ..
flutter clean
flutter pub get
```

**iOS build errors**
```bash
cd ios
rm -rf Pods
rm -rf Podfile.lock
cd ..
flutter clean
flutter pub get
flutter run -d ios
```

## 📚 Additional Resources

- [Flutter Documentation](https://flutter.dev/docs)
- [Dart Documentation](https://dart.dev/guides)
- [Provider Package](https://pub.dev/packages/provider)
- [Flutter Best Practices](https://flutter.dev/docs/testing/best-practices)

## 📄 License

This project is licensed under the MIT License - see [LICENSE](LICENSE) file for details.

## 👨‍💻 Author

**Suaath Sharp**
- GitHub: [@suaathsharp](https://github.com/suaathsharp)
- Email: suaathsharp@gmail.com

## 🙏 Acknowledgments

- Flutter team for the amazing framework
- All contributors who help improve this project

---

**Made with ❤️ for campus communities**
