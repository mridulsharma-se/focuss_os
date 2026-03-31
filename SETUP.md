# We Focus OS - Setup & Configuration Guide

A complete production-ready notification filtering system for Android built with Flutter.

## Prerequisites

- Flutter SDK (3.13.0 or higher)
- Android SDK (API level 28+)
- Kotlin 1.8+
- Android Studio or VS Code with Flutter extension

## Project Structure

```
we_focus_os/
├── lib/
│   ├── main.dart                    # App entry point
│   ├── config/
│   │   ├── theme/                   # UI theme configuration
│   │   └── routes/                  # Navigation setup
│   ├── core/
│   │   ├── classifiers/             # Classification logic
│   │   ├── di/                      # Dependency injection
│   │   └── services/                # Platform channels & local storage
│   ├── data/
│   │   ├── datasources/             # Local storage implementations
│   │   ├── models/                  # Data transfer objects
│   │   └── repositories/            # Repository implementations
│   ├── domain/
│   │   ├── entities/                # Business logic models
│   │   ├── repositories/            # Repository interfaces
│   │   └── usecases/                # Business logic
│   └── presentation/
│       ├── screens/                 # UI screens
│       └── providers/               # Riverpod state management
├── android/
│   └── app/src/main/
│       ├── kotlin/com/wefocus/os/   # Kotlin/Android native code
│       └── AndroidManifest.xml      # Android configuration
└── pubspec.yaml                     # Flutter dependencies
```

## Installation Steps

### 1. Clone/Setup Project

```bash
cd /path/to/project
flutter pub get
```

### 2. Generate Code

The project uses code generation for JSON serialization and Freezed data classes:

```bash
# Generate all necessary files
flutter pub run build_runner build --delete-conflicting-outputs

# Or watch for changes during development
flutter pub run build_runner watch
```

### 3. Android Setup

#### Permissions Configuration

All required permissions are already declared in `AndroidManifest.xml`:

- `BIND_NOTIFICATION_LISTENER_SERVICE` - Required to access notifications
- `POST_NOTIFICATIONS` - Required to post notifications (Android 13+)
- `READ_CONTACTS` - Optional, for contact-based rules

#### Build Configuration

```bash
# Ensure Android compileSdkVersion is 34 or higher
# Edit android/app/build.gradle if needed

# Build the APK
flutter build apk --release

# Or for development
flutter run
```

### 4. Request Notification Access

The app requires notification listener permission. After first launch:

1. Open the app
2. Go to Settings
3. Tap "Request Notification Access"
4. Select "We Focus OS" and enable "Allow"

## Key Features Implementation

### 1. Notification Listener

**File**: `android/app/src/main/kotlin/com/wefocus/os/notifications/NotificationListenerService.kt`

The service listens to all incoming notifications and extracts:
- App name & package name
- Notification title & content
- Timestamp
- Notification key (for actions)

Captured notifications are sent to Flutter via MethodChannel.

### 2. Classification Engine

**File**: `lib/core/classifiers/rule_based_classifier.dart`

Three-step classification process:

```dart
// Step 1: Get all rules sorted by priority
final rules = await repository.getAllRules();

// Step 2: Evaluate rules in order
for (final rule in rules) {
    if (_ruleMatches(rule, notification)) {
        return (importance, matchedRuleId);
    }
}

// Step 3: Return default (unknown)
return (NotificationImportance.unknown, null);
```

**Rule Types**:
- `packageName`: Match by app package (supports wildcards)
- `keyword`: Match notification text
- `contact`: Match by contact number/email (future)
- `appCategory`: Match by app category (future)

### 3. Decision Actions

Based on importance classification:

```
IMPORTANT → Allow (show immediately)
NOT IMPORTANT → Choose:
  ├─ Block (hide completely)
  ├─ Silence (hide sound/vibration)
  └─ Delay (show after X seconds)
```

### 4. Focus Mode

Enables Deep Focus with:
- Allowed apps list
- Priority contacts
- Call handling preference

When enabled, only these apps/contacts can interrupt.

## AI Model Integration (Future)

### Design for ML Integration

The classifier is abstracted via `NotificationClassifier` interface:

```dart
abstract class NotificationClassifier {
  Future<NotificationImportance> classify(NotificationEntity notification);
  String? getMatchInfo(NotificationEntity notification);
}
```

### Steps to Add ML Model

**1. Create ML Classifier Implementation**:

