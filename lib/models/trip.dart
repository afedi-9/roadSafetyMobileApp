class Trip {
  final String id;
  final DateTime startTime;
  final DateTime? endTime;
  final List<TripWaypoint> waypoints;
  final double totalDistance; // in kilometers
  final int duration; // in seconds
  final double avgSpeed; // km/h
  final double maxSpeed; // km/h
  final int hazardsEncountered;
  final int safetyScore;
  final String? route;

  Trip({
    required this.id,
    required this.startTime,
    this.endTime,
    required this.waypoints,
    required this.totalDistance,
    required this.duration,
    required this.avgSpeed,
    required this.maxSpeed,
    required this.hazardsEncountered,
    required this.safetyScore,
    this.route,
  });

  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'startTime': startTime.toIso8601String(),
      'endTime': endTime?.toIso8601String(),
      'waypoints': waypoints.map((w) => w.toJson()).toList(),
      'totalDistance': totalDistance,
      'duration': duration,
      'avgSpeed': avgSpeed,
      'maxSpeed': maxSpeed,
      'hazardsEncountered': hazardsEncountered,
      'safetyScore': safetyScore,
      'route': route,
    };
  }

  factory Trip.fromJson(Map<String, dynamic> json) {
    return Trip(
      id: json['id'],
      startTime: DateTime.parse(json['startTime']),
      endTime: json['endTime'] != null ? DateTime.parse(json['endTime']) : null,
      waypoints: (json['waypoints'] as List).map((w) => TripWaypoint.fromJson(w)).toList(),
      totalDistance: json['totalDistance'],
      duration: json['duration'],
      avgSpeed: json['avgSpeed'],
      maxSpeed: json['maxSpeed'],
      hazardsEncountered: json['hazardsEncountered'],
      safetyScore: json['safetyScore'],
      route: json['route'],
    );
  }
}

class TripWaypoint {
  final double latitude;
  final double longitude;
  final double speed; // km/h
  final DateTime timestamp;
  final double? altitude;

  TripWaypoint({
    required this.latitude,
    required this.longitude,
    required this.speed,
    required this.timestamp,
    this.altitude,
  });

  Map<String, dynamic> toJson() {
    return {
      'latitude': latitude,
      'longitude': longitude,
      'speed': speed,
      'timestamp': timestamp.toIso8601String(),
      'altitude': altitude,
    };
  }

  factory TripWaypoint.fromJson(Map<String, dynamic> json) {
    return TripWaypoint(
      latitude: json['latitude'],
      longitude: json['longitude'],
      speed: json['speed'],
      timestamp: DateTime.parse(json['timestamp']),
      altitude: json['altitude'],
    );
  }
}
