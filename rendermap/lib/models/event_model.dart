import 'package:google_maps_flutter/google_maps_flutter.dart';

/// Simple Event Model for MVP
/// 
/// This is a minimal model to prove the concept.
/// In production, you'll expand this with:
/// - Event ID from backend
/// - User ID (creator)
/// - Description
/// - Date/Time
/// - Category
/// - Images
/// - Attendees list
class EventModel {
  final String id;
  final String title;
  final LatLng location;
  final String locationName;
  final DateTime createdAt;

  EventModel({
    required this.id,
    required this.title,
    required this.location,
    required this.locationName,
    DateTime? createdAt,
  }) : createdAt = createdAt ?? DateTime.now();

  /// Convert to JSON (for future backend integration)
  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'title': title,
      'latitude': location.latitude,
      'longitude': location.longitude,
      'locationName': locationName,
      'createdAt': createdAt.toIso8601String(),
    };
  }

  /// Create from JSON (for future backend integration)
  factory EventModel.fromJson(Map<String, dynamic> json) {
    return EventModel(
      id: json['id'],
      title: json['title'],
      location: LatLng(json['latitude'], json['longitude']),
      locationName: json['locationName'],
      createdAt: DateTime.parse(json['createdAt']),
    );
  }
}