```dart
class MLNotificationClassifier implements NotificationClassifier {
  final TensorFlowLiteModel _model;
  
  @override
  Future<NotificationImportance> classify(
    NotificationEntity notification
  ) async {
    // 1. Extract features from notification
    final features = _extractFeatures(notification);
    
    // 2. Run inference
    final output = await _model.predict(features);
    
    // 3. Convert output to importance
    return _mapOutputToImportance(output);
  }
  
  List<double> _extractFeatures(NotificationEntity notification) {
    return [
      // Text embedding of title
      // Text embedding of content
      // App category embedding
      // Hour of day (normalized)
      // Day of week (normalized)
    ];
  }
}
```

**2. Hybrid Classifier (Rules + ML)**:

```dart
class HybridClassifier implements NotificationClassifier {
  final RuleBasedClassifier rules;
  final MLNotificationClassifier ml;
  
  @override
  Future<NotificationImportance> classify(
    NotificationEntity notification
  ) async {
    // Try rules first (faster)
    final (ruleImportance, ruleMatched) = rules.classify(notification);
    
    if (ruleMatched != null) {
      return ruleImportance; // Rule matched, use it
    }
    
    // Fall back to ML for unknown cases
    return ml.classify(notification);
  }
}
```

**3. Update Repository**:

```dart
// In classification_repository_impl.dart
class ClassificationRepositoryImpl implements ClassificationRepository {
  late NotificationClassifier _classifier;
  
  ClassificationRepositoryImpl(this.dataSource) {
    // Initialize hybrid classifier
    _classifier = HybridClassifier(
      rules: RuleBasedClassifier([]),
      ml: MLNotificationClassifier(model),
    );
  }
  
  @override
  Future<(NotificationImportance, String?)> classify(
    NotificationEntity notification,
  ) async {
    return _classifier.classify(notification);
  }
}
```

### Recommended ML Models

1. **TensorFlow Lite** (on-device)
   - Text embedding model (TFLite Text Encoder)
   - Classification model (2-3 MB)
   - Pros: Privacy, fast, battery efficient
   - Cons: Limited accuracy

2. **On-device ML Kit** (Google)
   - Uses pre-trained models
   - Easy integration
   - Pros: Good accuracy, free
   - Cons: Requires Google Play Services

3. **API-based** (Cloud)
   - Send to backend for classification
   - Can use GPT, Claude, custom models
   - Pros: High accuracy, continuous learning
   - Cons: Battery, internet, privacy

### Training Data Collection

```dart
// Automatic collection during usage
class NotificationStats {
  final String appName;
  final String title;
  final String content;
  final NotificationImportance userClassification; // User feedback
  final DateTime timestamp;
}

// Store for offline training
Future<void> _recordUserFeedback(
  String notificationId,
  NotificationImportance importance,
) async {
  final stats = NotificationStats(...);
  await _statsRepository.save(stats);
}
```

## State Management (Riverpod)

The app uses **Riverpod** for state management with clear provider hierarchy:

```
providers/
├── notification_provider    # Notification data & mutations
├── classification_provider  # Rules management
└── focus_mode_provider      # Focus mode state
```

**Example: Adding a notification**:

```dart
// In a widget
ref.read(notificationListRefreshProvider.notifier)
    .deleteNotification(id);
```

## Local Storage (Hive)

Non-relational storage for speed and simplicity:

```
Boxes:
├── notifications     → Stores NotificationModel
├── classification_rules → Stores ClassificationRuleModel
├── focus_mode       → Stores focus mode settings
└── app_settings     → Stores app preferences
```

### Querying Examples

```dart
// Get all notifications
final box = HiveService.getNotificationsBox();
final all = box.values.toList();

// Add rule
final rulesBox = HiveService.getRulesBox();
await rulesBox.put(rule.id, rule);

// Get focus mode
final focusBox = HiveService.getFocusModeBox();
final isEnabled = focusBox.get('focus_mode', defaultValue: false);
```

## Platform Communication (MethodChannel)

The Android native layer communicates with Dart via MethodChannel:

```
Android (Kotlin) ←→ MethodChannel ←→ Dart (Flutter)
```

### Calls from Flutter → Android

```dart
// request_notification_access
await NotificationService.requestNotificationAccess();

// executeAction
await NotificationService.executeAction(
  notificationKey,
  'block', // or 'silence', 'delay'
);
```

### Calls from Android → Flutter

```kotlin
// Send notification to Flutter
methodChannel.invokeMethod(
  "onNotificationReceived",
  notificationData, // Map<String, dynamic>
)
```

