# Contributing Guidelines

## Welcome!

Thank you for your interest in contributing to the Smart City Issue Reporting System! This document provides guidelines and best practices for contributing.

## Code of Conduct

- Be respectful and inclusive
- Welcome newcomers and help them get started
- Provide constructive feedback
- Focus on what is best for the community

## Getting Started

### Prerequisites
- Flutter SDK (>= 3.0.0)
- Git
- IDE (VS Code or Android Studio recommended)
- Firebase account (for testing)

### Setup Development Environment

1. **Fork and Clone**
```bash
git clone https://github.com/YOUR_USERNAME/smart_city.git
cd smart_city
```

2. **Install Dependencies**
```bash
flutter pub get
```

3. **Configure Firebase**
- Follow [FIREBASE_SETUP.md](FIREBASE_SETUP.md)
- Set up your own test Firebase project

4. **Configure API Keys**
```bash
cp lib/core/config/api_config.dart.template lib/core/config/api_config.dart
# Add your API keys
```

5. **Run the App**
```bash
flutter run
```

## Development Workflow

### Branch Strategy

```
main (production)
  ├── develop (integration)
  │   ├── feature/issue-123-add-maps
  │   ├── feature/issue-124-notifications
  │   ├── bugfix/issue-125-auth-error
  │   └── hotfix/critical-security-fix
```

### Branch Naming Convention

- `feature/issue-{number}-{description}` - New features
- `bugfix/issue-{number}-{description}` - Bug fixes
- `hotfix/{description}` - Critical production fixes
- `refactor/{description}` - Code refactoring
- `docs/{description}` - Documentation updates

### Creating a Feature Branch

```bash
git checkout develop
git pull origin develop
git checkout -b feature/issue-123-add-dark-mode
```

## Coding Standards

### Dart Style Guide

