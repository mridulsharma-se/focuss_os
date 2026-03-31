# Focus OS - Quick Start Guide

## Prerequisites

1. **Flutter 3.13+** installed
2. **Android SDK** configured (API 24+)
3. **Java 21** (recommended for compatibility)

## Installation & Running

### Step 1: Launch Emulator
```bash
flutter emulators --launch Pixel_6
```
Wait 20-30 seconds for the emulator to fully boot.

### Step 2: Install Dependencies
```bash
flutter pub get
```

### Step 3: Generate Code
```bash
flutter pub run build_runner build --delete-conflicting-outputs
```

### Step 4: Run the App
```bash
# With Java 21 (recommended):
export PATH="/opt/homebrew/opt/openjdk@21/bin:$PATH"
export JAVA_HOME="/opt/homebrew/opt/openjdk@21/libexec/openjdk.jdk/Contents/Home"
flutter run

# Or simply:
flutter run
```

## One-Liner Command

```bash
flutter emulators --launch Pixel_6 & sleep 25 && flutter run
```

## Features Overview

### 🎯 Focus Mode
- PIN-protected activation/deactivation
- Brute-force protection (5 attempts, 15-min lockout)
- Whitelist apps and priority contacts
- Block everything else in Focus Mode

### 🔒 End-to-End Encryption
- All notifications encrypted with HMAC-SHA256
- Integrity verification prevents tampering
- Offline-first, no external servers

### 🤖 Smart Filtering (No ML Required)
- Keyword analysis (urgent, important, critical)
- Sender reputation detection (banks, work, security)
- Time-sensitive content recognition
- Priority contact whitelisting

### ⏱️ Screen Time Tracking
- Daily usage metrics
- Per-app breakdown
- 7-day historical analysis
- Automatic data persistence

### 📊 Optimized Dashboard
- Always-visible bottom navigation
- Real-time focus mode status
- Screen time metrics
- Notification statistics
- Importance breakdown

## App Navigation

- **Home**: Dashboard with stats and controls
- **Notifications**: View and manage notifications log
- **Whitelist**: Add/remove important apps and contacts
- **Settings**: Configure filtering rules and preferences

## Development

### Build for Release
```bash
flutter build apk --release
flutter build appbundle --release
```

### Debug Mode
```bash
flutter run -d <device-id>  # List devices: flutter devices
flutter run --debug
```

### Hot Reload
While running: Press `r` to hot reload, `R` for full restart

## Troubleshooting

### "Android resource linking failed"
```bash
flutter clean
flutter pub get
flutter run
```

### "Gradle build failed"
```bash
rm -rf android/.gradle
rm -rf android/app/build
flutter clean
flutter pub get
flutter run
```

### "Font loading errors" (Emulator)
Normal in emulator without internet. Works fine on real devices.

### Permission Denied
Grant permissions when prompted:
- Notification access (required)
- Contacts (for whitelist)
- Usage stats (for screen time)
- Device info (for security)

## Performance Tips

- Close other apps to free up RAM
- Use Pixel_6 emulator (good balance)
- Disable animations in emulator settings for faster testing
- Use release build for real device testing

## Security Testing

### Test PIN Protection
1. Enable Focus Mode (PIN: 1234)
2. Try to disable with wrong PIN (5 times)
3. Verify 15-minute lockout
4. Wait 15 minutes or restart app

### Test Encryption
- Check stored PINs are encrypted
- Verify notification integrity
- Test decryption with valid key

### Test Filtering
- Send different notification types
- Important messages should pass
- Ads/promotions should be blocked
- Priority contacts always pass through

## Useful Commands

```bash
# List available devices
flutter devices

# Run on specific device
flutter run -d emulator-5554

# Clear all data
flutter clean

# Update dependencies
flutter pub get
flutter pub upgrade

# Format code
dart format lib/

# Analyze code
flutter analyze

# Generate documentation
dartdoc
```

## Next Steps

1. **Customize theme** in `lib/config/theme/app_theme.dart`
2. **Add more filtering rules** in `lib/core/classifiers/importance_classifier.dart`
3. **Configure screen time limits** in `lib/core/services/screen_time_service.dart`
4. **Add biometric auth** for PIN replacement
5. **Deploy to Play Store** for production

## Support

For issues:
1. Check Flutter doctor: `flutter doctor`
2. Review logs: `flutter logs`
3. Check GitHub issues for similar problems
4. Enable verbose logging: `flutter run -v`

## Version Info
- **App**: Focus OS v2.0
- **Flutter**: 3.13+
- **Dart**: 3.0+
- **Minimum Android**: API 24 (Android 7.0)
- **Target Android**: API 36 (Android 16)

Happy focusing! 🚀
