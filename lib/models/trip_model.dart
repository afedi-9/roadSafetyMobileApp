class Trip {
  final String id;
  final String? destination;
  final DateTime? startTime;
  final DateTime? endTime;
  final Duration? duration;
  final double? distance; // in kilometers
  final double? averageSpeed; // in km/h
  final double? fatigueLevel; // 0-10 scale
  final String? notes;
  final List<Map<String, dynamic>>? routePoints;
  final List<Map<String, dynamic>>? fatigueEvents;

  Trip({
    required this.id,
    this.destination,
    this.startTime,
    this.endTime,
    this.duration,
    this.distance,
    this.averageSpeed,
    this.fatigueLevel,
    this.notes,
    this.routePoints,
    this.fatigueEvents,
  });

  // Convert a Trip to a Map
  Map<String, dynamic> toMap() {
    return {
      'id': id,
      'destination': destination,
      'startTime': startTime?.toIso8601String(),
      'endTime': endTime?.toIso8601String(),
      'duration': duration?.inMilliseconds,
      'distance': distance,
      'averageSpeed': averageSpeed,
      'fatigueLevel': fatigueLevel,
      'notes': notes,
      'routePoints': routePoints,
      'fatigueEvents': fatigueEvents,
    };
  }

  // Create a Trip from a Map
  factory Trip.fromMap(Map<String, dynamic> map) {
    return Trip(
      id: map['id'] ?? '',
      destination: map['destination'],
      startTime: map['startTime'] != null ? DateTime.parse(map['startTime']) : null,
      endTime: map['endTime'] != null ? DateTime.parse(map['endTime']) : null,
      duration: map['duration'] != null ? Duration(milliseconds: map['duration']) : null,
      distance: map['distance']?.toDouble(),
      averageSpeed: map['averageSpeed']?.toDouble(),
      fatigueLevel: map['fatigueLevel']?.toDouble(),
      notes: map['notes'],
      routePoints: map['routePoints'] != null ? List<Map<String, dynamic>>.from(map['routePoints']) : null,
      fatigueEvents: map['fatigueEvents'] != null ? List<Map<String, dynamic>>.from(map['fatigueEvents']) : null,
    );
  }
}
