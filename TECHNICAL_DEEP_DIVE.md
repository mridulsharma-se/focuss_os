# We Focus OS - Technical Deep Dive

## System Architecture Diagram

```
┌─────────────────────────────────────────────────────────────────┐
│                        ANDROID LAYER                             │
│                                                                   │
│  ┌────────────────────────────────────────────────────────────┐ │
│  │          NotificationListenerService (Kotlin)              │ │
│  │  ┌──────────────────────────────────────────────────────┐  │ │
│  │  │ Listens to ALL notifications system-wide             │  │ │
│  │  │ • onNotificationPosted(StatusBarNotification)        │  │ │
│  │  │ • Extracts: title, content, package, timestamp       │  │ │
│  │  │ • Creates Map<String, dynamic>                       │  │ │
│  │  └──────────────────────────────────────────────────────┘  │ │
│  └────────────┬─────────────────────────────────────────────────┘ │
│               │                                                    │
│         MethodChannel: "com.wefocus.os/notifications"             │
│         invokeMethod("onNotificationReceived", data)              │
│               │                                                    │
└───────────────┼────────────────────────────────────────────────────┘
                │
┌───────────────▼────────────────────────────────────────────────────┐
│                       FLUTTER LAYER                                │
│                                                                    │
│  ┌──────────────────────────────────────────────────────────────┐ │
│  │ main.dart                                                    │ │
│  │ ├─ ProviderScope (Riverpod root)                           │ │
│  │ ├─ HiveService.init() → Open boxes                         │ │
│  │ └─ NotificationService.init() → Setup MethodChannel        │ │
│  └─────────────────┬──────────────────────────────────────────┘ │
│                    │                                              │
│  ┌─────────────────▼──────────────────────────────────────────┐ │
│  │ PRESENTATION LAYER (UI)                                   │ │
│  │                                                            │ │
│  │ Screens:                                                  │ │
│  │ ├─ DashboardScreen      ← Watch: notificationStatsProvider
│  │ ├─ NotificationLogScreen ← Watch: notificationListProvider  │
│  │ ├─ WhitelistScreen      ← Watch: focusModeProvider        │ │
│  │ └─ SettingsScreen       ← Watch: classificationRulesProvider
│  │                                                            │ │
│  │ Providers (State Management):                             │ │
│  │ ├─ notificationListRefreshProvider: StateNotifierProvider │ │
│  │ │  └─ NotificationListNotifier (has notifier methods)     │ │
│  │ ├─ classificationRulesRefreshProvider: StateNotifierProvider
│  │ │  └─ ClassificationRulesNotifier                         │ │
│  │ └─ focusModeNotifierProvider: StateNotifierProvider       │ │
│  │    └─ FocusModeNotifier                                   │ │
│  └─────────────────┬──────────────────────────────────────────┘ │
│                    │                                              │
│  ┌─────────────────▼──────────────────────────────────────────┐ │
│  │ CORE / DI LAYER                                           │ │
│  │ (lib/core/di/providers.dart)                             │ │
│  │                                                            │ │
│  │ DataSource Providers:                                     │ │
│  │ ├─ localNotificationDataSourceProvider                    │ │
│  │ └─ localClassificationDataSourceProvider                  │ │
│  │                                                            │ │
│  │ Repository Providers:                                     │ │
│  │ ├─ notificationRepositoryProvider                         │ │
│  │ ├─ classificationRepositoryProvider                       │ │
│  │ └─ focusModeRepositoryProvider                            │ │
│  │                                                            │ │
│  │ UseCase Providers:                                        │ │
│  │ ├─ getNotificationsUseCaseProvider                        │ │
│  │ ├─ classifyNotificationUseCaseProvider                    │ │
│  │ └─ manageRulesUseCaseProvider                             │ │
│  └─────────────────┬──────────────────────────────────────────┘ │
│                    │                                              │
│  ┌─────────────────▼──────────────────────────────────────────┐ │
│  │ DOMAIN LAYER (Business Logic)                             │ │
│  │                                                            │ │
│  │ Entities (Freezed immutable):                             │ │
│  │ ├─ NotificationEntity                                     │ │
│  │ ├─ ClassificationRule                                     │ │
│  │ └─ FocusMode                                              │ │
│  │                                                            │ │
│  │ Repository Interfaces (Contracts):                        │ │
│  │ ├─ NotificationRepository                                 │ │
│  │ ├─ ClassificationRepository                               │ │
│  │ └─ FocusModeRepository                                    │ │
│  │                                                            │ │
│  │ Use Cases (Business Operations):                          │ │
│  │ ├─ GetNotificationsUseCase                                │ │
│  │ ├─ ClassifyNotificationUseCase                            │ │
│  │ └─ ManageRulesUseCase                                     │ │
│  └─────────────────┬──────────────────────────────────────────┘ │
│                    │                                              │
│  ┌─────────────────▼──────────────────────────────────────────┐ │
│  │ DATA LAYER (Storage & Conversion)                         │ │
│  │                                                            │ │
│  │ Models (Freezed with JSON):                               │ │
│  │ ├─ NotificationModel  → fromJson/toJson                   │ │
│  │ └─ ClassificationRuleModel → fromJson/toJson              │ │
│  │                                                            │ │
│  │ Data Sources (Interfaces):                                │ │
│  │ ├─ LocalNotificationDataSource                            │ │
│  │ └─ LocalClassificationDataSource                          │ │
│  │                                                            │ │
│  │ Repository Implementations:                               │ │
│  │ ├─ NotificationRepositoryImpl                              │ │
│  │ │  ├─ Uses: LocalNotificationDataSource                   │ │
│  │ │  └─ Converts: Entity ↔ Model                            │ │
│  │ ├─ ClassificationRepositoryImpl                            │ │
│  │ │  ├─ Uses: LocalClassificationDataSource                 │ │
│  │ │  ├─ Uses: RuleBasedClassifier                           │ │
│  │ │  └─ Classifies notifications                            │ │
│  │ └─ FocusModeRepositoryImpl                                 │ │
│  │    └─ Uses: Hive focusModeBox                             │ │
│  │                                                            │ │
│  │ Data Source Implementations:                              │ │
│  │ ├─ LocalNotificationDataSourceImpl                         │ │
│  │ │  └─ Uses: Hive notificationsBox                         │ │
│  │ └─ LocalClassificationDataSourceImpl                       │ │
│  │    └─ Uses: Hive classificationRulesBox                   │ │
│  └─────────────────┬──────────────────────────────────────────┘ │
│                    │                                              │
│  ┌─────────────────▼──────────────────────────────────────────┐ │
│  │ CORE SERVICES LAYER                                       │ │
│  │                                                            │ │
│  │ HiveService (Storage):                                    │ │
│  │ ├─ Box<NotificationModel>                                 │ │
│  │ ├─ Box<ClassificationRuleModel>                           │ │
│  │ ├─ Box (focusMode settings)                               │ │
│  │ └─ Box (app settings)                                     │ │
│  │                                                            │ │
│  │ NotificationService (MethodChannel):                      │ │
│  │ ├─ Invokes: initNotificationListener                       │ │
│  │ ├─ Invokes: requestNotificationAccess                      │ │
│  │ ├─ Invokes: executeAction(key, action)                     │ │
│  │ ├─ Receives: onNotificationReceived                        │ │
│  │ └─ Handles: MethodCallHandler                              │ │
│  │                                                            │ │
│  │ Classifiers:                                              │ │
│  │ ├─ RuleBasedClassifier                                    │ │
│  │ │  ├─ Takes: List<ClassificationRule>                     │ │
│  │ │  ├─ Matches: packageName, keyword, contact, category    │ │
│  │ │  ├─ Evaluates: Priority-ordered rules                   │ │
│  │ │  └─ Returns: (Importance, matchedRuleId)                │ │
│  │ └─ NotificationClassifier (Interface)                     │ │
│  │    └─ For: Future ML implementations                      │ │
│  └──────────────────────────────────────────────────────────┘ │
│                                                                  │
└──────────────────────────────────────────────────────────────────┘
```

