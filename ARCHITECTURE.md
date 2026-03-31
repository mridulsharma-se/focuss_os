# We Focus OS - Architecture Documentation

## Overview

We Focus OS follows **Clean Architecture** principles with clear separation of concerns:

```
Presentation Layer (UI)
       ↓
State Management (Riverpod)
       ↓
Domain Layer (Business Logic)
       ↓
Data Layer (Storage & Repositories)
       ↓
Core Services (Platform & Storage)
```

## Architecture Layers

### 1. Presentation Layer

**Location**: `lib/presentation/`

Responsible for:
- UI rendering (screens, widgets)
- User interactions
- Navigation
- State display & updates

**Key Files**:
- `screens/` - Complete screens (dashboard, notification log, settings, whitelist)
- `providers/` - Riverpod state providers for each domain

**Communication**: 
- Displays data from providers
- Calls notifier methods for mutations
- Passes user input to domain layer

### 2. State Management (Riverpod)

**Location**: `lib/presentation/providers/`

Three main provider files:

```dart
// notification_provider.dart
final notificationListProvider = FutureProvider(...)
final notificationListRefreshProvider = StateNotifierProvider(...)
class NotificationListNotifier extends StateNotifier(...)

// classification_provider.dart
final classificationRulesProvider = FutureProvider(...)
final classificationRulesRefreshProvider = StateNotifierProvider(...)
class ClassificationRulesNotifier extends StateNotifier(...)

// focus_mode_provider.dart
final focusModeProvider = FutureProvider(...)
final focusModeStreamProvider = StreamProvider(...)
final focusModeNotifierProvider = StateNotifierProvider(...)
class FocusModeNotifier extends StateNotifier(...)
```

**Provider Types**:
- `FutureProvider` - One-time data fetch
- `StreamProvider` - Real-time data stream
- `StateNotifierProvider` - Mutable state with methods

### 3. Domain Layer

**Location**: `lib/domain/`

Responsible for:
- Business logic & rules
- Entity definitions
- Repository interfaces (contracts)
- Use cases (service layer)

**Key Components**:

#### Entities
```dart
// domain/entities/notification_entity.dart
@freezed
class NotificationEntity {
  const factory NotificationEntity({
    required String id,
    required String appName,
    required String packageName,
    required String title,
    required String? content,
    required DateTime timestamp,
    required NotificationImportance importance,
    required NotificationAction? action,
    required String? rule,
    required bool isProcessed,
  }) = _NotificationEntity;
}
```

**Why Freezed?**
- Immutable by default
- Auto-generates equals, hashCode, copyWith
- Pattern matching support
- Small memory footprint

#### Repository Interfaces
```dart
// domain/repositories/notification_repository.dart
abstract class NotificationRepository {
  Future<void> saveNotification(NotificationEntity notification);
  Future<List<NotificationEntity>> getNotifications(...);
  // ... other methods
}
```

These are **contracts** - implementations can vary:
- Local storage
- API calls
- Hybrid approaches

#### Use Cases
```dart
// domain/usecases/classify_notification_usecase.dart
class ClassifyNotificationUseCase {
  final ClassificationRepository repository;
  
  Future<(NotificationImportance, String?)> call(
    NotificationEntity notification,
  ) {
    return repository.classify(notification);
  }
}
```

Single responsibility: Each use case does one thing.

### 4. Data Layer

**Location**: `lib/data/`

Responsible for:
- Data access (local storage)
- Data transformation (DTO ↔ Entity)
- Repository implementations
- Caching strategies

#### Models (DTOs)
```dart
// data/models/notification_model.dart
@freezed
class NotificationModel {
  const factory NotificationModel({
    required String id,
    required String appName,
    // ... same as entity
  }) = _NotificationModel;
  
  factory NotificationModel.fromJson(Map<String, dynamic> json) => ...
  factory NotificationModel.fromEntity(NotificationEntity entity) => ...
}

extension NotificationModelX on NotificationModel {
  NotificationEntity toEntity() => ...
}
```

**DTO Pattern**:
- Models handle serialization (JSON, Hive)
- Extensions convert to/from entities
- Entities used throughout app

#### Data Sources
```dart
// data/datasources/local_notification_datasource.dart
abstract class LocalNotificationDataSource {
  Future<void> saveNotification(NotificationModel notification);
  Future<List<NotificationModel>> getNotifications(...);
  // ... concrete implementation in LocalNotificationDataSourceImpl
}
```

