# We Focus OS - Quick Start Guide

Get the app running in 5 minutes.

## Prerequisites

```bash
# Check Flutter
flutter --version  # Should be 3.13.0 or higher

# Check Android SDK
flutter doctor     # Should show Android SDK ✓
```

## Installation

### 1. Setup Project

```bash
cd /path/to/we_focus_os
flutter pub get
```

### 2. Generate Code

```bash
flutter pub run build_runner build --delete-conflicting-outputs
```

### 3. Run on Device/Emulator

```bash
flutter run
```

After app launches:
1. Go to Settings
2. Tap "Request Notification Access"
3. Enable "We Focus OS" in notification settings

## Key Screens

### Dashboard (Home)
- Shows focus mode status
- Displays today's statistics
- Quick access to other features
- Recent notifications preview

### Notification Log
- View all captured notifications
- Swipe left to delete
- Search & filter (coming soon)

### Whitelist (Focus Mode Settings)
- Add/remove allowed apps
- Manage priority contacts
- Only shown when focus mode is enabled

### Settings (Classification Rules)
- Add custom rules
- Enable/disable rules
- Configure blocking rules
- Set up keyword matching

## Adding Your First Rule

1. Open Settings
2. Tap "+" button
3. Select rule type:
   - **Package Name** - Block apps by package (e.g., `com.instagram`)
   - **Keyword** - Block notifications containing text
4. Set action:
   - **Allow** - Show immediately
   - **Block** - Hide completely
   - **Silence** - Hide sound/vibration
   - **Delay** - Show after delay
5. Tap "Add"

### Example Rules

```
Block Instagram:
├─ Type: Package Name
├─ Value: com.instagram
├─ Action: Block

Allow WhatsApp:
├─ Type: Package Name
├─ Value: com.whatsapp
├─ Action: Allow

Block promotional emails:
├─ Type: Keyword
├─ Value: promotional
├─ Action: Silence
```

## Enabling Focus Mode

1. Open Dashboard
2. Toggle "Deep Focus Mode"
3. Go to "Whitelist" to configure:
   - Allowed apps (can send notifications)
   - Priority contacts (can call)

When enabled:
- Only allowed apps can show notifications
- Calls from priority contacts go through
- Everything else is silenced

## File Structure Quick Reference

```
lib/
├── main.dart                          # Entry point
├── config/
│   ├── theme/app_theme.dart          # UI theme
│   └── routes/app_router.dart         # Navigation
├── core/
│   ├── classifiers/
│   │   ├── rule_based_classifier.dart # Classification logic
│   │   └── classifier_interface.dart  # For future ML
│   ├── di/providers.dart              # Dependency injection
│   └── services/
│       ├── notification_service.dart  # Android communication
│       └── hive_service.dart          # Local storage
├── data/
│   ├── datasources/                   # Storage implementations
│   ├── models/                        # Data transfer objects
│   └── repositories/                  # Repository implementations
├── domain/
│   ├── entities/                      # Business models
│   ├── repositories/                  # Repository interfaces
│   └── usecases/                      # Business logic
└── presentation/
    ├── providers/                     # State management
    └── screens/
        ├── dashboard/
        ├── notification_log/
        ├── whitelist/
        └── settings/

android/
├── app/src/main/
│   ├── kotlin/com/wefocus/os/
│   │   ├── MainActivity.kt           # Main Android activity
│   │   └── notifications/
│   │       ├── NotificationListenerService.kt
│   │       └── NotificationActionService.kt
│   └── AndroidManifest.xml           # Android permissions
```

## Common Tasks

### Add a New Rule Type

1. Update `RuleType` enum in `domain/entities/classification_rule.dart`
2. Handle in `RuleBasedClassifier._ruleMatches()` in `core/classifiers/`
3. UI automatically supports new type in Settings screen

### Modify Notification Classification Logic

Edit `core/classifiers/rule_based_classifier.dart`:
```dart
bool _ruleMatches(ClassificationRule rule, NotificationEntity notification) {
  switch (rule.type) {
    case RuleType.packageName:
      return _matchPackageName(rule.value, notification.packageName);
    // Add your logic here
  }
}
```