## Data Flow: Incoming Notification

```
1. ANDROID RECEIVES NOTIFICATION
   └─ System calls NotificationListenerService.onNotificationPosted()

2. EXTRACT NOTIFICATION DATA
   └─ StatusBarNotification → Map<String, dynamic>
      • id: notification key
      • appName: package name
      • packageName: com.facebook.katana
      • title: "New message from John"
      • content: "Hey, are you there?"
      • timestamp: DateTime.now()

3. SEND TO FLUTTER
   └─ MethodChannel.invokeMethod("onNotificationReceived", data)

4. FLUTTER RECEIVES NOTIFICATION
   └─ MethodCallHandler (in NotificationService) receives call

5. CREATE NOTIFICATION ENTITY
   └─ NotificationEntity(
        id: UUID,
        appName: data['appName'],
        packageName: data['packageName'],
        title: data['title'],
        content: data['content'],
        timestamp: data['timestamp'],
        importance: NotificationImportance.unknown, // Will be classified
        action: null,
        rule: null,
        isProcessed: false,
      )

6. CLASSIFY NOTIFICATION
   └─ classifyNotificationUseCase(notification)
      ├─ Fetch all rules from repository
      ├─ Create RuleBasedClassifier(rules)
      ├─ For each rule (sorted by priority):
      │  ├─ Check if rule matches notification
      │  ├─ If match: return (importance, ruleId)
      │  └─ If no match: continue
      └─ Return (NotificationImportance.unknown, null) if no match

7. SAVE NOTIFICATION TO DATABASE
   └─ notificationRepository.saveNotification(
        notification.copyWith(
          importance: classified_importance,
          rule: matched_rule_id,
          isProcessed: true,
        )
      )
      ├─ Convert Entity → Model
      └─ Save to Hive: notificationsBox.put(id, model)

8. EXECUTE ACTION
   └─ Switch on importance:
      • IMPORTANT → Allow (do nothing, let notification show)
      • NOT_IMPORTANT → 
         • Block: dismissNotification(key)
         • Silence: silenceNotification(key)
         • Delay: scheduleDelayedShow(key, duration)

9. NOTIFY UI
   └─ UI listeners (widgets) are notified of new notification
      ├─ Dashboard refreshes stats
      ├─ NotificationLog adds to list
      └─ Real-time if using StreamProvider
```

