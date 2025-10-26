# Contributing to Flutter Face Analysis App

Thank you for your interest in contributing to this project! This document provides guidelines for contributing to the Flutter Face Analysis App.

## 🚀 Getting Started

1. Fork the repository
2. Clone your fork locally
3. Create a new branch for your feature or bugfix
4. Make your changes
5. Test your changes thoroughly
6. Submit a pull request

## 📋 Development Setup

### Prerequisites
- Flutter 3.24+
- Dart 3.0+
- Android Studio / Xcode (for mobile development)
- VS Code (recommended)

### Setup Steps
```bash
# Clone the repository
git clone https://github.com/takayasato/flutter-face-analysis.git
cd flutter-face-analysis

# Install dependencies
flutter pub get

# Run the app
flutter run
```

## 🎯 Areas for Contribution

### Bug Fixes
- Fix animation issues
- Improve face detection accuracy
- Resolve platform-specific bugs
- Fix UI/UX issues

### New Features
- Add new face analysis features
- Implement additional animation effects
- Add new UI components
- Improve accessibility

### Documentation
- Improve README
- Add code comments
- Create tutorials
- Update API documentation

### Testing
- Add unit tests
- Add widget tests
- Add integration tests
- Improve test coverage

## 📝 Code Style

### Dart/Flutter
- Follow [Dart Style Guide](https://dart.dev/guides/language/effective-dart/style)
- Use meaningful variable and function names
- Add comments for complex logic
- Keep functions small and focused

### File Organization
```
lib/
├── main.dart
├── screens/
│   └── face_analysis_screen.dart
├── widgets/
│   └── face_painter.dart
├── utils/
└── constants/
```

### Naming Conventions
- Use `camelCase` for variables and functions
- Use `PascalCase` for classes
- Use `snake_case` for file names
- Use descriptive names

## 🧪 Testing

### Running Tests
```bash
# Run all tests
flutter test

# Run specific test file
flutter test test/face_analysis_test.dart

# Run with coverage
flutter test --coverage
```

### Test Structure
```dart
group('FaceAnalysisScreen', () {
  testWidgets('should display image picker buttons', (tester) async {
    // Test implementation
  });
  
  testWidgets('should start animation when image is selected', (tester) async {
    // Test implementation
  });
});
```

## 📱 Platform Testing

### Android
- Test on different screen sizes
- Test with different Android versions
- Test camera and gallery permissions

### iOS
- Test on different devices
- Test with different iOS versions
- Test camera and photo library permissions

### Web
- Test on different browsers
- Test responsive design
- Test image upload functionality

## 🐛 Bug Reports

When reporting bugs, please include:

1. **Description**: Clear description of the issue
2. **Steps to Reproduce**: Detailed steps to reproduce the bug
3. **Expected Behavior**: What should happen
4. **Actual Behavior**: What actually happens
5. **Environment**: 
   - Flutter version
   - Dart version
   - Platform (Android/iOS/Web)
   - Device/Emulator details
6. **Screenshots**: If applicable
7. **Logs**: Relevant error logs

## 💡 Feature Requests

When requesting features, please include:

1. **Description**: Clear description of the feature
2. **Use Case**: Why this feature would be useful
3. **Proposed Solution**: How you think it should work
4. **Alternatives**: Other solutions you've considered
5. **Additional Context**: Any other relevant information

## 🔄 Pull Request Process

1. **Create a Branch**: Create a feature branch from `main`
2. **Make Changes**: Implement your changes
3. **Test**: Ensure all tests pass
4. **Document**: Update documentation if needed
5. **Submit PR**: Create a pull request with a clear description

### PR Template
```markdown
## Description
Brief description of changes

## Type of Change
- [ ] Bug fix
- [ ] New feature
- [ ] Breaking change
- [ ] Documentation update

## Testing
- [ ] Tests pass locally
- [ ] Tested on Android
- [ ] Tested on iOS
- [ ] Tested on Web

## Checklist
- [ ] Code follows style guidelines
- [ ] Self-review completed
- [ ] Documentation updated
- [ ] No breaking changes
```

## 📞 Communication

- **Issues**: Use GitHub Issues for bug reports and feature requests
- **Discussions**: Use GitHub Discussions for general questions
- **Pull Requests**: Use PR comments for code review discussions

## 📄 License

By contributing, you agree that your contributions will be licensed under the MIT License.

## 🙏 Recognition

Contributors will be recognized in the project's README and release notes.

Thank you for contributing! 🎉
