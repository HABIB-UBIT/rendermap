# 📖 COMPLETE FUNCTION REFERENCE GUIDE

## Quick Navigation Index

### Services
- [LocationService](#locationservice-functions)
- [EventStorageService](#eventstorageservice-functions)

### Screens
- [MapScreen](#mapscreen-functions)
- [AddEventScreen](#addeventscreen-functions)

### Configuration
- [MapStyles](#mapstyles-reference)
- [MapConfig](#mapconfig-reference)

---

## LOCATIONSERVICE FUNCTIONS

### isLocationServiceEnabled()
```dart
Future<bool> isLocationServiceEnabled()
```
**File:** `lib/services/location_service.dart`  
**Line:** ~15  
**Purpose:** Check if GPS is enabled on device  
**Returns:** `true` if enabled, `false` if disabled  
**Usage:**
```dart
bool enabled = await locationService.isLocationServiceEnabled();
if (!enabled) {
  showDialog('Please enable GPS');
}
```

---

### requestLocationPermission()
```dart
Future<bool> requestLocationPermission()
```
**File:** `lib/services/location_service.dart`  
**Line:** ~20  
**Purpose:** Request location permission from user  
**Returns:** `true` if granted, `false` if denied  
**Process:**
1. Check current permission
2. Request if not granted
3. Open settings if denied forever
4. Return result

**Usage:**
```dart
bool hasPermission = await locationService.requestLocationPermission();
```

---

### getCurrentLocation()
```dart
Future<Position?> getCurrentLocation()
```
**File:** `lib/services/location_service.dart`  
**Line:** ~50  
**Purpose:** Get current GPS coordinates  
**Returns:** Position object or null  
**Timeout:** 10 seconds  
**Accuracy:** High  
**Usage:**
```dart
Position? pos = await locationService.getCurrentLocation();
if (pos != null) {
  print('Lat: ${pos.latitude}, Lng: ${pos.longitude}');
}
```

---

### getLocationStream()
```dart
Stream<Position> getLocationStream()
```
**File:** `lib/services/location_service.dart`  
**Line:** ~75  
**Purpose:** Real-time location updates  
**Returns:** Stream of positions  
**Update Frequency:** Every 10 meters  
**Usage:**
```dart
locationService.getLocationStream().listen((position) {
  updateUserMarker(position);
});
```

---

### calculateDistance()
```dart
double calculateDistance({
  required double startLat,
  required double startLng,
  required double endLat,
  required double endLng,
})
```
**File:** `lib/services/location_service.dart`  
**Line:** ~90  
**Purpose:** Calculate distance between two points  
**Returns:** Distance in meters  
**Algorithm:** Haversine formula  
**Usage:**
```dart
double meters = locationService.calculateDistance(
  startLat: 24.8753,
  startLng: 67.0408,
  endLat: 24.7830,
  endLng: 67.0494,
);
double km = meters / 1000;
```

---

## EVENTSTORAGESERVICE FUNCTIONS

### getAllEvents()
```dart
List<EventModel> getAllEvents()
```
**File:** `lib/services/event_storage_service.dart`  
**Line:** ~20  
**Purpose:** Get all stored events  
**Returns:** Unmodifiable list  
**Usage:**
```dart
List<EventModel> events = eventStorage.getAllEvents();
print('Total: ${events.length}');
```

---

### addEvent()
```dart
void addEvent(EventModel event)
```
**File:** `lib/services/event_storage_service.dart`  
**Line:** ~25  
**Purpose:** Add new event  
**Side Effects:** Updates storage  
**Usage:**
```dart
eventStorage.addEvent(newEvent);
```

---

### removeEvent()
```dart
void removeEvent(String eventId)
```
**File:** `lib/services/event_storage_service.dart`  
**Line:** ~30  
**Purpose:** Delete event by ID  
**Usage:**
```dart
eventStorage.removeEvent('abc123');
```

---

### getEventById()
```dart
EventModel? getEventById(String eventId)
```
**File:** `lib/services/event_storage_service.dart`  
**Line:** ~35  
**Purpose:** Find event by ID  
**Returns:** Event or null  
**Usage:**
```dart
EventModel? event = eventStorage.getEventById('abc123');
```

---

### getEventsNearLocation()
```dart
List<EventModel> getEventsNearLocation({
  required LatLng location,
  double radiusInMeters = 5000,
})
```
**File:** `lib/services/event_storage_service.dart`  
**Line:** ~45  
**Purpose:** Find events within radius  
**Default Radius:** 5km  
**Usage:**
```dart
List<EventModel> nearby = eventStorage.getEventsNearLocation(
  location: LatLng(24.7830, 67.0494),
  radiusInMeters: 2000,
);
```

---

### groupEventsByLocation() **[CLUSTERING]**
```dart
Map<String, List<EventModel>> groupEventsByLocation({
  double clusterRadiusMeters = 50.0,
})
```
**File:** `lib/services/event_storage_service.dart`  
**Line:** ~60  
**Purpose:** Cluster events by proximity  
**Default Radius:** 50 meters  
**Returns:** Map of location to events  
**Usage:**
```dart
Map<String, List<EventModel>> clusters = 
    eventStorage.groupEventsByLocation(clusterRadiusMeters: 100);
```

**Return Format:**
```dart
{
  "24.7830_67.0494": [Event1, Event2, Event3],  // 3 events
  "24.8753_67.0408": [Event4],                  // 1 event
}
```

**When to Use:**
- Creating map markers
- Preventing marker overlap
- Showing event counts

**When to Modify:**
- Want different clustering radius
- Need different clustering algorithm
- Want time-based clustering

**Customization:**
```dart
// Strict (same spot)
clusterRadiusMeters: 10.0

// Moderate (same venue) - DEFAULT
clusterRadiusMeters: 50.0

// Loose (nearby)
clusterRadiusMeters: 100.0
```

---

### getEventsAtLocation()
```dart
List<EventModel> getEventsAtLocation(
  LatLng location,
  {double radiusMeters = 50.0}
)
```
**File:** `lib/services/event_storage_service.dart`  
**Line:** ~95  
**Purpose:** Get events at specific location  
**Default Radius:** 50 meters  
**Usage:**
```dart
List<EventModel> eventsHere = eventStorage.getEventsAtLocation(
  LatLng(24.7830, 67.0494),
);
```

---

### clearAll()
```dart
void clearAll()
```
**File:** `lib/services/event_storage_service.dart`  
**Line:** ~105  
**Purpose:** Delete all events  
**Use Case:** Logout, testing  
**Usage:**
```dart
eventStorage.clearAll();
```

---

## MAPSCREEN FUNCTIONS

### _initializePulseAnimation()
```dart
void _initializePulseAnimation()
```
**File:** `lib/screens/map_screen.dart`  
**Line:** ~60  
**Purpose:** Setup marker pulse animation  
**Called:** Once in initState()  
**Duration:** 2000ms (from MapConfig)

---

### _initializeMap()
```dart
Future<void> _initializeMap()
```
**File:** `lib/screens/map_screen.dart`  
**Line:** ~75  
**Purpose:** Initialize map and get location  
**Flow:**
1. Request permission
2. Get location
3. Update state
4. Move camera
5. Load markers

---

### _moveCameraToUserLocation()
```dart
Future<void> _moveCameraToUserLocation()
```
**File:** `lib/screens/map_screen.dart`  
**Line:** ~110  
**Purpose:** Animate camera to user  
**Animation Duration:** 1000ms

---

### _loadEventMarkers() **[CRITICAL]**
```dart
Future<void> _loadEventMarkers()
```
**File:** `lib/screens/map_screen.dart`  
**Line:** ~450  
**Purpose:** Create clustered markers  
**Process:**
1. Group events by location
2. Create marker for each cluster
3. Update state

**When Called:**
- After map initialization
- After creating new event
- After deleting event

**Performance:** O(n²) for clustering, fast for < 1000 events

---

### _createClusteredMarker()
```dart
Future<Marker> _createClusteredMarker(
  List<EventModel> events,
  int eventCount,
)
```
**File:** `lib/screens/map_screen.dart`  
**Line:** ~470  
**Purpose:** Create single marker for cluster  
**Parameters:**
- events: List of events at location
- eventCount: Number to display

**Returns:** Configured Marker

---

### _createCustomMarkerBitmap()
```dart
Future<BitmapDescriptor> _createCustomMarkerBitmap(
  String count,
  Color color,
)
```
**File:** `lib/screens/map_screen.dart`  
**Line:** ~500  
**Purpose:** Draw custom marker icon  
**Size:** 120x120 pixels  
**Elements:**
- Shadow
- White border
- Colored circle
- Count number

**Performance:** ~50ms per marker

---

### _showEventListBottomSheet()
```dart
void _showEventListBottomSheet(List<EventModel> events)
```
**File:** `lib/screens/map_screen.dart`  
**Line:** ~550  
**Purpose:** Show events in bottom sheet  
**Type:** Draggable modal  
**Sizes:**
- Initial: 50% screen
- Min: 30%
- Max: 90%

**When Called:**
- User taps marker (single or cluster)

---

### _buildEventListItem()
```dart
Widget _buildEventListItem(EventModel event)
```
**File:** `lib/screens/map_screen.dart`  
**Line:** ~600  
**Purpose:** Build single event card  
**Layout:** Icon + Title + Time + Arrow

---

### _showEventDetailsDialog()
```dart
void _showEventDetailsDialog(EventModel event)
```
**File:** `lib/screens/map_screen.dart`  
**Line:** ~630  
**Purpose:** Show event details modal  
**Actions:**
- CLOSE → Dismiss
- JOIN EVENT → Future feature

---

### _getTimeAgo()
```dart
String _getTimeAgo(DateTime dateTime)
```
**File:** `lib/screens/map_screen.dart`  
**Line:** ~670  
**Purpose:** Convert DateTime to "X ago"  
**Examples:**
- "Just now"
- "5 minutes ago"
- "2 hours ago"
- "3 days ago"

---

### _navigateToAddEvent()
```dart
Future<void> _navigateToAddEvent()
```
**File:** `lib/screens/map_screen.dart`  
**Line:** ~700  
**Purpose:** Open event creation screen  
**Returns:** EventModel or null  
**Side Effects:**
- If event created → Reload markers
- Animate to new event

---

### _onRecenterPressed()
```dart
Future<void> _onRecenterPressed()
```
**File:** `lib/screens/map_screen.dart`  
**Line:** ~720  
**Purpose:** Recenter map on user  
**Logic:**
- If location known → Move camera
- If unknown → Get location → Move

---

### _buildMap()
```dart
Widget _buildMap()
```
**File:** `lib/screens/map_screen.dart`  
**Line:** ~200  
**Purpose:** Build GoogleMap widget  
**Returns:** GoogleMap configured

---

### _buildSearchBar()
```dart
Widget _buildSearchBar()
```
**File:** `lib/screens/map_screen.dart`  
**Line:** ~250  
**Purpose:** Build search input UI  
**Current:** Read-only (MVP)

---

### _buildRecenterButton()
```dart
Widget _buildRecenterButton()
```
**File:** `lib/screens/map_screen.dart`  
**Line:** ~300  
**Purpose:** Build GPS button  
**Position:** Bottom-right, above + button

---

### _buildAddEventButton()
```dart
Widget _buildAddEventButton()
```
**File:** `lib/screens/map_screen.dart`  
**Line:** ~350  
**Purpose:** Build create event button  
**Visual:** Red circle with +

---

## ADDEVENTSCREEN FUNCTIONS

### _searchLocation()
```dart
void _searchLocation(String query)
```
**File:** `lib/screens/add_event_screen.dart`  
**Line:** ~260  
**Purpose:** Filter location suggestions  
**Algorithm:** Case-insensitive substring match

---

### _selectLocation()
```dart
void _selectLocation(Map<String, dynamic> location)
```
**File:** `lib/screens/add_event_screen.dart`  
**Line:** ~280  
**Purpose:** Save selected location  
**Side Effects:**
- Updates _selectedLocation
- Updates _selectedLocationName
- Hides suggestions

---

### _createEvent()
```dart
void _createEvent()
```
**File:** `lib/screens/add_event_screen.dart`  
**Line:** ~300  
**Purpose:** Validate and create event  
**Flow:**
1. Validate form
2. Create EventModel
3. Save to storage
4. Show success message
5. Return to map

---

## MAPSTYLES REFERENCE

### cleanMinimalStyle
**File:** `lib/config/map_styles.dart`  
**Line:** ~23  
**Purpose:** Default map style  
**Features:**
- White roads
- Light blue water
- Light green parks
- No POI labels

**When to Use:** Production (default)

---

### ultraCleanStyle
**File:** `lib/config/map_styles.dart`  
**Line:** ~180  
**Purpose:** Minimal labels  
**Features:**
- All labels hidden
- Very clean

**When to Use:** Maximum simplicity

---

### nightModeStyle
**File:** `lib/config/map_styles.dart`  
**Line:** ~220  
**Purpose:** Dark theme  
**Features:**
- Dark colors
- Light text

**When to Use:** Dark mode app

---

### defaultStyle (getter)
```dart
static String get defaultStyle => cleanMinimalStyle;
```
**File:** `lib/config/map_styles.dart`  
**Line:** ~252  
**Purpose:** Get active style  
**Modify:** Change which style is default

---

### getStyleForTheme()
```dart
static String getStyleForTheme(bool isDarkMode)
```
**File:** `lib/config/map_styles.dart`  
**Line:** ~256  
**Purpose:** Dynamic style based on theme  
**Returns:** nightMode if dark, clean if light

---

## MAPCONFIG REFERENCE

### Zoom Constants
```dart
static const double defaultZoom = 14.0;
static const double minZoom = 10.0;
static const double maxZoom = 18.0;
```
**File:** `lib/config/map_config.dart`  
**Lines:** 16-18  
**Modify:** Change zoom levels

---

### Animation Duration
```dart
static const int cameraMoveAnimationDuration = 1000;
```
**File:** `lib/config/map_config.dart`  
**Line:** ~28  
**Unit:** Milliseconds  
**Modify:** Change camera animation speed

---

### Map Interaction Booleans
```dart
static const bool rotateGesturesEnabled = false;
static const bool tiltGesturesEnabled = false;
static const bool scrollGesturesEnabled = true;
static const bool zoomGesturesEnabled = true;
```
**File:** `lib/config/map_config.dart`  
**Lines:** ~40-43  
**Modify:** Enable/disable gestures

---

### Location Settings
```dart
static const double locationUpdateDistance = 10.0;
static const int locationTimeoutSeconds = 10;
```
**File:** `lib/config/map_config.dart`  
**Lines:** ~80-81  
**Modify:** Change location behavior

---

### Default Location
```dart
static const LatLng defaultLocation = LatLng(24.8607, 67.0011);
static const String defaultLocationName = "Karachi";
```
**File:** `lib/config/map_config.dart`  
**Lines:** ~95-96  
**Modify:** Change fallback location

---

### getCameraPosition()
```dart
static CameraPosition getCameraPosition({
  required LatLng target,
  double? zoom,
  double? tilt,
  double? bearing,
})
```
**File:** `lib/config/map_config.dart`  
**Line:** ~105  
**Purpose:** Create camera position  
**Usage:**
```dart
final camera = MapConfig.getCameraPosition(
  target: LatLng(24.7830, 67.0494),
  zoom: 15.0,
);
```

---

### moveTo()
```dart
static CameraUpdate moveTo(LatLng target, {double? zoom})
```
**File:** `lib/config/map_config.dart`  
**Line:** ~120  
**Purpose:** Create camera update  
**Usage:**
```dart
controller.animateCamera(MapConfig.moveTo(location));
```

---

### animateCamera()
```dart
static Future<void> animateCamera(
  GoogleMapController controller,
  LatLng target,
  {double? zoom}
)
```
**File:** `lib/config/map_config.dart`  
**Line:** ~130  
**Purpose:** Helper for camera animation  
**Usage:**
```dart
await MapConfig.animateCamera(controller, location, zoom: 16.0);
```

---

## QUICK LOOKUP TABLE

### "I want to..."

| Goal | Function | File |
|------|----------|------|
| Get user location | `getCurrentLocation()` | location_service.dart |
| Request GPS permission | `requestLocationPermission()` | location_service.dart |
| Add new event | `addEvent()` | event_storage_service.dart |
| Get all events | `getAllEvents()` | event_storage_service.dart |
| Cluster events | `groupEventsByLocation()` | event_storage_service.dart |
| Create markers | `_loadEventMarkers()` | map_screen.dart |
| Show event list | `_showEventListBottomSheet()` | map_screen.dart |
| Change map colors | Edit `cleanMinimalStyle` | map_styles.dart |
| Change zoom levels | Edit zoom constants | map_config.dart |
| Open event form | `_navigateToAddEvent()` | map_screen.dart |
| Recenter map | `_onRecenterPressed()` | map_screen.dart |

---

## CUSTOMIZATION QUICK REFERENCE

### Change Clustering Radius
**File:** `lib/services/event_storage_service.dart`  
**Line:** ~62  
**Change:** `clusterRadiusMeters: 50.0` parameter

### Change Marker Colors
**File:** `lib/screens/map_screen.dart`  
**Line:** ~480  
**Change:** `Colors.red` and `Colors.deepOrange`

### Change Map Style
**File:** `lib/config/map_styles.dart`  
**Line:** ~252  
**Change:** `defaultStyle` getter return value

### Change Default Zoom
**File:** `lib/config/map_config.dart`  
**Line:** ~16  
**Change:** `defaultZoom` constant

### Change Animation Speed
**File:** `lib/config/map_config.dart`  
**Line:** ~28  
**Change:** `cameraMoveAnimationDuration` constant

---

## ERROR CODES & MEANINGS

### "MissingPluginException"
**Cause:** Flutter plugins not loaded  
**Fix:** `flutter clean && flutter pub get && pod install`

### "PlatformException: Location services disabled"
**Cause:** GPS turned off  
**Fix:** Ask user to enable location

### "PermissionDeniedException"
**Cause:** User denied permission  
**Fix:** Show dialog, open settings

### "TimeoutException"
**Cause:** Location took too long  
**Fix:** Increase timeout or use default location

### Marker not appearing
**Cause:** Bitmap creation failed or position invalid  
**Fix:** Check console for errors, verify LatLng

---

**END OF FUNCTION REFERENCE**