## Data Flow: User Adds Rule

```
1. USER ACTION IN SETTINGS SCREEN
   └─ User fills form:
      • Type: Package Name
      • Value: com.instagram
      • Action: Block
   └─ Taps "Add"

2. RIVERPOD NOTIFIER CALLED
   └─ ref.read(classificationRulesRefreshProvider.notifier)
        .addRule(newRule)

3. NOTIFIER METHOD EXECUTES
   └─ ClassificationRulesNotifier.addRule()
      ├─ Creates ClassificationRule entity
      ├─ Calls useCase.addRule(rule)
      └─ Calls loadRules() to refresh

4. USE CASE EXECUTES
   └─ ManageRulesUseCase.addRule()
      └─ Calls repository.saveRule(rule)

5. REPOSITORY SAVES
   └─ ClassificationRepositoryImpl.saveRule()
      ├─ Converts: Entity → Model
      └─ Calls dataSource.saveRule(model)

6. DATA SOURCE SAVES TO HIVE
   └─ LocalClassificationDataSourceImpl.saveRule()
      └─ rulesBox.put(rule.id, model)
         • Hive writes to disk immediately
         • Sorted by priority

7. NOTIFIER REFRESHES
   └─ ClassificationRulesNotifier.loadRules()
      ├─ Sets state to Loading
      ├─ Fetches all rules from repository
      ├─ Sets state to Data(rules)
      └─ All listeners notified

8. UI UPDATES
   └─ SettingsScreen rebuilds
      ├─ Watches: classificationRulesRefreshProvider
      ├─ New rule appears in list
      └─ User sees it immediately

9. FUTURE CLASSIFICATIONS
   └─ All new notifications will:
      ├─ Load all rules (from cache now)
      ├─ New rule included in evaluation
      └─ Instagram notifications blocked
```

## Classification Logic (Rule Matching)

```
RuleBasedClassifier.classify(notification)
│
├─ Sort rules by priority (descending)
│
└─ For each rule:
   │
   ├─ Is rule enabled? No → skip
   │
   ├─ Does rule match notification?
   │  │
   │  ├─ Type: PackageName
   │  │  └─ notification.packageName == rule.value
   │  │     (with wildcard support: com.meta.* → com.meta.katana)
   │  │
   │  ├─ Type: Keyword
   │  │  └─ (title + content).toLowerCase().contains(keyword.toLowerCase())
   │  │
   │  ├─ Type: Contact
   │  │  └─ (future) Match contact from contacts API
   │  │
   │  └─ Type: AppCategory
   │     └─ (future) Match app category from Play Store API
   │
   ├─ Match found? Return action
   │  ├─ Action: Allow → importance = IMPORTANT
   │  ├─ Action: Block → importance = NOT_IMPORTANT
   │  ├─ Action: Silence → importance = NOT_IMPORTANT
   │  └─ Action: Delay → importance = NOT_IMPORTANT
   │
   └─ No match? Continue to next rule

If no rule matched:
└─ Return (NotificationImportance.unknown, null)
   ├─ UI can show as "Uncategorized"
   └─ User can add rule for it
```

