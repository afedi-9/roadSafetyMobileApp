class Driver {
  final String id;
  final String name;
  final String email;
  final String? phoneNumber;
  final String? licenseNumber;
  final String? vehicleNumber;
  final String? profileImageUrl;
  final int totalTrips;
  final double averageRating;
  final int yearsOfExperience;
  final bool isOnline;
  final DateTime? lastActive;
  final String? currentVehicleId;

  Driver({
    required this.id,
    required this.name,
    required this.email,
    this.phoneNumber,
    this.licenseNumber,
    this.vehicleNumber,
    this.profileImageUrl,
    this.totalTrips = 0,
    this.averageRating = 0.0,
    this.yearsOfExperience = 0,
    this.isOnline = false,
    this.lastActive,
    this.currentVehicleId,
  });

  // Convert a Driver to a Map
  Map<String, dynamic> toMap() {
    return {
      'id': id,
      'name': name,
      'email': email,
      'phoneNumber': phoneNumber,
      'licenseNumber': licenseNumber,
      'vehicleNumber': vehicleNumber,
      'profileImageUrl': profileImageUrl,
      'totalTrips': totalTrips,
      'averageRating': averageRating,
      'yearsOfExperience': yearsOfExperience,
      'isOnline': isOnline,
      'lastActive': lastActive?.toIso8601String(),
      'currentVehicleId': currentVehicleId,
    };
  }

  // Create a Driver from a Map
  factory Driver.fromMap(Map<String, dynamic> map) {
    return Driver(
      id: map['id'] ?? '',
      name: map['name'] ?? '',
      email: map['email'] ?? '',
      phoneNumber: map['phoneNumber'],
      licenseNumber: map['licenseNumber'],
      vehicleNumber: map['vehicleNumber'],
      profileImageUrl: map['profileImageUrl'],
      totalTrips: map['totalTrips'] ?? 0,
      averageRating: (map['averageRating'] ?? 0.0).toDouble(),
      yearsOfExperience: map['yearsOfExperience'] ?? 0,
      isOnline: map['isOnline'] ?? false,
      lastActive: map['lastActive'] != null ? DateTime.parse(map['lastActive']) : null,
      currentVehicleId: map['currentVehicleId'],
    );
  }

  // Create a copy of the driver with some updated fields
  Driver copyWith({
    String? id,
    String? name,
    String? email,
    String? phoneNumber,
    String? licenseNumber,
    String? vehicleNumber,
    String? profileImageUrl,
    int? totalTrips,
    double? averageRating,
    int? yearsOfExperience,
    bool? isOnline,
    DateTime? lastActive,
    String? currentVehicleId,
  }) {
    return Driver(
      id: id ?? this.id,
      name: name ?? this.name,
      email: email ?? this.email,
      phoneNumber: phoneNumber ?? this.phoneNumber,
      licenseNumber: licenseNumber ?? this.licenseNumber,
      vehicleNumber: vehicleNumber ?? this.vehicleNumber,
      profileImageUrl: profileImageUrl ?? this.profileImageUrl,
      totalTrips: totalTrips ?? this.totalTrips,
      averageRating: averageRating ?? this.averageRating,
      yearsOfExperience: yearsOfExperience ?? this.yearsOfExperience,
      isOnline: isOnline ?? this.isOnline,
      lastActive: lastActive ?? this.lastActive,
      currentVehicleId: currentVehicleId ?? this.currentVehicleId,
    );
  }
}