**Why?**
- Multiple data sources (local, API, cache)
- Can swap implementations
- Easy to mock for testing

#### Repository Implementations
```dart
// data/repositories/notification_repository_impl.dart
class NotificationRepositoryImpl implements NotificationRepository {
  final LocalNotificationDataSource dataSource;
  
  @override
  Future<void> saveNotification(NotificationEntity notification) async {
    final model = NotificationModel.fromEntity(notification);
    await dataSource.saveNotification(model);
  }
}
```

Flow:
1. Domain layer calls repository
2. Repository converts Entity → Model
3. Data source stores Model
4. On retrieval: Model → Entity

### 5. Core Services Layer

**Location**: `lib/core/`

#### Hive Service
```dart
// core/services/hive_service.dart
class HiveService {
  static const String notificationsBox = 'notifications';
  static const String rulesBox = 'classification_rules';
  
  static Future<void> init() async {
    await Hive.initFlutter();
    // Register adapters
    // Open boxes
  }
}
```

**Why Hive?**
- Fast NoSQL storage
- Type-safe (adapters)
- Easy to use
- Suitable for caching

#### Notification Service
```dart
// core/services/notification_service.dart
class NotificationService {
  static const platform = MethodChannel('com.wefocus.os/notifications');
  
  static Future<void> init() async {
    await platform.invokeMethod('initNotificationListener');
  }
}
```

**MethodChannel Communication**:
- Typed communication with Android
- Bidirectional (Dart ↔ Kotlin)
- Error handling built-in

#### Classifiers
```dart
// core/classifiers/rule_based_classifier.dart
class RuleBasedClassifier {
  (NotificationImportance, String?) classify(NotificationEntity notification) {
    for (final rule in rules) {
      if (_ruleMatches(rule, notification)) {
        return (importance, rule.id);
      }
    }
    return (NotificationImportance.unknown, null);
  }
}
```

**Abstraction via Interface**:
```dart
// core/classifiers/classifier_interface.dart
abstract class NotificationClassifier {
  Future<NotificationImportance> classify(NotificationEntity notification);
}
```

This allows:
- Rule-based implementation (current)
- ML model implementation (future)
- Hybrid approaches

### 6. Dependency Injection (DI)

**Location**: `lib/core/di/providers.dart`

```dart
// Data Sources
final localNotificationDataSourceProvider = Provider((ref) {
  return LocalNotificationDataSourceImpl();
});

// Repositories
final notificationRepositoryProvider = Provider((ref) {
  final dataSource = ref.watch(localNotificationDataSourceProvider);
  return NotificationRepositoryImpl(dataSource);
});

// Use Cases
final getNotificationsUseCaseProvider = Provider((ref) {
  final repository = ref.watch(notificationRepositoryProvider);
  return GetNotificationsUseCase(repository);
});
```

**Benefits**:
- Single source of truth for instantiation
- Easy to swap implementations (for testing)
- No manual dependency management

## Data Flow Examples

### Reading Notifications

```
User opens Dashboard
       ↓
Widget calls: ref.watch(notificationListProvider)
       ↓
Provider fetches from notificationRepositoryProvider
       ↓
Repository calls: dataSource.getNotifications()
       ↓
DataSource queries: box.values.toList()
       ↓
Models converted to Entities
       ↓
Entities returned to widget
       ↓
UI updates
```

### Adding a Classification Rule

```
User fills form in Settings screen
       ↓
Submits: ref.read(classificationRulesRefreshProvider.notifier)
           .addRule(rule)
       ↓
Notifier calls: useCase.addRule(rule)
       ↓
UseCase calls: repository.saveRule(rule)
       ↓
Repository converts: rule → model
       ↓
DataSource saves: rulesBox.put(rule.id, model)
       ↓
Notifier refreshes data: loadRules()
       ↓
Listeners notified
       ↓
UI updates with new list
```

### Classifying a Notification (from Android)

```
Android NotificationListenerService receives notification
       ↓
Calls Flutter via MethodChannel: "onNotificationReceived"
       ↓
Dart handler creates NotificationEntity
       ↓
Calls: classifyNotificationUseCase(notification)
       ↓
UseCase calls: repository.classify(notification)
       ↓
Repository gets rules + creates RuleBasedClassifier
       ↓
Classifier evaluates rules
       ↓
Returns: (importance, matchedRuleId)
       ↓
Save notification with classification to database
       ↓
Execute action based on importance
       ↓
Notify UI of new notification
```