## State Management with Riverpod

```
Riverpod Provider Hierarchy:

┌────────────────────────────────────────────────────────┐
│           Provider (Read-only, Computed)               │
│  • notificationListProvider                             │
│  • notificationCountProvider                            │
│  • notificationStatsProvider                            │
│                                                         │
│  Usage:                                                 │
│  final data = ref.watch(notificationListProvider);     │
│  → Rebuilds when provider changes                       │
└────────────────────────────────────────────────────────┘

┌────────────────────────────────────────────────────────┐
│      FutureProvider (Async Computed, Auto-retry)        │
│  • Uses: getNotificationsUseCase() → Future             │
│  • Returns: AsyncValue<List<NotificationEntity>>        │
│                                                         │
│  Usage:                                                 │
│  final async = ref.watch(notificationListProvider);    │
│  async.when(                                            │
│    data: (list) => ListView(...),                      │
│    loading: () => CircularProgressIndicator(),         │
│    error: (err, st) => ErrorWidget(),                  │
│  )                                                      │
└────────────────────────────────────────────────────────┘

┌────────────────────────────────────────────────────────┐
│    StreamProvider (Real-time, Always Listening)         │
│  • Uses: repository.watchFocusMode() → Stream           │
│  • Returns: AsyncValue<FocusMode>                       │
│                                                         │
│  Usage:                                                 │
│  final stream = ref.watch(focusModeStreamProvider);    │
│  → Auto-updates when FocusMode changes                  │
└────────────────────────────────────────────────────────┘

┌────────────────────────────────────────────────────────┐
│  StateNotifierProvider (Mutable State + Methods)        │
│  • Holds: StateNotifier (extends ChangeNotifier)        │
│  • Methods: addRule(), deleteRule(), loadRules()       │
│  • State: AsyncValue<List<ClassificationRule>>          │
│                                                         │
│  Usage:                                                 │
│  // Read state                                          │
│  final rules = ref.watch(classificationRulesRefreshProvider);
│                                                         │
│  // Mutate state (call notifier method)                 │
│  ref.read(classificationRulesRefreshProvider.notifier)  │
│     .addRule(newRule);                                  │
│                                                         │
│  Rebuilds:                                              │
│  └─ Automatically when state changes                    │
└────────────────────────────────────────────────────────┘
```

## Hive Storage Structure

```
Hive Database (SQLite-like NoSQL)

┌──────────────────────────────────────────┐
│   Box: "notifications"                    │
│   Type: Box<NotificationModel>            │
│                                           │
│   Key-Value Pairs:                        │
│   "uuid-1234" → NotificationModel(        │
│     id: "uuid-1234",                      │
│     appName: "Facebook",                  │
│     packageName: "com.facebook.katana",   │
│     title: "New message",                 │
│     content: "Hey there!",                │
│     timestamp: DateTime(2024, 3, 31),     │
│     importance: NotificationImportance.important,
│     action: NotificationAction.allow,     │
│     rule: "rule-uuid-5678",               │
│     isProcessed: true,                    │
│   )                                       │
│   "uuid-5678" → NotificationModel(...)    │
│   "uuid-9012" → NotificationModel(...)    │
│                                           │
│   Access:                                 │
│   final box = HiveService.getNotificationsBox();
│   final notif = box.get("uuid-1234");     │
│   final all = box.values.toList();        │
│   box.put("uuid-new", model);             │
│   box.delete("uuid-1234");                │
└──────────────────────────────────────────┘

┌──────────────────────────────────────────┐
│  Box: "classification_rules"               │
│  Type: Box<ClassificationRuleModel>       │
│                                           │
│  Key-Value Pairs:                         │
│  "rule-insta" → ClassificationRuleModel( │
│    id: "rule-insta",                      │
│    type: RuleType.packageName,            │
│    value: "com.instagram",                │
│    action: RuleAction.block,              │
│    isEnabled: true,                       │
│    createdAt: DateTime(2024, 3, 30),      │
│    priority: 100,                         │
│  )                                        │
│  "rule-whatsapp" → ClassificationRuleModel(...)
│  "rule-keyword-promo" → ClassificationRuleModel(...)
│                                           │
│  Access:                                  │
│  final box = HiveService.getRulesBox();   │
│  final rules = box.values.toList();       │
│  box.put(rule.id, ruleModel);             │
│  box.delete(ruleId);                      │
└──────────────────────────────────────────┘

┌──────────────────────────────────────────┐
│   Box: "focus_mode"                       │
│   Type: Box (Dynamic values)               │
│                                           │
│   Key-Value Pairs:                        │
│   "focus_mode" → true                     │
│   "allowed_apps" → [                      │
│     "com.whatsapp",                       │
│     "com.telegram",                       │
│   ]                                       │
│   "priority_contacts" → [                 │
│     "Mom",                                │
│     "+1 555-1234",                        │
│   ]                                       │
│                                           │
│   Access:                                 │
│   final box = HiveService.getFocusModeBox();
│   final enabled = box.get('focus_mode');  │
│   final apps = box.get('allowed_apps');   │
└──────────────────────────────────────────┘

┌──────────────────────────────────────────┐
│   Box: "app_settings"                     │
│   Type: Box (Dynamic values)               │
│                                           │
│   Key-Value Pairs:                        │
│   "notification_retention_days" → 30      │
│   "max_notifications_stored" → 1000       │
│   "classifier_mode" → "rule_based"        │
│   "ml_model_version" → "v0.0.0"           │
│                                           │
│   Access:                                 │
│   final box = HiveService.getSettingsBox();
│   final days = box.get('notification_retention_days', defaultValue: 30);
└──────────────────────────────────────────┘
```

