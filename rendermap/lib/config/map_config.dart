import 'package:flutter/material.dart';
import 'package:google_maps_flutter/google_maps_flutter.dart';

/// Map Configuration
/// 
/// CUSTOMIZE YOUR MAP BEHAVIOR HERE:
/// All map-related settings in one place for easy modifications
class MapConfig {
  // ============================================
  // ZOOM SETTINGS
  // ============================================
  
  /// Default zoom level when map loads
  /// Values: 0 (world view) to 21 (building level)
  /// Recommended ranges:
  /// - City view: 10-12
  /// - Neighborhood: 13-15
  /// - Street level: 16-18
  static const double defaultZoom = 14.0;
  
  /// Minimum zoom allowed (how far out user can zoom)
  static const double minZoom = 10.0;
  
  /// Maximum zoom allowed (how close user can zoom)
  static const double maxZoom = 18.0;

  // ============================================
  // CAMERA ANIMATION SETTINGS
  // ============================================
  
  /// Duration for camera animations (in milliseconds)
  /// Used when moving to user location or events
  static const int cameraMoveAnimationDuration = 1000;
  
  /// Animation curve for smooth movements
  /// You can try: Curves.easeInOut, Curves.fastOutSlowIn, etc.
  // Note: This is referenced as a string, actual Curve is used in widget

  // ============================================
  // MAP INTERACTION SETTINGS
  // ============================================
  
  /// Enable/disable map rotation
  static const bool rotateGesturesEnabled = false;
  
  /// Enable/disable tilt gestures (3D view)
  static const bool tiltGesturesEnabled = false;
  
  /// Enable/disable scroll (pan) gestures
  static const bool scrollGesturesEnabled = true;
  
  /// Enable/disable zoom gestures
  static const bool zoomGesturesEnabled = true;
  
  /// Enable/disable zoom controls (+ - buttons on map)
  /// Usually better to hide for cleaner UI
  static const bool zoomControlsEnabled = false;
  
  /// Enable compass (shows when map is rotated)
  static const bool compassEnabled = false;
  
  /// Enable "My Location" button
  /// We'll create a custom one, so keep this false
  static const bool myLocationButtonEnabled = false;

  // ============================================
  // MAP UI SETTINGS
  // ============================================
  
  /// Show map toolbar (opens Google Maps app)
  static const bool mapToolbarEnabled = false;
  
  /// Show indoor maps for buildings
  static const bool indoorViewEnabled = false;
  
  /// Show traffic layer
  static const bool trafficEnabled = false;
  
  /// Show buildings in 3D (when tilted)
  static const bool buildingsEnabled = false;

  // ============================================
  // LOCATION MARKER SETTINGS
  // ============================================
  
  /// User location marker size
  static const double userLocationMarkerSize = 60.0;
  
  /// User location marker color
  static const String userLocationMarkerColor = "#FF5252"; // Red
  
  /// Pulse animation duration for user marker (in milliseconds)
  static const int userLocationPulseDuration = 2000;

  // ============================================
  // PERFORMANCE SETTINGS
  // ============================================
  
  /// Lite mode (uses static map image, less memory)
  /// Only use if targeting very low-end devices
  static const bool liteModeEnabled = false;
  
  /// Padding for map bounds (in pixels)
  /// Used when fitting multiple markers on screen
  static const EdgeInsets mapPadding = EdgeInsets.all(50);

  // ============================================
  // LOCATION UPDATE SETTINGS
  // ============================================
  
  /// How often to update user location (in meters)
  /// User location will update after moving this distance
  static const double locationUpdateDistance = 10.0;
  
  /// Timeout for getting initial location (in seconds)
  static const int locationTimeoutSeconds = 10;

  // ============================================
  // DEFAULT LOCATION (FALLBACK)
  // ============================================
  
  /// If we can't get user location, show this location
  /// Update to your city's coordinates
  static const LatLng defaultLocation = LatLng(
    37.7749, // San Francisco latitude
    -122.4194, // San Francisco longitude
  );
  
  /// Fallback location name (for display)
  static const String defaultLocationName = "San Francisco";

  // ============================================
  // HELPER METHODS
  // ============================================
  
  /// Get camera position for a specific location
  static CameraPosition getCameraPosition({
    required LatLng target,
    double? zoom,
    double? tilt,
    double? bearing,
  }) {
    return CameraPosition(
      target: target,
      zoom: zoom ?? defaultZoom,
      tilt: tilt ?? 0,
      bearing: bearing ?? 0,
    );
  }
  
  /// Create camera update to move to location
  static CameraUpdate moveTo(LatLng target, {double? zoom}) {
    return CameraUpdate.newCameraPosition(
      CameraPosition(
        target: target,
        zoom: zoom ?? defaultZoom,
      ),
    );
  }
  
  /// Create animated camera update
  static Future<void> animateCamera(
    GoogleMapController controller,
    LatLng target, {
    double? zoom,
  }) async {
    await controller.animateCamera(
      CameraUpdate.newCameraPosition(
        CameraPosition(
          target: target,
          zoom: zoom ?? defaultZoom,
        ),
      ),
    );
  }
}

/// CUSTOMIZATION EXAMPLES:
/// 
/// Example 1: Make map more zoomed in by default
/// static const double defaultZoom = 16.0;
/// 
/// Example 2: Enable rotation for interactive experience
/// static const bool rotateGesturesEnabled = true;
/// 
/// Example 3: Change user location marker color to blue
/// static const String userLocationMarkerColor = "#2196F3";
/// 
/// Example 4: Update default location to your city
/// static const LatLng defaultLocation = LatLng(40.7128, -74.0060); // NYC
/// static const String defaultLocationName = "New York";
/// 
/// Example 5: Make location updates more frequent
/// static const double locationUpdateDistance = 5.0;