### Setting Up Callbacks

```dart
NotificationService.setupIncomingNotificationCallback((notification) {
  // Handle incoming notification
  // Save to database
  // Classify
  // Execute action
});
```

## Building for Production

### 1. Create Signing Key

```bash
keytool -genkey -v -keystore ~/upload-keystore.jks \
  -keyalg RSA -keysize 2048 -validity 10950 \
  -alias upload-key
```

### 2. Configure Signing

Create `android/key.properties`:

```properties
storeFile=/path/to/upload-keystore.jks
storePassword=<password>
keyPassword=<password>
keyAlias=upload-key
```

### 3. Build Release APK

```bash
flutter build apk --release
```

Output: `build/app/outputs/apk/release/app-release.apk`

### 4. Build AAB for Play Store

```bash
flutter build appbundle --release
```

## Performance Optimization

### 1. Notification Processing

- Run classification asynchronously
- Batch database writes
- Cache rules in memory (with timeout)

### 2. Memory Management

- Use `const` constructors everywhere
- Dispose controllers properly
- Limit notification history (e.g., 1000 recent)

### 3. Battery Usage

- Avoid polling - use listener service
- Batch action execution
- Use AlarmManager for delayed notifications

### Example Optimization

```dart
// Cache rules to avoid repeated database access
final rulesCache = _cache(
  duration: const Duration(hours: 1),
  fetch: () async {
    return repository.getAllRules();
  },
);
```

## Testing

### Unit Tests

```dart
test('rule based classifier should match package name', () {
  final rule = ClassificationRule(
    type: RuleType.packageName,
    value: 'com.instagram',
    action: RuleAction.block,
    // ...
  );
  
  final notification = NotificationEntity(
    packageName: 'com.instagram',
    // ...
  );
  
  final classifier = RuleBasedClassifier([rule]);
  final (importance, matched) = classifier.classify(notification);
  
  expect(importance, NotificationImportance.notImportant);
  expect(matched, rule.id);
});
```

### Widget Tests

```dart
testWidgets('focus mode card should show active state', (tester) async {
  await tester.pumpWidget(
    MaterialApp(
      home: FocusModeCard(
        focusMode: FocusMode(
          isEnabled: true,
          allowedApps: ['com.whatsapp'],
          // ...
        ),
      ),
    ),
  );
  
  expect(find.text('Active'), findsOneWidget);
  expect(find.byType(Switch), findsOneWidget);
});
```

## Troubleshooting

### Notification Access Not Working

1. Check permissions in AndroidManifest.xml
2. Verify app is enabled in Settings → Notifications → Special app access
3. Clear app cache: `adb shell pm clear com.wefocus.os`

### Build Errors

```bash
# Clean build
flutter clean
flutter pub get
flutter pub run build_runner build --delete-conflicting-outputs

# Full rebuild
flutter run --release
```

### MethodChannel Errors

1. Ensure method names match between Dart & Kotlin
2. Check channel name: `com.wefocus.os/notifications`
3. Verify data types in Map match between both sides

## API Reference

### NotificationService

```dart
// Initialize
await NotificationService.init();

// Check permission
bool hasAccess = await NotificationService.hasNotificationAccess();

// Request permission
bool granted = await NotificationService.requestNotificationAccess();

// Execute action on notification
await NotificationService.executeAction(notificationKey, 'block');

// Dismiss notification
await NotificationService.dismissNotification(notificationKey);

// Setup callback for new notifications
NotificationService.setupIncomingNotificationCallback((notification) {
  // Handle notification
});
```

### Classification

```dart
// Classify a notification
final useCase = ref.read(classifyNotificationUseCaseProvider);
final (importance, matchedRule) = await useCase(notification);

// Add rule
final useCase = ref.read(manageRulesUseCaseProvider);
await useCase.addRule(rule);

// Get all rules
final rules = await useCase.getAllRules();
```

## Next Steps & Future Enhancements

1. **ML Model Integration** - Add on-device classification
2. **Contact Matching** - Match by contact name/number
3. **App Categories** - Use Play Store API for categorization
4. **Analytics** - Track classification accuracy
5. **Sync** - Sync rules across devices
6. **Widgets** - Home screen widget for quick toggle
7. **System Integration** - Deep OS integration (future OS project)

## License

MIT License - Feel free to modify and distribute

## Support

For issues or questions, check the troubleshooting section or report GitHub issues.