## MethodChannel Communication Protocol

```
KOTLIN (Android) ←→ MethodChannel ←→ DART (Flutter)

Channel Name: "com.wefocus.os/notifications"

┌─────────────────────────────────────────┐
│ CALLS FROM DART → KOTLIN                │
├─────────────────────────────────────────┤
│                                         │
│ 1. initNotificationListener             │
│    Arguments: (none)                    │
│    Returns: bool success                │
│    Action: Opens notification settings  │
│                                         │
│ 2. requestNotificationAccess            │
│    Arguments: (none)                    │
│    Returns: bool success                │
│    Action: Opens settings if not granted
│                                         │
│ 3. hasNotificationAccess                │
│    Arguments: (none)                    │
│    Returns: bool hasAccess              │
│    Action: Checks if permission granted │
│                                         │
│ 4. executeAction                        │
│    Arguments: {                         │
│      "key": String (notification key)   │
│      "action": String (block/silence/delay)
│    }                                    │
│    Returns: bool success                │
│    Action: Execute action on notification
│                                         │
│ 5. dismissNotification                  │
│    Arguments: {                         │
│      "key": String (notification key)   │
│    }                                    │
│    Returns: bool success                │
│    Action: Remove from notification bar │
│                                         │
└─────────────────────────────────────────┘

┌─────────────────────────────────────────┐
│ CALLS FROM KOTLIN → DART                │
├─────────────────────────────────────────┤
│                                         │
│ 1. onNotificationReceived               │
│    Arguments: Map<String, dynamic> {    │
│      "id": String                       │
│      "appName": String                  │
│      "packageName": String              │
│      "title": String                    │
│      "content": String?                 │
│      "timestamp": int (milliseconds)    │
│      "isProcessed": bool                │
│    }                                    │
│    Handler: Receives in setMethodCallHandler
│    Action: Create NotificationEntity    │
│             → Classify                  │
│             → Save to DB                │
│             → Execute action            │
│                                         │
└─────────────────────────────────────────┘

Implementation Flow:

DART SIDE (lib/core/services/notification_service.dart):

  MethodChannel setup:
  final platform = MethodChannel(
    'com.wefocus.os/notifications'
  );
  
  // Receive calls from Kotlin
  platform.setMethodCallHandler((call) async {
    if (call.method == 'onNotificationReceived') {
      final notification = Map<String, dynamic>.from(call.arguments);
      // Handle notification
      return null; // Acknowledge receipt
    }
  });

  // Make calls to Kotlin
  Future<bool> hasNotificationAccess() async {
    try {
      final result = await platform.invokeMethod<bool>(
        'hasNotificationAccess'
      );
      return result ?? false;
    } catch (e) {
      return false;
    }
  }

KOTLIN SIDE (android/app/.../notifications/NotificationListenerService.kt):

  MethodChannel handler in MainActivity:
  
  MethodChannel(flutterEngine.dartExecutor.binaryMessenger, CHANNEL)
    .setMethodCallHandler { call, result ->
      when (call.method) {
        "hasNotificationAccess" -> {
          val hasAccess = checkNotificationAccess()
          result.success(hasAccess)
        }
        // ... more methods
      }
    }
  
  // Call Flutter
  methodChannel.invokeMethod("onNotificationReceived", mapOf(
    "id" to sbn.key,
    "appName" to sbn.packageName,
    // ...
  ))
```

