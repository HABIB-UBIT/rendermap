import 'dart:async';
import 'dart:ui' as ui;
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:google_maps_flutter/google_maps_flutter.dart';
import 'package:geolocator/geolocator.dart';
import '../services/location_service.dart';
import '../services/event_storage_service.dart';
import '../config/map_styles.dart';
import '../config/map_config.dart';
import '../models/event_model.dart';
import 'add_event_screen.dart';

/// Main Map Screen
/// 
/// This is the primary screen showing the interactive map
/// with user's current location
class MapScreen extends StatefulWidget {
  const MapScreen({super.key});

  @override
  State<MapScreen> createState() => _MapScreenState();
}

class _MapScreenState extends State<MapScreen> with TickerProviderStateMixin {
  // ============================================
  // STATE VARIABLES
  // ============================================
  
  final Completer<GoogleMapController> _mapController = Completer();
  final LocationService _locationService = LocationService();
  final EventStorageService _eventStorage = EventStorageService();
  
  Position? _currentPosition;
  bool _isLoading = true;
  bool _hasLocationPermission = false;
  String? _errorMessage;
  
  // Event markers
  Set<Marker> _markers = {};
  
  // Animation controllers for smooth UI effects
  late AnimationController _pulseController;
  // ignore: unused_field
  late Animation<double> _pulseAnimation;

  // ============================================
  // LIFECYCLE METHODS
  // ============================================

  @override
  void initState() {
    super.initState();
    _initializePulseAnimation();
    _initializeMap();
  }

  @override
  void dispose() {
    _pulseController.dispose();
    super.dispose();
  }

  // ============================================
  // INITIALIZATION METHODS
  // ============================================

  /// Initialize pulse animation for user location marker
  void _initializePulseAnimation() {
    _pulseController = AnimationController(
      duration: Duration(
        milliseconds: MapConfig.userLocationPulseDuration,
      ),
      vsync: this,
    )..repeat(reverse: true);

    _pulseAnimation = Tween<double>(begin: 0.8, end: 1.2).animate(
      CurvedAnimation(parent: _pulseController, curve: Curves.easeInOut),
    );
  }

  /// Initialize map and get user location
  Future<void> _initializeMap() async {
    try {
      // Request location permission
      _hasLocationPermission = await _locationService.requestLocationPermission();
      
      if (!_hasLocationPermission) {
        setState(() {
          _isLoading = false;
          _errorMessage = 'Location permission denied. Please enable it in settings.';
        });
        return;
      }

      // Get current location
      Position? position = await _locationService.getCurrentLocation();
      
      if (position != null) {
        setState(() {
          _currentPosition = position;
          _isLoading = false;
        });
        
        // Move camera to user location once map is ready
        _moveCameraToUserLocation();
        
        // Load event markers
        await _loadEventMarkers();
      } else {
        setState(() {
          _isLoading = false;
          _errorMessage = 'Unable to get your location. Using default location.';
        });
      }
    } catch (e) {
      setState(() {
        _isLoading = false;
        _errorMessage = 'Error initializing map: $e';
      });
    }
  }

  /// Move camera to user's current location
  Future<void> _moveCameraToUserLocation() async {
    if (_currentPosition == null) return;
    
    final GoogleMapController controller = await _mapController.future;
    
    controller.animateCamera(
      CameraUpdate.newCameraPosition(
        CameraPosition(
          target: LatLng(
            _currentPosition!.latitude,
            _currentPosition!.longitude,
          ),
          zoom: MapConfig.defaultZoom,
        ),
      ),
    );
  }

