# 📘 COMPLETE TECHNICAL DOCUMENTATION
## Local Events App - Hyper-Local Event Discovery Platform

**Version:** 1.0.0 MVP  
**Target Platform:** Flutter (Android & iOS)  
**Target Audience:** Karachi, Pakistan  
**Last Updated:** 2026-02-08

---

## 📋 TABLE OF CONTENTS

### PART 1: PROJECT OVERVIEW
1. [Introduction](#1-introduction)
2. [System Architecture](#2-system-architecture)
3. [Technology Stack](#3-technology-stack)
4. [Project Structure](#4-project-structure)

### PART 2: SETUP & INSTALLATION
5. [Prerequisites](#5-prerequisites)
6. [Google Cloud Console Setup](#6-google-cloud-console-setup)
7. [Flutter Project Setup](#7-flutter-project-setup)
8. [Platform Configuration](#8-platform-configuration)

### PART 3: CODE DOCUMENTATION
9. [Models Layer](#9-models-layer)
10. [Services Layer](#10-services-layer)
11. [Configuration Layer](#11-configuration-layer)
12. [Screens Layer](#12-screens-layer)

### PART 4: FEATURES & FUNCTIONALITY
13. [Map Display System](#13-map-display-system)
14. [Event Marker Clustering](#14-event-marker-clustering)
15. [Event Creation Flow](#15-event-creation-flow)
16. [User Interaction Patterns](#16-user-interaction-patterns)

### PART 5: REFERENCE & APPENDIX
17. [Function Reference](#17-function-reference)
18. [Customization Guide](#18-customization-guide)
19. [Troubleshooting](#19-troubleshooting)
20. [Future Enhancements](#20-future-enhancements)

---

# PART 1: PROJECT OVERVIEW

## 1. INTRODUCTION

### 1.1 Project Purpose
The Local Events App is a hyper-local event discovery platform designed to help people in Karachi, Pakistan find and create community events. The app aims to:
- Reduce social isolation
- Facilitate real-world connections
- Promote community activities
- Help people discover local events easily

### 1.2 MVP Scope
This Minimum Viable Product (MVP) includes:
- ✅ Interactive Google Map with custom styling
- ✅ User location tracking
- ✅ Event creation with location search
- ✅ Event marker clustering (multiple events at same location)
- ✅ Event browsing via bottom sheets
- ✅ In-memory event storage

### 1.3 Not Included in MVP
- ❌ User authentication
- ❌ Backend API / Database
- ❌ Event categories & filtering
- ❌ Date/time selection
- ❌ Event images
- ❌ RSVP/attendance tracking
- ❌ Push notifications
- ❌ Social sharing

### 1.4 Key Design Principles
1. **Simplicity First** - Minimal UI, maximum clarity
2. **User-Centric** - Focus on user experience over features
3. **Local Focus** - Karachi-specific locations and culture
4. **Scalable Architecture** - Easy to extend with new features
5. **Professional Quality** - Production-ready code patterns

---

## 2. SYSTEM ARCHITECTURE

### 2.1 High-Level Architecture

```
┌─────────────────────────────────────────┐
│           PRESENTATION LAYER            │
│  (Screens / UI Components)              │
│  - MapScreen                            │
│  - AddEventScreen                       │
└─────────────┬───────────────────────────┘
              │
┌─────────────┴───────────────────────────┐
│          BUSINESS LOGIC LAYER           │
│  (Services)                             │
│  - LocationService                      │
│  - EventStorageService                  │
└─────────────┬───────────────────────────┘
              │
┌─────────────┴───────────────────────────┐
│            DATA LAYER                   │
│  (Models)                               │
│  - EventModel                           │
└─────────────────────────────────────────┘
              │
┌─────────────┴───────────────────────────┐
│         CONFIGURATION LAYER             │
│  - MapStyles                            │
│  - MapConfig                            │
└─────────────────────────────────────────┘
              │
┌─────────────┴───────────────────────────┐
│        EXTERNAL SERVICES                │
│  - Google Maps SDK                      │
│  - Geolocator                           │
│  - Permission Handler                   │
└─────────────────────────────────────────┘
```

### 2.2 Data Flow

#### Event Creation Flow:
```
User → AddEventScreen → EventStorageService → MapScreen → GoogleMap
  1. User taps "+" button
  2. Opens AddEventScreen
  3. User fills title + location
  4. Taps "Create Event"
  5. EventStorageService.addEvent()
  6. Returns to MapScreen
  7. MapScreen reloads markers
  8. Google Map displays new marker
```

#### Event Viewing Flow:
```
User → Map Marker → Bottom Sheet → Event Details Dialog
  1. User taps marker on map
  2. System checks event count at location
  3. Opens bottom sheet with event list
  4. User taps event card
  5. Shows event details dialog
  6. User can join/view more info
```

### 2.3 State Management
**Approach:** Built-in Flutter State Management (setState)

**Why not Provider/Riverpod/Bloc?**
- MVP simplicity - no external state management needed
- Single screen state (MapScreen)
- Easy to understand for junior developers
- Can migrate to state management later if needed

**State Holders:**
- `_MapScreenState`: Holds all map-related state
- `_AddEventScreenState`: Holds form state
- `EventStorageService`: Singleton pattern for event storage

---

## 3. TECHNOLOGY STACK

### 3.1 Core Technologies

| Technology | Version | Purpose |
|------------|---------|---------|
| Flutter | 3.10+ | Cross-platform mobile framework |
| Dart | 3.0+ | Programming language |
| Google Maps Flutter | 2.6.0 | Map display & interaction |
| Geolocator | 11.0.0 | Location services |
| Permission Handler | 11.3.0 | Runtime permissions |
| UUID | 4.3.3 | Unique ID generation |

### 3.2 Platform SDKs

**Android:**
- minSdkVersion: 21 (Android 5.0 Lollipop)
- targetSdkVersion: 34 (Android 14)
- Maps SDK for Android

**iOS:**
- Minimum Version: 14.0
- Maps SDK for iOS
- CoreLocation Framework

### 3.3 External APIs

| API | Usage | Required |
|-----|-------|----------|
| Google Maps SDK | Map display | ✅ Yes |
| Geolocation API | User location | ✅ Yes |
| Places API | Location search | ❌ No (MVP uses static data) |

---

## 4. PROJECT STRUCTURE

### 4.1 Directory Structure

```
local_events_app/
├── android/                      # Android platform code
│   ├── app/
│   │   ├── build.gradle         # Android build configuration
│   │   └── src/
│   │       └── main/
│   │           └── AndroidManifest.xml  # Permissions & API keys
│   └── build.gradle             # Project-level build config
│
├── ios/                          # iOS platform code
│   ├── Runner/
│   │   ├── AppDelegate.swift    # iOS app delegate & API key
│   │   └── Info.plist           # iOS permissions & config
│   └── Podfile                  # CocoaPods dependencies
│
├── lib/                          # Main application code
│   ├── main.dart                # App entry point
│   │
│   ├── models/                  # Data models
│   │   └── event_model.dart    # Event data structure
│   │
│   ├── services/                # Business logic layer
│   │   ├── location_service.dart      # Location handling
│   │   └── event_storage_service.dart # Event CRUD operations
│   │
│   ├── config/                  # Configuration files
│   │   ├── map_styles.dart     # Map visual styles (JSON)
│   │   └── map_config.dart     # Map behavior settings
│   │
│   └── screens/                 # UI screens
│       ├── map_screen.dart     # Main map view
│       └── add_event_screen.dart # Event creation form
│
├── pubspec.yaml                 # Flutter dependencies
├── README.md                    # Project overview
└── [GUIDES]                     # Documentation files
    ├── SETUP_GUIDE.md
    ├── IMPLEMENTATION_STEPS.md
    ├── CUSTOMIZATION_GUIDE.md
    └── MVP_EVENT_MARKERS_GUIDE.md
```

### 4.2 File Purposes

| File | Lines | Purpose | Dependencies |
|------|-------|---------|--------------|
| `main.dart` | ~80 | App initialization, theme setup | MaterialApp |
| `event_model.dart` | ~50 | Event data structure | google_maps_flutter |
| `location_service.dart` | ~100 | GPS, permissions, tracking | geolocator |
| `event_storage_service.dart` | ~150 | In-memory event storage | google_maps_flutter |
| `map_styles.dart` | ~400 | Map color customization | None |
| `map_config.dart` | ~200 | Map behavior settings | google_maps_flutter |
| `map_screen.dart` | ~750 | Main map UI & logic | All services |
| `add_event_screen.dart` | ~380 | Event creation form | event_model, services |

---

# PART 2: SETUP & INSTALLATION

## 5. PREREQUISITES

### 5.1 Required Software

**Development Environment:**
```bash
✅ Flutter SDK 3.10.0 or higher
✅ Dart SDK 3.0.0 or higher
✅ Android Studio (for Android development)
✅ Xcode (for iOS development - Mac only)
✅ Visual Studio Code or Android Studio IDE
✅ Git (for version control)
```

**Verification Commands:**
```bash
# Check Flutter installation
flutter doctor

# Expected output:
[✓] Flutter (Channel stable, 3.19.0)
[✓] Android toolchain
[✓] Xcode (for iOS development)
[✓] VS Code / Android Studio
[✓] Connected device
```

### 5.2 Accounts Required

1. **Google Cloud Console Account**
   - Purpose: Google Maps API keys
   - Cost: Free tier ($200/month credit)
   - URL: https://console.cloud.google.com

2. **Apple Developer Account** (iOS only)
   - Purpose: iOS code signing
   - Cost: Free for development, $99/year for distribution
   - URL: https://developer.apple.com

### 5.3 Knowledge Prerequisites

**For Developers:**
- ✅ Dart programming language basics
- ✅ Flutter widget tree concepts
- ✅ Async/await patterns
- ✅ State management (setState)
- ✅ Basic Git operations

**Nice to Have:**
- ⭐ Google Maps API experience
- ⭐ Mobile permissions handling
- ⭐ JSON parsing
- ⭐ Platform-specific code (Android/iOS)

---

## 6. GOOGLE CLOUD CONSOLE SETUP

### 6.1 Create Project

**Step-by-Step:**

1. Navigate to https://console.cloud.google.com
2. Click "Select a project" dropdown (top bar)
3. Click "NEW PROJECT"
4. Project Name: `Local Events App` (or your choice)
5. Organization: Leave default
6. Location: Leave default
7. Click "CREATE"
8. Wait 30-60 seconds for project creation

### 6.2 Enable APIs

**Required APIs:**

Navigate to: APIs & Services → Library

**Enable these three APIs:**

1. **Maps SDK for Android**
   - Search: "Maps SDK for Android"
   - Click on it
   - Click "ENABLE"
   - Wait for confirmation

2. **Maps SDK for iOS**
   - Search: "Maps SDK for iOS"
   - Click on it
   - Click "ENABLE"
   - Wait for confirmation

3. **Geolocation API**
   - Search: "Geolocation API"
   - Click on it
   - Click "ENABLE"
   - Wait for confirmation

### 6.3 Create API Keys

**Android API Key:**

1. Go to: APIs & Services → Credentials
2. Click "CREATE CREDENTIALS"
3. Select "API key"
4. Copy the key immediately (you'll need it later)
5. Click "RESTRICT KEY" (very important for security!)
6. Name: "Android Key"
7. Application restrictions:
   - Select "Android apps"
   - Click "Add an item"
   - Package name: `com.example.local_events_app` (or your package)
   - SHA-1 certificate fingerprint: (see below)
8. API restrictions:
   - Select "Restrict key"
   - Check "Maps SDK for Android"
   - Check "Geolocation API"
9. Click "SAVE"

**Get SHA-1 Fingerprint:**
```bash
cd android
./gradlew signingReport

# Look for "SHA1" under "Variant: debug"
# Copy the entire SHA1 string (e.g., A1:B2:C3:...)
```

**iOS API Key:**

1. Go to: APIs & Services → Credentials
2. Click "CREATE CREDENTIALS"
3. Select "API key"
4. Copy the key immediately
5. Click "RESTRICT KEY"
6. Name: "iOS Key"
7. Application restrictions:
   - Select "iOS apps"
   - Click "Add an item"
   - Bundle ID: `com.example.localEventsApp` (or your bundle ID)
8. API restrictions:
   - Select "Restrict key"
   - Check "Maps SDK for iOS"
   - Check "Geolocation API"
9. Click "SAVE"

### 6.4 Enable Billing

**⚠️ REQUIRED:** Google requires billing even for free tier

1. Go to: Billing
2. Click "LINK A BILLING ACCOUNT"
3. Create billing account
4. Enter payment details
5. Accept terms

**Don't worry about costs:**
- Free tier: $200 credit per month
- Typical MVP usage: $0-5 per month
- Set up budget alerts for safety

---

## 7. FLUTTER PROJECT SETUP

### 7.1 Create New Project

```bash
# Navigate to desired directory
cd ~/projects

# Create Flutter project
flutter create local_events_app

# Navigate into project
cd local_events_app

# Verify project structure
ls -la
```

### 7.2 Update Dependencies

**Edit `pubspec.yaml`:**

```yaml
name: local_events_app
description: A hyper-local event discovery app for Karachi

publish_to: 'none'

version: 1.0.0+1

environment:
  sdk: '>=3.0.0 <4.0.0'

dependencies:
  flutter:
    sdk: flutter
  
  # Google Maps
  google_maps_flutter: ^2.6.0
  
  # Location Services
  geolocator: ^11.0.0
  permission_handler: ^11.3.0
  
  # Utilities
  uuid: ^4.3.3

dev_dependencies:
  flutter_test:
    sdk: flutter
  flutter_lints: ^3.0.0

flutter:
  uses-material-design: true
```

**Install Dependencies:**
```bash
flutter pub get

# Expected output:
# Running "flutter pub get" in local_events_app...
# Resolving dependencies...
# Got dependencies!
```

### 7.3 Add Project Files

**Create Directory Structure:**
```bash
mkdir -p lib/models
mkdir -p lib/services
mkdir -p lib/config
mkdir -p lib/screens
```

**Copy Files:**
Copy all provided files to their respective directories:
- `event_model.dart` → `lib/models/`
- `location_service.dart` → `lib/services/`
- `event_storage_service.dart` → `lib/services/`
- `map_styles.dart` → `lib/config/`
- `map_config.dart` → `lib/config/`
- `map_screen.dart` → `lib/screens/`
- `add_event_screen.dart` → `lib/screens/`
- `main.dart` → `lib/`

---

## 8. PLATFORM CONFIGURATION

### 8.1 Android Configuration

**File 1: `android/app/build.gradle`**

Location: `android/app/build.gradle`

Find and update `minSdkVersion`:
```gradle
android {
    defaultConfig {
        applicationId "com.example.local_events_app"
        minSdkVersion 21  // ← CHANGE THIS from 16 to 21
        targetSdkVersion flutter.targetSdkVersion
        versionCode flutterVersionCode.toInteger()
        versionName flutterVersionName
    }
}
```

**File 2: `android/app/src/main/AndroidManifest.xml`**

Location: `android/app/src/main/AndroidManifest.xml`

Add permissions **BEFORE** `<application>` tag:
```xml
<manifest xmlns:android="http://schemas.android.com/apk/res/android">
    
    <!-- ADD THESE PERMISSIONS -->
    <uses-permission android:name="android.permission.INTERNET"/>
    <uses-permission android:name="android.permission.ACCESS_FINE_LOCATION"/>
    <uses-permission android:name="android.permission.ACCESS_COARSE_LOCATION"/>
    
    <application
        android:label="Local Events"
        android:name="${applicationName}"
        android:icon="@mipmap/ic_launcher">
        
        <!-- ADD API KEY HERE -->
        <meta-data
            android:name="com.google.android.geo.API_KEY"
            android:value="YOUR_ANDROID_API_KEY_HERE"/>
        
        <!-- Rest of the application tag... -->
    </application>
</manifest>
```

**⚠️ CRITICAL:** Replace `YOUR_ANDROID_API_KEY_HERE` with your actual Android API key from step 6.3!

### 8.2 iOS Configuration

**File 1: `ios/Podfile`**

Location: `ios/Podfile`

Update platform version:
```ruby
# Uncomment this line and ensure it's at least 14.0
platform :ios, '14.0'

# Rest of Podfile...
```

**File 2: `ios/Runner/Info.plist`**

Location: `ios/Runner/Info.plist`

Add **BEFORE** the last `</dict>`:
```xml
<key>NSLocationWhenInUseUsageDescription</key>
<string>We need your location to show nearby events and activities</string>

<key>NSLocationAlwaysUsageDescription</key>
<string>We need your location to show nearby events and activities</string>

<key>io.flutter.embedded_views_preview</key>
<true/>
```

**File 3: `ios/Runner/AppDelegate.swift`**

Location: `ios/Runner/AppDelegate.swift`

**Replace entire file contents:**
```swift
import UIKit
import Flutter
import GoogleMaps

@UIApplicationMain
@objc class AppDelegate: FlutterAppDelegate {
  override func application(
    _ application: UIApplication,
    didFinishLaunchingWithOptions launchOptions: [UIApplication.LaunchOptionsKey: Any]?
  ) -> Bool {
    GMSServices.provideAPIKey("YOUR_IOS_API_KEY_HERE")
    GeneratedPluginRegistrant.register(with: self)
    return super.application(application, didFinishLaunchingWithOptions: launchOptions)
  }
}
```

**⚠️ CRITICAL:** Replace `YOUR_IOS_API_KEY_HERE` with your actual iOS API key from step 6.3!

**File 4: Install CocoaPods Dependencies**

```bash
cd ios
pod install
cd ..
```

Expected output:
```
Analyzing dependencies
Downloading dependencies
Installing Google-Maps-iOS-Utils
Installing GoogleMaps
...
Pod installation complete!
```

---

# PART 3: CODE DOCUMENTATION

## 9. MODELS LAYER

### 9.1 EventModel (`lib/models/event_model.dart`)

**Purpose:** Represents a single event in the system

**File Location:** `lib/models/event_model.dart`  
**Lines of Code:** ~50  
**Dependencies:** `google_maps_flutter` (for LatLng)

**Class Definition:**
```dart
class EventModel {
  final String id;              // Unique identifier
  final String title;           // Event name
  final LatLng location;        // Geographic coordinates
  final String locationName;    // Human-readable location
  final DateTime createdAt;     // Creation timestamp
}
```

**Constructor:**
```dart
EventModel({
  required this.id,
  required this.title,
  required this.location,
  required this.locationName,
  DateTime? createdAt,
}) : createdAt = createdAt ?? DateTime.now();
```

**Methods:**

1. **toJson()**
   - **Purpose:** Convert event to JSON format
   - **Returns:** `Map<String, dynamic>`
   - **Use Case:** Future API integration, local storage
   - **Example:**
     ```dart
     final json = event.toJson();
     // Result: {
     //   'id': 'abc123',
     //   'title': 'Morning Yoga',
     //   'latitude': 24.7830,
     //   'longitude': 67.0494,
     //   'locationName': 'Clifton Beach',
     //   'createdAt': '2026-02-08T10:30:00.000'
     // }
     ```

2. **fromJson()**
   - **Purpose:** Create event from JSON data
   - **Returns:** `EventModel`
   - **Use Case:** API response parsing, local storage retrieval
   - **Example:**
     ```dart
     final event = EventModel.fromJson(jsonData);
     ```

**When to Modify:**
- Adding new event properties (description, category, date/time)
- Adding validation logic
- Adding computed properties

**Example Usage:**
```dart
// Create new event
final event = EventModel(
  id: Uuid().v4(),
  title: 'Beach Cleanup',
  location: LatLng(24.7830, 67.0494),
  locationName: 'Clifton Beach, Karachi',
);

// Convert to JSON for API
final json = event.toJson();
await http.post(apiUrl, body: jsonEncode(json));

// Parse from API response
final event = EventModel.fromJson(responseJson);
```

---

## 10. SERVICES LAYER

### 10.1 LocationService (`lib/services/location_service.dart`)

**Purpose:** Handle all location-related operations (GPS, permissions)

**File Location:** `lib/services/location_service.dart`  
**Lines of Code:** ~100  
**Dependencies:** `geolocator`, `permission_handler`  
**Pattern:** Singleton

**Class Structure:**
```dart
class LocationService {
  // Singleton implementation
  static final LocationService _instance = LocationService._internal();
  factory LocationService() => _instance;
  LocationService._internal();
  
  // Methods...
}
```

**Why Singleton?**
- Only one location service should exist
- Shared across entire app
- Prevents multiple GPS listeners

**Methods:**

#### 1. isLocationServiceEnabled()
```dart
Future<bool> isLocationServiceEnabled()
```
**Purpose:** Check if device location services are turned on  
**Returns:** `true` if enabled, `false` if disabled  
**Use Case:** Before requesting location, check if GPS is on  
**Example:**
```dart
bool isEnabled = await locationService.isLocationServiceEnabled();
if (!isEnabled) {
  showDialog('Please turn on location services');
}
```

#### 2. requestLocationPermission()
```dart
Future<bool> requestLocationPermission()
```
**Purpose:** Request location permission from user  
**Returns:** `true` if granted, `false` if denied  
**Process:**
1. Checks current permission status
2. If denied → Requests permission
3. If denied forever → Opens app settings
4. Returns result

**Example:**
```dart
bool hasPermission = await locationService.requestLocationPermission();
if (hasPermission) {
  // Proceed with location features
} else {
  // Show error message
}
```

#### 3. getCurrentLocation()
```dart
Future<Position?> getCurrentLocation()
```
**Purpose:** Get user's current GPS coordinates  
**Returns:** `Position` object or `null` if failed  
**Includes:** Latitude, longitude, altitude, accuracy  
**Timeout:** 10 seconds  
**Example:**
```dart
Position? position = await locationService.getCurrentLocation();
if (position != null) {
  print('Lat: ${position.latitude}, Lng: ${position.longitude}');
}
```

#### 4. getLocationStream()
```dart
Stream<Position> getLocationStream()
```
**Purpose:** Real-time location updates (streaming)  
**Returns:** Stream of Position objects  
**Update Trigger:** Every 10 meters of movement  
**Use Case:** Live tracking, updating user location on map  
**Example:**
```dart
locationService.getLocationStream().listen((position) {
  print('User moved to: ${position.latitude}, ${position.longitude}');
  updateUserMarker(position);
});
```

#### 5. calculateDistance()
```dart
double calculateDistance({
  required double startLat,
  required double startLng,
  required double endLat,
  required double endLng,
})
```
**Purpose:** Calculate distance between two coordinates  
**Returns:** Distance in meters  
**Algorithm:** Haversine formula  
**Example:**
```dart
double distance = locationService.calculateDistance(
  startLat: 24.8753,  // Mazar-e-Quaid
  startLng: 67.0408,
  endLat: 24.7830,    // Clifton Beach
  endLng: 67.0494,
);
print('Distance: ${distance / 1000} km'); // Convert to km
```

**Error Handling:**
```dart
try {
  Position? position = await getCurrentLocation();
} catch (e) {
  print('Error: $e');
  // Handle specific errors:
  // - PermissionDeniedException
  // - LocationServiceDisabledException
  // - TimeoutException
}
```

---

### 10.2 EventStorageService (`lib/services/event_storage_service.dart`)

**Purpose:** In-memory storage and retrieval of events

**File Location:** `lib/services/event_storage_service.dart`  
**Lines of Code:** ~150  
**Dependencies:** `google_maps_flutter`  
**Pattern:** Singleton  
**Storage Type:** In-Memory (RAM) - Events lost on app restart

**Class Structure:**
```dart
class EventStorageService {
  // Singleton
  static final EventStorageService _instance = EventStorageService._internal();
  factory EventStorageService() => _instance;
  EventStorageService._internal();
  
  // Storage
  final List<EventModel> _events = [];
  
  // Methods...
}
```

**Methods:**

#### 1. getAllEvents()
```dart
List<EventModel> getAllEvents()
```
**Purpose:** Retrieve all stored events  
**Returns:** Unmodifiable list of events  
**Thread Safety:** Yes (unmodifiable)  
**Example:**
```dart
List<EventModel> events = eventStorage.getAllEvents();
print('Total events: ${events.length}');
```

#### 2. addEvent()
```dart
void addEvent(EventModel event)
```
**Purpose:** Add new event to storage  
**Parameters:** EventModel object  
**Triggers:** UI update if listeners exist  
**Example:**
```dart
final event = EventModel(
  id: Uuid().v4(),
  title: 'Morning Yoga',
  location: LatLng(24.7830, 67.0494),
  locationName: 'Clifton Beach',
);
eventStorage.addEvent(event);
```

#### 3. removeEvent()
```dart
void removeEvent(String eventId)
```
**Purpose:** Delete event by ID  
**Parameters:** Event ID string  
**Example:**
```dart
eventStorage.removeEvent('abc123');
```

#### 4. getEventById()
```dart
EventModel? getEventById(String eventId)
```
**Purpose:** Find specific event  
**Returns:** EventModel or null if not found  
**Example:**
```dart
EventModel? event = eventStorage.getEventById('abc123');
if (event != null) {
  print('Found: ${event.title}');
}
```

#### 5. getEventsNearLocation() **[IMPORTANT]**
```dart
List<EventModel> getEventsNearLocation({
  required LatLng location,
  double radiusInMeters = 5000,
})
```
**Purpose:** Find events within radius of a point  
**Parameters:**
- `location`: Center point coordinates
- `radiusInMeters`: Search radius (default 5km)

**Returns:** List of events within radius  
**Example:**
```dart
LatLng clifton = LatLng(24.7830, 67.0494);
List<EventModel> nearbyEvents = eventStorage.getEventsNearLocation(
  location: clifton,
  radiusInMeters: 2000, // 2km radius
);
```

#### 6. groupEventsByLocation() **[CRITICAL - Clustering]**
```dart
Map<String, List<EventModel>> groupEventsByLocation({
  double clusterRadiusMeters = 50.0,
})
```
**Purpose:** Group events at same location for clustering  
**Parameters:**
- `clusterRadiusMeters`: How close events must be to cluster (default 50m)

**Returns:** Map of location keys to event lists  
**Algorithm:**
1. Iterate through all events
2. For each event, find nearby events (within radius)
3. Group them together
4. Create unique key based on location
5. Return grouped map

**Example Return Value:**
```dart
{
  "24.7830_67.0494": [Event1, Event2, Event3], // 3 events at Clifton
  "24.8753_67.0408": [Event4],                 // 1 event at Mazar
  "24.8476_67.0332": [Event5, Event6],         // 2 events at Frere Hall
}
```

**Example Usage:**
```dart
Map<String, List<EventModel>> clusters = eventStorage.groupEventsByLocation(
  clusterRadiusMeters: 100.0, // 100 meter clustering
);

for (var entry in clusters.entries) {
  print('Location ${entry.key}: ${entry.value.length} events');
}
```

**How Clustering Works:**
```
Step 1: All events
Event A: (24.7830, 67.0494) - Clifton Beach
Event B: (24.7831, 67.0495) - Clifton Beach parking (30m away)
Event C: (24.8753, 67.0408) - Mazar-e-Quaid (12km away)

Step 2: Distance calculation
Distance(A, B) = 30 meters  → Within 50m → CLUSTER
Distance(A, C) = 12,000 meters → Beyond 50m → SEPARATE

Step 3: Grouping
Cluster 1: [Event A, Event B]  → Shows "2" on marker
Cluster 2: [Event C]           → Shows "1" on marker
```

**Customization:**
```dart
// Strict clustering (exact same spot)
clusterRadiusMeters: 10.0

// Moderate clustering (same venue)
clusterRadiusMeters: 50.0  // DEFAULT

// Loose clustering (nearby area)
clusterRadiusMeters: 100.0

// Very loose (same neighborhood)
clusterRadiusMeters: 500.0
```

#### 7. getEventsAtLocation()
```dart
List<EventModel> getEventsAtLocation(
  LatLng location,
  {double radiusMeters = 50.0}
)
```
**Purpose:** Get all events at a specific location  
**Use Case:** When user taps a marker  
**Example:**
```dart
List<EventModel> eventsHere = eventStorage.getEventsAtLocation(
  LatLng(24.7830, 67.0494),
  radiusMeters: 50.0,
);
```

#### 8. clearAll()
```dart
void clearAll()
```
**Purpose:** Delete all events (testing/logout)  
**Example:**
```dart
eventStorage.clearAll();
```

**Data Persistence Notes:**

⚠️ **IMPORTANT:** This is in-memory storage!
- Events exist only while app is running
- Closing app → All events lost
- Hot reload → Events usually persist
- Hot restart → Events lost

**For Production:**
```dart
// Replace with Firebase Firestore
await FirebaseFirestore.instance.collection('events').add(event.toJson());

// Or SQLite
await database.insert('events', event.toJson());

// Or REST API
await http.post('https://api.yourserver.com/events', body: event.toJson());
```

---

## 11. CONFIGURATION LAYER

### 11.1 MapStyles (`lib/config/map_styles.dart`)

**Purpose:** Define visual appearance of Google Maps

**File Location:** `lib/config/map_styles.dart`  
**Lines of Code:** ~450  
**Dependencies:** None  
**Format:** JSON strings

**Available Styles:**

1. **cleanMinimalStyle** (Default)
   - Soft pastel colors
   - No POI labels (restaurants, malls)
   - White roads at all zoom levels
   - Light green parks
   - Light blue water
   - Perfect for event-focused apps

2. **ultraCleanStyle**
   - Even more minimal
   - All labels hidden
   - Ultra-clean look

3. **nightModeStyle**
   - Dark theme
   - Good for night time usage

**How to Use:**
```dart
// In map_screen.dart
controller.setMapStyle(MapStyles.defaultStyle);

// Or specific style
controller.setMapStyle(MapStyles.nightModeStyle);

// Or dynamic based on theme
controller.setMapStyle(
  MapStyles.getStyleForTheme(isDarkMode)
);
```

**Style Structure:**
```json
[
  {
    "featureType": "water",           // Map element
    "elementType": "geometry",        // Visual aspect
    "stylers": [
      {"color": "#b3e5fc"}           // Hex color
    ]
  }
]
```

**Key Feature Types:**
- `water` - Oceans, lakes, rivers
- `landscape` - General background
- `road` - All types of roads
- `road.highway` - Highways specifically
- `road.local` - Small local roads
- `poi` - Points of interest
- `poi.park` - Parks
- `poi.business` - Businesses
- `transit` - Transit lines

**Customization Guide:**

**Change Water Color:**
```dart
{
  "featureType": "water",
  "stylers": [{"color": "#YOUR_COLOR"}]
}
```

**Hide All Labels:**
```dart
{
  "elementType": "labels",
  "stylers": [{"visibility": "off"}]
}
```

**Change Road Color:**
```dart
{
  "featureType": "road",
  "elementType": "geometry",
  "stylers": [{"color": "#ffffff"}]  // White roads
}
```

**External Tools:**
- Google Maps Styling Wizard: https://mapstyle.withgoogle.com
- Snazzy Maps (community styles): https://snazzymaps.com

**Common Issues:**

❌ **Streets turn grey when zooming**
✅ **Solution:** Explicitly set colors for all road types:
```dart
{
  "featureType": "road",
  "elementType": "geometry.fill",
  "stylers": [{"color": "#ffffff"}]
},
{
  "featureType": "road.arterial",
  "elementType": "geometry.fill",
  "stylers": [{"color": "#ffffff"}]
}
// ... repeat for all road types
```

---

### 11.2 MapConfig (`lib/config/map_config.dart`)

**Purpose:** Centralized map behavior configuration

**File Location:** `lib/config/map_config.dart`  
**Lines of Code:** ~200  
**Dependencies:** `google_maps_flutter`

**Configuration Categories:**

#### 1. Zoom Settings
```dart
static const double defaultZoom = 14.0;  // Initial zoom
static const double minZoom = 10.0;       // Minimum (zoomed out)
static const double maxZoom = 18.0;       // Maximum (zoomed in)
```

**Zoom Level Guide:**
- 0-5: World/continent view
- 6-9: Country view
- 10-12: City view
- 13-15: Neighborhood view ⭐ **Best for events**
- 16-18: Street level
- 19-21: Building level

#### 2. Animation Settings
```dart
static const int cameraMoveAnimationDuration = 1000; // milliseconds
```

**Recommended Values:**
- `500` = Fast (snappy feel)
- `1000` = Normal ⭐ **Best UX**
- `2000` = Slow (cinematic)

#### 3. Map Interaction
```dart
static const bool rotateGesturesEnabled = false;
static const bool tiltGesturesEnabled = false;
static const bool scrollGesturesEnabled = true;
static const bool zoomGesturesEnabled = true;
static const bool zoomControlsEnabled = false;  // Hide +/- buttons
static const bool compassEnabled = false;
static const bool myLocationButtonEnabled = false; // We have custom button
```

#### 4. Map UI Features
```dart
static const bool mapToolbarEnabled = false;    // Opens Google Maps app
static const bool indoorViewEnabled = false;    // Indoor maps
static const bool trafficEnabled = false;       // Traffic layer
static const bool buildingsEnabled = false;     // 3D buildings
```

#### 5. Location Settings
```dart
static const double locationUpdateDistance = 10.0;  // meters
static const int locationTimeoutSeconds = 10;
```

#### 6. Default Location (Fallback)
```dart
static const LatLng defaultLocation = LatLng(
  24.8607,  // Karachi latitude
  67.0011,  // Karachi longitude
);
static const String defaultLocationName = "Karachi";
```

**Helper Methods:**

```dart
// Get camera position for location
CameraPosition getCameraPosition({
  required LatLng target,
  double? zoom,
  double? tilt,
  double? bearing,
})

// Create camera update
CameraUpdate moveTo(LatLng target, {double? zoom})

// Animate camera with controller
Future<void> animateCamera(
  GoogleMapController controller,
  LatLng target,
  {double? zoom}
)
```

**Usage Example:**
```dart
// In map_screen.dart
final camera = MapConfig.getCameraPosition(
  target: userLocation,
  zoom: 15.0,
);

// Animate to location
await MapConfig.animateCamera(
  controller,
  eventLocation,
  zoom: 16.0,
);
```

---

[CONTINUED IN NEXT FILE DUE TO LENGTH...]

This is Part 1 of the documentation. Would you like me to continue with:
- Part 2 (Screens Layer - map_screen.dart and add_event_screen.dart)
- Part 3 (Features & Functionality)
- Part 4 (Function Reference & Customization)
- Part 5 (Troubleshooting & Future Enhancements)

This will be a comprehensive 50+ page guide covering every single detail.