## Extension Points for Future Features

### 1. Adding ML Classification

```
Current:
  RuleBasedClassifier
  └─ Implements rule matching only

Future:
  NotificationClassifier (interface)
  ├─ RuleBasedClassifier (current)
  ├─ MLNotificationClassifier (new)
  │  ├─ TensorFlow Lite model
  │  ├─ Text embedding
  │  └─ Neural network inference
  └─ HybridClassifier (new)
     ├─ Try rules first
     └─ Fall back to ML for unknown

Implementation in repository:

  class ClassificationRepositoryImpl {
    late NotificationClassifier _classifier;
    
    ClassificationRepositoryImpl(this.dataSource) {
      // Choose classifier strategy
      _classifier = _initializeClassifier();
    }
    
    NotificationClassifier _initializeClassifier() {
      // Option 1: Rules only (fast)
      return RuleBasedClassifier([]);
      
      // Option 2: ML only (accurate)
      // return MLNotificationClassifier(model);
      
      // Option 3: Hybrid (best)
      // return HybridClassifier(
      //   rules: RuleBasedClassifier([]),
      //   ml: MLNotificationClassifier(model),
      // );
    }
    
    @override
    Future<(NotificationImportance, String?)> classify(
      NotificationEntity notification,
    ) async {
      return _classifier.classify(notification);
    }
  }
```

### 2. Adding Contact-Based Rules

```
Current infrastructure:
  enum RuleType {
    packageName,
    keyword,
    contact,       ← Already defined
    appCategory,
  }

Implementation steps:

1. Add permission in AndroidManifest.xml:
   <uses-permission android:name="android.permission.READ_CONTACTS" />

2. Request permission in Dart:
   // Using permission_handler package

3. Create ContactManager service:
   class ContactManager {
     Future<List<Contact>> getContacts() async { ... }
     Future<String?> getContactName(String phone) async { ... }
   }

4. Update notification extraction (Kotlin):
   // Get sender info from notification
   val senderPhone = notification.extras.getString("sender_phone")
   val senderName = contactManager.getContactName(senderPhone)

5. Update classifier:
   case RuleType.contact:
     return _matchContact(rule.value, notification.senderName);
   
   bool _matchContact(String contactName, String senderName) {
     return senderName?.toLowerCase().contains(
       contactName.toLowerCase()
     ) ?? false;
   }

6. UI automatically supports new type in Settings
```

### 3. Adding Cloud Sync

```
Add to data layer:

1. Create remote data source:
   abstract class RemoteClassificationDataSource {
     Future<void> syncRules(List<ClassificationRule> rules);
     Future<List<ClassificationRule>> fetchRules();
   }

2. Create implementation:
   class RemoteClassificationDataSourceImpl 
       implements RemoteClassificationDataSource {
     final DioClient dioClient;
     
     @override
     Future<void> syncRules(rules) async {
       await dioClient.post('/rules/sync', rules);
     }
   }

3. Update repository to sync:
   class ClassificationRepositoryImpl {
     final LocalClassificationDataSource local;
     final RemoteClassificationDataSource remote;
     
     @override
     Future<void> saveRule(ClassificationRule rule) async {
       // Save locally first
       await local.saveRule(rule);
       // Then sync to cloud
       try {
         await remote.syncRules(await getAllRules());
       } catch (e) {
         // Sync error, but local save succeeded
       }
     }
   }
```

### 4. Adding Notification Widget

```
Create new provider:

  final focusModeWidgetProvider = Provider<String>((ref) {
    final focusMode = ref.watch(focusModeProvider);
    return focusMode.maybeWhen(
      data: (mode) => mode.isEnabled ? "ON" : "OFF",
      orElse: () => "?",
    );
  });

Create widget:

  class FocusModeWidget extends ConsumerWidget {
    @override
    Widget build(BuildContext context, WidgetRef ref) {
      final status = ref.watch(focusModeWidgetProvider);
      return Text("Focus: $status");
    }
  }

Add to home screen via platform channels (Android side):
  // Add AppWidgetProvider, AppWidgetConfigureActivity
  // Update AndroidManifest.xml
  // Implement widget update service
```

---

This deep dive provides the complete technical picture. Use this alongside ARCHITECTURE.md and SETUP.md for full understanding.
