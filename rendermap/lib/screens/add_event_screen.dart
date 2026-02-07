import 'package:flutter/material.dart';
import 'package:google_maps_flutter/google_maps_flutter.dart';
import 'package:uuid/uuid.dart';
import '../models/event_model.dart';
import '../services/event_storage_service.dart';
import '../services/location_service.dart';

/// Add Event Screen
/// 
/// Simple form to add a new event:
/// 1. Event title
/// 2. Location (type to search, select from suggestions)
/// 3. Tap done to create marker
class AddEventScreen extends StatefulWidget {
  const AddEventScreen({super.key});

  @override
  State<AddEventScreen> createState() => _AddEventScreenState();
}

class _AddEventScreenState extends State<AddEventScreen> {
  final _formKey = GlobalKey<FormState>();
  final _titleController = TextEditingController();
  final _locationController = TextEditingController();
  final _eventStorage = EventStorageService();
  // ignore: unused_field
  final _locationService = LocationService();

  // Selected location from search
  LatLng? _selectedLocation;
  String? _selectedLocationName;

  // For location search suggestions (MVP: using simple predefined locations)
  List<Map<String, dynamic>> _locationSuggestions = [];
  bool _showSuggestions = false;

  @override
  void dispose() {
    _titleController.dispose();
    _locationController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Add New Event'),
        centerTitle: true,
      ),
      body: Form(
        key: _formKey,
        child: ListView(
          padding: const EdgeInsets.all(16),
          children: [
            // Info card
            _buildInfoCard(),
            const SizedBox(height: 24),

            // Event title field
            _buildTitleField(),
            const SizedBox(height: 20),

            // Location search field
            _buildLocationField(),
            
            // Location suggestions
            if (_showSuggestions && _locationSuggestions.isNotEmpty)
              _buildSuggestionsList(),
            
            const SizedBox(height: 8),

            // Selected location indicator
            if (_selectedLocation != null)
              _buildSelectedLocationCard(),

            const SizedBox(height: 32),

            // Create event button
            _buildCreateButton(),
          ],
        ),
      ),
    );
  }

  Widget _buildInfoCard() {
    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: Colors.blue[50],
        borderRadius: BorderRadius.circular(12),
        border: Border.all(color: Colors.blue[200]!),
      ),
      child: Row(
        children: [
          Icon(Icons.info_outline, color: Colors.blue[700]),
          const SizedBox(width: 12),
          Expanded(
            child: Text(
              'Create an event to help people discover activities in your area!',
              style: TextStyle(
                color: Colors.blue[900],
                fontSize: 14,
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildTitleField() {
    return TextFormField(
      controller: _titleController,
      decoration: InputDecoration(
        labelText: 'Event Title',
        hintText: 'e.g., Morning Yoga Session',
        prefixIcon: const Icon(Icons.event),
        border: OutlineInputBorder(
          borderRadius: BorderRadius.circular(12),
        ),
        filled: true,
        fillColor: Colors.grey[50],
      ),
      validator: (value) {
        if (value == null || value.trim().isEmpty) {
          return 'Please enter an event title';
        }
        if (value.trim().length < 3) {
          return 'Title must be at least 3 characters';
        }
        return null;
      },
      textCapitalization: TextCapitalization.words,
    );
  }

  Widget _buildLocationField() {
    return TextFormField(
      controller: _locationController,
      decoration: InputDecoration(
        labelText: 'Location',
        hintText: 'Search for a place...',
        prefixIcon: const Icon(Icons.location_on),
        suffixIcon: _locationController.text.isNotEmpty
            ? IconButton(
                icon: const Icon(Icons.clear),
                onPressed: () {
                  setState(() {
                    _locationController.clear();
                    _showSuggestions = false;
                    _selectedLocation = null;
                    _selectedLocationName = null;
                  });
                },
              )
            : null,
        border: OutlineInputBorder(
          borderRadius: BorderRadius.circular(12),
        ),
        filled: true,
        fillColor: Colors.grey[50],
      ),
      onChanged: (value) {
        _searchLocation(value);
      },
      validator: (value) {
        if (_selectedLocation == null) {
          return 'Please select a location from suggestions';
        }
        return null;
      },
    );
  }

  Widget _buildSuggestionsList() {
    return Container(
      margin: const EdgeInsets.only(top: 8),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(12),
        border: Border.all(color: Colors.grey[300]!),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withOpacity(0.1),
            blurRadius: 8,
            offset: const Offset(0, 2),
          ),
        ],
      ),
      child: ListView.separated(
        shrinkWrap: true,
        physics: const NeverScrollableScrollPhysics(),
        itemCount: _locationSuggestions.length,
        separatorBuilder: (context, index) => Divider(
          height: 1,
          color: Colors.grey[200],
        ),
        itemBuilder: (context, index) {
          final suggestion = _locationSuggestions[index];
          return ListTile(
            leading: Icon(Icons.location_on, color: Colors.grey[600]),
            title: Text(suggestion['name']),
            subtitle: Text(
              suggestion['address'] ?? '',
              style: TextStyle(
                fontSize: 12,
                color: Colors.grey[600],
              ),
            ),
            onTap: () => _selectLocation(suggestion),
          );
        },
      ),
    );
  }

  Widget _buildSelectedLocationCard() {
    return Container(
      padding: const EdgeInsets.all(12),
      decoration: BoxDecoration(
        color: Colors.green[50],
        borderRadius: BorderRadius.circular(12),
        border: Border.all(color: Colors.green[200]!),
      ),
      child: Row(
        children: [
          Icon(Icons.check_circle, color: Colors.green[700]),
          const SizedBox(width: 12),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  'Selected Location',
                  style: TextStyle(
                    fontSize: 12,
                    color: Colors.green[900],
                    fontWeight: FontWeight.w500,
                  ),
                ),
                const SizedBox(height: 4),
                Text(
                  _selectedLocationName ?? '',
                  style: TextStyle(
                    fontSize: 14,
                    color: Colors.green[900],
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildCreateButton() {
    return SizedBox(
      height: 56,
      child: ElevatedButton(
        onPressed: _createEvent,
        style: ElevatedButton.styleFrom(
          backgroundColor: Theme.of(context).primaryColor,
          foregroundColor: Colors.white,
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(12),
          ),
          elevation: 2,
        ),
        child: const Text(
          'Create Event',
          style: TextStyle(
            fontSize: 16,
            fontWeight: FontWeight.w600,
          ),
        ),
      ),
    );
  }

  void _searchLocation(String query) {
    if (query.isEmpty) {
      setState(() {
        _showSuggestions = false;
        _locationSuggestions = [];
      });
      return;
    }

    setState(() {
      _showSuggestions = true;
      _locationSuggestions = _getSimulatedLocations(query);
    });
  }

  List<Map<String, dynamic>> _getSimulatedLocations(String query) {
    final allLocations = [
      {
        'name': 'Mazar-e-Quaid',
        'address': 'M.A Jinnah Rd, Karachi',
        'lat': 24.8753,
        'lng': 67.0408,
      },
      {
        'name': 'Clifton Beach',
        'address': 'Sea View Road, Karachi',
        'lat': 24.7830,
        'lng': 67.0494,
      },
      {
        'name': 'Frere Hall',
        'address': 'Civil Lines, Karachi',
        'lat': 24.8476,
        'lng': 67.0332,
      },
      {
        'name': 'Dolmen Mall',
        'address': 'Clifton, Karachi',
        'lat': 24.8030,
        'lng': 67.0315,
      },
      {
        'name': 'PAF Museum',
        'address': 'Faisal Cantt, Karachi',
        'lat': 24.8720,
        'lng': 67.0974,
      },
      {
        'name': 'Maritime Museum',
        'address': 'Karsaz Road, Karachi',
        'lat': 24.8868,
        'lng': 67.0904,
      },
      {
        'name': 'Port Grand',
        'address': 'M.T. Khan Road, Karachi',
        'lat': 24.8485,
        'lng': 66.9973,
      },
      {
        'name': 'National Stadium',
        'address': 'Stadium Rd, Karachi',
        'lat': 24.8943,
        'lng': 67.0792,
      },
    ];

    return allLocations.where((loc) {
      // FIX: Cast dynamic values to String before calling .toLowerCase()
      final name = loc['name'] as String;
      final address = loc['address'] as String;
      final lowercaseQuery = query.toLowerCase();

      return name.toLowerCase().contains(lowercaseQuery) ||
             address.toLowerCase().contains(lowercaseQuery);
    }).toList();
  }

  void _selectLocation(Map<String, dynamic> location) {
    setState(() {
      _selectedLocation = LatLng(location['lat'] as double, location['lng'] as double);
      _selectedLocationName = '${location['name']}, ${location['address']}';
      _locationController.text = location['name'] as String;
      _showSuggestions = false;
    });
  }

  void _createEvent() {
    if (!_formKey.currentState!.validate()) {
      return;
    }

    final event = EventModel(
      id: const Uuid().v4(),
      title: _titleController.text.trim(),
      location: _selectedLocation!,
      locationName: _selectedLocationName!,
    );

    _eventStorage.addEvent(event);

    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Row(
          children: [
            const Icon(Icons.check_circle, color: Colors.white),
            const SizedBox(width: 12),
            Expanded(
              child: Text(
                'Event "${event.title}" created successfully!',
                style: const TextStyle(fontWeight: FontWeight.w500),
              ),
            ),
          ],
        ),
        backgroundColor: Colors.green,
        behavior: SnackBarBehavior.floating,
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(10),
        ),
        duration: const Duration(seconds: 3),
      ),
    );

    Navigator.pop(context, event);
  }
}