### Change App Theme

Edit `config/theme/app_theme.dart`:
```dart
static const Color primaryColor = Color(0xFF6366F1); // ← Change color
```

### Add New Notification Action

1. Add to `NotificationAction` enum in `domain/entities/notification_entity.dart`
2. Implement in `android/app/src/main/kotlin/.../NotificationActionService.kt`
3. Update `NotificationService` in `core/services/notification_service.dart`
4. Call from UI when needed

## Debugging

### View Native Logs
```bash
adb logcat | grep NotificationListener
```

### Enable Flutter Verbose Logging
```bash
flutter run -v
```

### Check Hive Storage
```dart
// In main.dart after HiveService.init()
final box = HiveService.getNotificationsBox();
print('Stored notifications: ${box.length}');
print('First notification: ${box.values.first}');
```

### Test MethodChannel Communication
```dart
// In a widget/provider
try {
  await NotificationService.hasNotificationAccess();
  print('✓ MethodChannel working');
} catch (e) {
  print('✗ MethodChannel error: $e');
}
```

## Building Release APK

```bash
# Ensure you have signing credentials
flutter build apk --release

# APK location: build/app/outputs/apk/release/app-release.apk

# Install on device
adb install build/app/outputs/apk/release/app-release.apk
```

## Performance Tips

1. **First Launch**
   - App generates code (json_serializable, freezed)
   - Takes 30-60 seconds
   - Use `--delete-conflicting-outputs` flag

2. **Hot Reload**
   - Works for UI changes
   - Doesn't work for model/entity changes
   - Use `hot restart` (R) instead

3. **Memory Usage**
   - Notifications stored in Hive (efficient)
   - Rules cached in memory
   - Limit notification history to 1000

## Next Steps

1. **Understand Architecture** - Read ARCHITECTURE.md
2. **Set Up Development** - Read SETUP.md
3. **Add ML Model** - Follow instructions in SETUP.md → "AI Model Integration"
4. **Deploy to Play Store** - Follow SETUP.md → "Building for Production"

## Troubleshooting

### "Notification access not working"
```bash
# Clear app data
adb shell pm clear com.wefocus.os

# Check permissions
adb shell settings get secure enabled_notification_listeners

# Should see: com.wefocus.os/.notifications.NotificationListenerService
```

### "MethodChannel errors"
1. Ensure channel name matches: `com.wefocus.os/notifications`
2. Check AndroidManifest.xml for service declaration
3. Verify MainActivity extends FlutterActivity

### "Build errors"
```bash
# Deep clean
flutter clean
rm -rf build/

# Rebuild
flutter pub get
flutter pub run build_runner build --delete-conflicting-outputs
flutter run
```

### "App crashes on launch"
```bash
# View full error
flutter run -v

# Check Hive initialization
# May need to clear app data first: adb shell pm clear com.wefocus.os
```

## Need Help?

1. Check ARCHITECTURE.md for design explanations
2. Check SETUP.md for detailed configuration
3. Review code comments in implementation files
4. Check Android logcat for native errors

## What's Included

✅ Complete Flutter project with clean architecture  
✅ Rule-based notification classifier  
✅ Focus Mode with app whitelist  
✅ Android NotificationListenerService integration  
✅ MethodChannel for Android-Flutter communication  
✅ Hive local storage  
✅ Riverpod state management  
✅ Production-ready code structure  
✅ UI screens (Dashboard, Logs, Settings, Whitelist)  
✅ ML model integration hooks  

## Future Enhancements

- 🤖 AI-powered classification
- 📊 Advanced analytics
- 🔄 Cloud sync
- 🏠 Home screen widget
- 📱 System-level integration (custom OS)

## Support

For detailed documentation, see:
- **SETUP.md** - Complete setup & configuration
- **ARCHITECTURE.md** - Design & patterns explanation
- Code comments for implementation details

Happy building! 🚀