Follow the [official Dart style guide](https://dart.dev/guides/language/effective-dart/style)

**Key Points:**
- Use `camelCase` for variables and functions
- Use `PascalCase` for classes
- Use `snake_case` for file names
- Prefer `const` constructors where possible
- Use trailing commas for better formatting

### File Organization

```dart
// 1. Imports (sorted alphabetically)
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../core/theme/app_theme.dart';
import '../../domain/entities/issue.dart';

// 2. Constants
const String kDefaultTitle = 'Smart City';

// 3. Class definition
class MyWidget extends StatelessWidget {
  // 4. Properties
  final String title;
  
  // 5. Constructor
  const MyWidget({Key? key, required this.title}) : super(key: key);
  
  // 6. Overridden methods
  @override
  Widget build(BuildContext context) {
    return Container();
  }
  
  // 7. Private methods
  void _handleAction() {}
}
```

### Widget Composition

**Prefer composition over inheritance:**

```dart
// Good
class IssueCard extends StatelessWidget {
  final Issue issue;
  
  const IssueCard({Key? key, required this.issue}) : super(key: key);
  
  @override
  Widget build(BuildContext context) {
    return Card(
      child: Column(
        children: [
          _buildHeader(),
          _buildContent(),
          _buildFooter(),
        ],
      ),
    );
  }
  
  Widget _buildHeader() => // ...
  Widget _buildContent() => // ...
  Widget _buildFooter() => // ...
}
```

### State Management

Use **Riverpod** for state management:

```dart
// Provider
final issueRepositoryProvider = Provider<IssueRepository>((ref) {
  return IssueRepository();
});

// State Notifier
class IssueNotifier extends StateNotifier<AsyncValue<List<Issue>>> {
  IssueNotifier() : super(const AsyncValue.loading());
  
  Future<void> loadIssues() async {
    state = const AsyncValue.loading();
    try {
      final issues = await _repository.getIssues();
      state = AsyncValue.data(issues);
    } catch (e, stack) {
      state = AsyncValue.error(e, stack);
    }
  }
}

// Consumer
class IssueList extends ConsumerWidget {
  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final issuesAsync = ref.watch(issuesProvider);
    
    return issuesAsync.when(
      data: (issues) => ListView.builder(/* ... */),
      loading: () => CircularProgressIndicator(),
      error: (error, _) => Text('Error: $error'),
    );
  }
}
```

### Error Handling

```dart
try {
  final result = await repository.getData();
  return Right(result);
} on NetworkException catch (e) {
  AppLogger.error('Network error', e);
  return Left(NetworkFailure('Connection failed'));
} catch (e, stackTrace) {
  AppLogger.error('Unexpected error', e, stackTrace);
  return Left(ServerFailure('An error occurred'));
}
```

### Logging

```dart
import '../../core/utils/logger.dart';

// Use appropriate log levels
AppLogger.debug('Debug information');
AppLogger.info('Information message');
AppLogger.warning('Warning message');
AppLogger.error('Error message', error, stackTrace);
```

## Testing

### Unit Tests

```dart
// test/domain/entities/issue_test.dart
void main() {
  group('Issue', () {
    test('should create issue with required fields', () {
      final issue = Issue(
        id: '1',
        title: 'Test Issue',
        // ...
      );
      
      expect(issue.id, '1');
      expect(issue.title, 'Test Issue');
    });
  });
}
```

### Widget Tests

```dart
// test/presentation/widgets/issue_card_test.dart
void main() {
  testWidgets('IssueCard displays issue title', (tester) async {
    final issue = Issue(/* ... */);
    
    await tester.pumpWidget(
      MaterialApp(
        home: IssueCard(issue: issue),
      ),
    );
    
    expect(find.text(issue.title), findsOneWidget);
  });
}
```

### Run Tests

```bash
# All tests
flutter test

# Specific test file
flutter test test/domain/entities/issue_test.dart

# With coverage
flutter test --coverage
```

## Commit Messages

### Format

```
<type>(<scope>): <subject>

<body>

<footer>
```

### Types
- `feat`: New feature
- `fix`: Bug fix
- `docs`: Documentation changes
- `style`: Code style changes (formatting)
- `refactor`: Code refactoring
- `test`: Adding or updating tests
- `chore`: Build process or tooling changes

### Examples

```bash
feat(issues): add image compression before upload

Compress images to reduce upload time and storage costs.
Uses image package with 85% quality setting.

Closes #123
```

```bash
fix(auth): handle network timeout during sign in

Add timeout handling and retry logic for authentication
requests to improve reliability on slow connections.

Fixes #456
```

## Pull Request Process

### Before Creating PR

1. **Update from develop**
```bash
git checkout develop
git pull origin develop
git checkout your-feature-branch
git rebase develop
```

2. **Run tests**
```bash
flutter test
```

3. **Format code**
```bash
flutter format lib/
```

4. **Analyze code**
```bash
flutter analyze
```

### Creating PR

1. **Push your branch**
```bash
git push origin feature/issue-123-add-feature
```

2. **Create Pull Request on GitHub**
- Base branch: `develop`
- Compare branch: `feature/issue-123-add-feature`

3. **Fill PR Template**
```markdown
## Description
Brief description of changes

## Type of Change
- [ ] Bug fix
- [ ] New feature
- [ ] Breaking change
- [ ] Documentation update

## Testing
- [ ] Unit tests pass
- [ ] Widget tests pass
- [ ] Tested on Android
- [ ] Tested on iOS
- [ ] Tested on Web

## Screenshots
(if applicable)

## Related Issues
Closes #123
```

### PR Review Process

- At least one approval required
- All CI checks must pass
- Code review comments must be addressed
- No merge conflicts

## Code Review Guidelines

### For Authors
- Keep PRs small and focused
- Provide context in description
- Respond to feedback promptly
- Don't take feedback personally

### For Reviewers
- Be respectful and constructive
- Focus on the code, not the person
- Explain the "why" in comments
- Approve when satisfied

## Documentation

### Code Documentation

```dart
/// Calculates the SLA deadline based on issue urgency.
///
/// Returns a [DateTime] representing when the issue must be resolved.
/// The deadline is calculated from the current time plus:
/// - Critical: 4 hours
/// - High: 24 hours
/// - Medium: 72 hours
/// - Low: 168 hours
///
/// Example:
/// ```dart
/// final deadline = calculateSlaDeadline('high');
/// // Returns DateTime 24 hours from now
/// ```
DateTime calculateSlaDeadline(String urgency) {
  // Implementation
}
```

### README Updates

When adding features, update:
- README.md - Feature list
- API_DOCUMENTATION.md - If adding APIs
- ARCHITECTURE.md - If changing structure

## Issue Reporting

### Bug Reports

Use the bug report template:
```markdown
**Description**
Clear description of the bug

**To Reproduce**
1. Go to '...'
2. Click on '...'
3. See error

**Expected Behavior**
What should happen

**Screenshots**
If applicable

**Environment**
- OS: [Android/iOS/Web]
- Device: [e.g., Pixel 6]
- App Version: [e.g., 1.0.0]
```

### Feature Requests

Use the feature request template:
```markdown
**Problem Statement**
What problem does this solve?

**Proposed Solution**
How should it work?

**Alternatives Considered**
Other approaches

**Additional Context**
Any other information
```

## Release Process

1. **Version Bump**
```yaml
# pubspec.yaml
version: 1.1.0+2  # MAJOR.MINOR.PATCH+BUILD
```

2. **Changelog Update**
```markdown
## [1.1.0] - 2024-01-15
### Added
- Dark mode support
- Offline issue reporting

### Fixed
- Authentication timeout issue
- Map loading on slow connections
```

3. **Create Release Branch**
```bash
git checkout -b release/v1.1.0
```

4. **Tag Release**
```bash
git tag v1.1.0
git push origin v1.1.0
```

## Questions?

- Create an issue for questions
- Join discussions in Issues section
- Email: support@smartcity.com

## Recognition

Contributors will be recognized in:
- CONTRIBUTORS.md file
- Release notes
- Project README

Thank you for contributing! 🎉