  // ============================================
  // UI BUILDER METHODS
  // ============================================

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: Stack(
        children: [
          // The map itself
          _buildMap(),
          
          // Top gradient overlay for search bar
          _buildTopGradient(),
          
          // Search bar
          _buildSearchBar(),
          
          // Floating action button to recenter on user
          _buildRecenterButton(),
          
          // Floating action button to add event
          _buildAddEventButton(),
          
          // Loading overlay
          if (_isLoading) _buildLoadingOverlay(),
          
          // Error message
          if (_errorMessage != null && !_isLoading) _buildErrorMessage(),
        ],
      ),
    );
  }

  /// Build the Google Map widget
  Widget _buildMap() {
    // Initial camera position (will be updated when location is obtained)
    final CameraPosition initialPosition = CameraPosition(
      target: _currentPosition != null
          ? LatLng(_currentPosition!.latitude, _currentPosition!.longitude)
          : MapConfig.defaultLocation,
      zoom: MapConfig.defaultZoom,
    );

    return GoogleMap(
      mapType: MapType.normal,
      initialCameraPosition: initialPosition,
      onMapCreated: (GoogleMapController controller) {
        if (!_mapController.isCompleted) {
          _mapController.complete(controller);
          // Apply custom style to map
          controller.setMapStyle(MapStyles.defaultStyle);
        }
      },
      
      // Event markers
      markers: _markers,
      
      // User location dot (blue dot)
      myLocationEnabled: _hasLocationPermission,
      
      // Map interaction settings from config
      myLocationButtonEnabled: MapConfig.myLocationButtonEnabled,
      zoomControlsEnabled: MapConfig.zoomControlsEnabled,
      compassEnabled: MapConfig.compassEnabled,
      mapToolbarEnabled: MapConfig.mapToolbarEnabled,
      rotateGesturesEnabled: MapConfig.rotateGesturesEnabled,
      tiltGesturesEnabled: MapConfig.tiltGesturesEnabled,
      scrollGesturesEnabled: MapConfig.scrollGesturesEnabled,
      zoomGesturesEnabled: MapConfig.zoomGesturesEnabled,
      
      // Zoom limits
      minMaxZoomPreference: MinMaxZoomPreference(
        MapConfig.minZoom,
        MapConfig.maxZoom,
      ),
      
      // Buildings and other features
      buildingsEnabled: MapConfig.buildingsEnabled,
      indoorViewEnabled: MapConfig.indoorViewEnabled,
      trafficEnabled: MapConfig.trafficEnabled,
    );
  }

  /// Build top gradient for better readability of search bar
  Widget _buildTopGradient() {
    return Positioned(
      top: 0,
      left: 0,
      right: 0,
      child: Container(
        height: 150,
        decoration: BoxDecoration(
          gradient: LinearGradient(
            begin: Alignment.topCenter,
            end: Alignment.bottomCenter,
            colors: [
              Colors.black.withOpacity(0.3),
              Colors.transparent,
            ],
          ),
        ),
      ),
    );
  }

  /// Build the search bar at the top
  Widget _buildSearchBar() {
    return Positioned(
      top: MediaQuery.of(context).padding.top + 16,
      left: 16,
      right: 16,
      child: Container(
        height: 56,
        decoration: BoxDecoration(
          color: Colors.white,
          borderRadius: BorderRadius.circular(28),
          boxShadow: [
            BoxShadow(
              color: Colors.black.withOpacity(0.1),
              blurRadius: 10,
              offset: const Offset(0, 4),
            ),
          ],
        ),
        child: TextField(
          decoration: InputDecoration(
            hintText: 'Search events...',
            hintStyle: TextStyle(
              color: Colors.grey[400],
              fontSize: 16,
            ),
            prefixIcon: Icon(
              Icons.search,
              color: Colors.grey[400],
              size: 24,
            ),
            border: InputBorder.none,
            contentPadding: const EdgeInsets.symmetric(
              horizontal: 20,
              vertical: 16,
            ),
          ),
          onTap: () {
            // TODO: Navigate to search screen
            // For now, just show a message
            ScaffoldMessenger.of(context).showSnackBar(
              const SnackBar(
                content: Text('Search functionality coming soon!'),
                duration: Duration(seconds: 2),
              ),
            );
          },
          readOnly: true, // Make read-only until search screen is implemented
        ),
      ),
    );
  }

  /// Build the recenter button (floating action button)
  Widget _buildRecenterButton() {
    return Positioned(
      right: 16,
      bottom: 180, // Moved up to make room for add event button
      child: Container(
        decoration: BoxDecoration(
          color: Colors.white,
          shape: BoxShape.circle,
          boxShadow: [
            BoxShadow(
              color: Colors.black.withOpacity(0.15),
              blurRadius: 10,
              offset: const Offset(0, 4),
            ),
          ],
        ),
        child: Material(
          color: Colors.transparent,
          child: InkWell(
            onTap: _onRecenterPressed,
            customBorder: const CircleBorder(),
            child: Padding(
              padding: const EdgeInsets.all(14),
              child: Icon(
                Icons.my_location,
                color: Theme.of(context).primaryColor,
                size: 26,
              ),
            ),
          ),
        ),
      ),
    );
  }

  /// Build the add event button
  Widget _buildAddEventButton() {
    return Positioned(
      right: 16,
      bottom: 100,
      child: Container(
        decoration: BoxDecoration(
          color: Theme.of(context).primaryColor,
          shape: BoxShape.circle,
          boxShadow: [
            BoxShadow(
              color: Colors.black.withOpacity(0.2),
              blurRadius: 12,
              offset: const Offset(0, 4),
            ),
          ],
        ),
        child: Material(
          color: Colors.transparent,
          child: InkWell(
            onTap: _navigateToAddEvent,
            customBorder: const CircleBorder(),
            child: const Padding(
              padding: EdgeInsets.all(18),
              child: Icon(
                Icons.add,
                color: Colors.white,
                size: 30,
              ),
            ),
          ),
        ),
      ),
    );
  }

  /// Build loading overlay
  Widget _buildLoadingOverlay() {
    return Container(
      color: Colors.white,
      child: Center(
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            CircularProgressIndicator(
              valueColor: AlwaysStoppedAnimation<Color>(
                Theme.of(context).primaryColor,
              ),
            ),
            const SizedBox(height: 16),
            const Text(
              'Loading map...',
              style: TextStyle(
                fontSize: 16,
                fontWeight: FontWeight.w500,
              ),
            ),
          ],
        ),
      ),
    );
  }

  /// Build error message
  Widget _buildErrorMessage() {
    return Positioned(
      bottom: 100,
      left: 16,
      right: 16,
      child: Container(
        padding: const EdgeInsets.all(16),
        decoration: BoxDecoration(
          color: Colors.red[50],
          borderRadius: BorderRadius.circular(12),
          border: Border.all(color: Colors.red[200]!),
        ),
        child: Row(
          children: [
            Icon(Icons.error_outline, color: Colors.red[700]),
            const SizedBox(width: 12),
            Expanded(
              child: Text(
                _errorMessage!,
                style: TextStyle(
                  color: Colors.red[700],
                  fontSize: 14,
                ),
              ),
            ),
            IconButton(
              icon: const Icon(Icons.close),
              onPressed: () {
                setState(() {
                  _errorMessage = null;
                });
              },
              color: Colors.red[700],
              iconSize: 20,
            ),
          ],
        ),
      ),
    );
  }

  // ============================================
  // EVENT MARKER METHODS
  // ============================================

  /// Load all events and create markers
  Future<void> _loadEventMarkers() async {
    final events = _eventStorage.getAllEvents();
    final Set<Marker> markers = {};

    for (final event in events) {
      final marker = await _createEventMarker(event);
      markers.add(marker);
    }

    setState(() {
      _markers = markers;
    });
  }

  /// Create a custom marker for an event
  Future<Marker> _createEventMarker(EventModel event) async {
    // Create custom marker icon
    final BitmapDescriptor icon = await _createCustomMarkerBitmap(
      event.title,
      Colors.red, // You can customize colors per event category later
    );

    return Marker(
      markerId: MarkerId(event.id),
      position: event.location,
      icon: icon,
      infoWindow: InfoWindow(
        title: event.title,
        snippet: event.locationName,
      ),
      onTap: () => _onEventMarkerTapped(event),
    );
  }

  /// Create custom marker bitmap
  /// This creates a circular marker with number badge (like your screenshot)
  Future<BitmapDescriptor> _createCustomMarkerBitmap(
    String label,
    Color color,
  ) async {
    final ui.PictureRecorder pictureRecorder = ui.PictureRecorder();
    final Canvas canvas = Canvas(pictureRecorder);
    const double size = 120.0;

    // Draw outer circle (white background)
    final Paint circlePaint = Paint()
      ..color = Colors.white
      ..style = PaintingStyle.fill;
    canvas.drawCircle(
      const Offset(size / 2, size / 2),
      size / 2,
      circlePaint,
    );

    // Draw inner circle (colored)
    final Paint innerCirclePaint = Paint()
      ..color = color
      ..style = PaintingStyle.fill;
    canvas.drawCircle(
      const Offset(size / 2, size / 2),
      size / 2 - 6,
      innerCirclePaint,
    );

    // Draw shadow
    final Paint shadowPaint = Paint()
      ..color = Colors.black.withOpacity(0.3)
      ..maskFilter = const MaskFilter.blur(BlurStyle.normal, 3);
    canvas.drawCircle(
      const Offset(size / 2, size / 2 + 2),
      size / 2 - 6,
      shadowPaint,
    );

    // For MVP, we'll just show a simple colored circle
    // In future, you can add event count or category icon here

    final img = await pictureRecorder.endRecording().toImage(
          size.toInt(),
          size.toInt(),
        );
    final data = await img.toByteData(format: ui.ImageByteFormat.png);
    
    return BitmapDescriptor.fromBytes(data!.buffer.asUint8List());
  }

  /// Handle event marker tap
  void _onEventMarkerTapped(EventModel event) {
    // For MVP, just show a snackbar
    // In future, open event details bottom sheet
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              event.title,
              style: const TextStyle(
                fontWeight: FontWeight.bold,
                fontSize: 16,
              ),
            ),
            const SizedBox(height: 4),
            Text(event.locationName),
          ],
        ),
        behavior: SnackBarBehavior.floating,
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(10),
        ),
        duration: const Duration(seconds: 3),
        action: SnackBarAction(
          label: 'VIEW',
          textColor: Colors.white,
          onPressed: () {
            // TODO: Open event details screen
          },
        ),
      ),
    );
  }

  /// Navigate to add event screen
  Future<void> _navigateToAddEvent() async {
    final result = await Navigator.push<EventModel>(
      context,
      MaterialPageRoute(
        builder: (context) => const AddEventScreen(),
      ),
    );

    // If event was created, reload markers
    if (result != null) {
      await _loadEventMarkers();
      
      // Animate to the new event location
      final GoogleMapController controller = await _mapController.future;
      controller.animateCamera(
        CameraUpdate.newCameraPosition(
          CameraPosition(
            target: result.location,
            zoom: MapConfig.defaultZoom,
          ),
        ),
      );
    }
  }

  // ============================================
  // EVENT HANDLERS
  // ============================================

  /// Handle recenter button press
  Future<void> _onRecenterPressed() async {
    if (_currentPosition == null) {
      // Try to get location again
      Position? position = await _locationService.getCurrentLocation();
      if (position != null) {
        setState(() {
          _currentPosition = position;
        });
      }
    }
    
    await _moveCameraToUserLocation();
  }
}