## Design Patterns Used

### 1. Repository Pattern
- Abstraction over data sources
- Easy to test (mock repositories)
- Can switch implementations

### 2. Adapter Pattern
- Models adapt to Hive storage format
- Extensions for conversion
- Keeps entities pure

### 3. Strategy Pattern
- Multiple classifiers possible
- RuleBasedClassifier now, MLClassifier later
- Hybrid approaches via composition

### 4. Singleton Pattern
- HiveService, NotificationService
- Single instance throughout app
- Access via static methods

### 5. Provider Pattern (Riverpod)
- Functional dependency injection
- Composable state management
- Type-safe provider references

### 6. Observer Pattern
- StreamProvider watches data changes
- Listeners (widgets) updated automatically
- No manual refresh needed

## Scalability Considerations

### Adding a New Feature

Example: "Block notifications from specific senders"

1. **Domain Layer**:
```dart
// Add to RuleType enum
enum RuleType {
  packageName,
  keyword,
  contact,        // ← New
  appCategory,
  sender,         // ← New feature
}
```

2. **Data Layer** - No changes (same model/storage)

3. **Core Layer**:
```dart
// Update classifier to handle new type
bool _ruleMatches(rule, notification) {
  switch (rule.type) {
    // ... existing cases
    case RuleType.sender:
      return _matchSender(rule.value, notification.sender);
  }
}
```

4. **Presentation Layer**:
```dart
// Add UI to settings for managing sender rules
// Riverpod providers already handle new rule types generically
```

### Adding ML Integration

```dart
// Step 1: Implement MLClassifier
class MLNotificationClassifier implements NotificationClassifier {
  final TensorFlowLiteModel _model;
  
  @override
  Future<NotificationImportance> classify(notification) async {
    // ML logic
  }
}

// Step 2: Create HybridClassifier
class HybridClassifier implements NotificationClassifier {
  final RuleBasedClassifier _rules;
  final MLClassifier _ml;
  
  @override
  Future<NotificationImportance> classify(notification) async {
    // Try rules first, fallback to ML
  }
}

// Step 3: Update repository
final classificationRepositoryProvider = Provider((ref) {
  final dataSource = ref.watch(localClassificationDataSourceProvider);
  return ClassificationRepositoryImpl(
    dataSource,
    classifier: HybridClassifier(...), // ← Swap classifier
  );
});
```

## Testing Strategy

### Unit Tests
- Test classifiers independently
- Test repository logic
- Test use cases

### Widget Tests
- Test UI interactions
- Test state updates
- Test navigation

### Integration Tests
- Test full flows (Android → Flutter)
- Test database operations
- Test MethodChannel communication

## Performance Optimizations

### 1. Lazy Loading
```dart
// Only fetch notifications when tab is opened
final notificationListProvider = FutureProvider((ref) {
  return ref.watch(notificationRepositoryProvider)
    .getNotifications(limit: 50);
});
```

### 2. Pagination
```dart
// Load more as user scrolls
if (index == notifications.length - 5) {
  await loadMore(offset: notifications.length);
}
```

### 3. Caching
```dart
// Hive handles caching automatically
// Rules cached in memory with timeout
final rulesCache = _cache(
  duration: Duration(hours: 1),
  fetch: () => repository.getAllRules(),
);
```

### 4. Async Processing
```dart
// Classify notifications asynchronously
Future<void> processNotification(notification) async {
  final (importance, _) = await classifyUseCase(notification);
  await saveNotification(notification.copyWith(importance: importance));
}
```

## Security Considerations

1. **Notification Access**
   - Declared in manifest
   - Requires user permission
   - Minimal permission scope

2. **Data Storage**
   - Notifications stored locally (Hive)
   - No cloud sync (yet)
   - User controls data

3. **MethodChannel**
   - Typed communication
   - Input validation on both sides
   - Error handling

4. **Future Enhancements**
   - Encrypt sensitive data
   - Add audit logging
   - Implement access controls

## Summary

The architecture provides:
- **Separation of Concerns** - Each layer has one responsibility
- **Testability** - Easy to test each layer independently
- **Scalability** - Easy to add features without touching existing code
- **Maintainability** - Clear structure and patterns
- **Flexibility** - Easy to swap implementations (e.g., ML classifier)

This foundation supports current features and future enhancements like ML integration and OS-level integration.
