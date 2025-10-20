enum ReportStatus { pending, inReview, resolved, dismissed }
enum ReportPriority { low, medium, high, critical }
enum HazardType { 
  pothole, 
  roadblock, 
  accident, 
  flooding, 
  construction, 
  brokenTrafficLight, 
  debris, 
  other 
}

class HazardReport {
  final String id;
  final String title;
  final String description;
  final HazardType hazardType;
  final ReportStatus status;
  final ReportPriority priority;
  final String reporterId;
  final String reporterName;
  final String reporterPhone;
  final double latitude;
  final double longitude;
  final String locationName;
  final List<String> photoUrls;
  final DateTime reportedAt;
  final DateTime updatedAt;
  final String? assignedOfficerId;
  final String? assignedOfficerName;
  final List<AdminComment> adminComments;
  final String? resolutionNotes;
  final DateTime? resolvedAt;

  HazardReport({
    required this.id,
    required this.title,
    required this.description,
    required this.hazardType,
    required this.status,
    required this.priority,
    required this.reporterId,
    required this.reporterName,
    required this.reporterPhone,
    required this.latitude,
    required this.longitude,
    required this.locationName,
    required this.photoUrls,
    required this.reportedAt,
    required this.updatedAt,
    this.assignedOfficerId,
    this.assignedOfficerName,
    required this.adminComments,
    this.resolutionNotes,
    this.resolvedAt,
  });

  factory HazardReport.fromJson(Map<String, dynamic> json) {
    return HazardReport(
      id: json['id'],
      title: json['title'],
      description: json['description'],
      hazardType: _hazardTypeFromString(json['hazard_type']),
      status: _reportStatusFromString(json['status']),
      priority: _reportPriorityFromString(json['priority']),
      reporterId: json['reporter_id'],
      reporterName: json['reporter_name'],
      reporterPhone: json['reporter_phone'],
      latitude: json['latitude'].toDouble(),
      longitude: json['longitude'].toDouble(),
      locationName: json['location_name'],
      photoUrls: List<String>.from(json['photo_urls'] ?? []),
      reportedAt: DateTime.parse(json['reported_at']),
      updatedAt: DateTime.parse(json['updated_at']),
      assignedOfficerId: json['assigned_officer_id'],
      assignedOfficerName: json['assigned_officer_name'],
      adminComments: (json['admin_comments'] as List<dynamic>?)
          ?.map((comment) => AdminComment.fromJson(comment))
          .toList() ?? [],
      resolutionNotes: json['resolution_notes'],
      resolvedAt: json['resolved_at'] != null ? DateTime.parse(json['resolved_at']) : null,
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'title': title,
      'description': description,
      'hazard_type': _hazardTypeToString(hazardType),
      'status': _reportStatusToString(status),
      'priority': _reportPriorityToString(priority),
      'reporter_id': reporterId,
      'reporter_name': reporterName,
      'reporter_phone': reporterPhone,
      'latitude': latitude,
      'longitude': longitude,
      'location_name': locationName,
      'photo_urls': photoUrls,
      'reported_at': reportedAt.toIso8601String(),
      'updated_at': updatedAt.toIso8601String(),
      'assigned_officer_id': assignedOfficerId,
      'assigned_officer_name': assignedOfficerName,
      'admin_comments': adminComments.map((comment) => comment.toJson()).toList(),
      'resolution_notes': resolutionNotes,
      'resolved_at': resolvedAt?.toIso8601String(),
    };
  }

  HazardReport copyWith({
    String? id,
    String? title,
    String? description,
    HazardType? hazardType,
    ReportStatus? status,
    ReportPriority? priority,
    String? reporterId,
    String? reporterName,
    String? reporterPhone,
    double? latitude,
    double? longitude,
    String? locationName,
    List<String>? photoUrls,
    DateTime? reportedAt,
    DateTime? updatedAt,
    String? assignedOfficerId,
    String? assignedOfficerName,
    List<AdminComment>? adminComments,
    String? resolutionNotes,
    DateTime? resolvedAt,
  }) {
    return HazardReport(
      id: id ?? this.id,
      title: title ?? this.title,
      description: description ?? this.description,
      hazardType: hazardType ?? this.hazardType,
      status: status ?? this.status,
      priority: priority ?? this.priority,
      reporterId: reporterId ?? this.reporterId,
      reporterName: reporterName ?? this.reporterName,
      reporterPhone: reporterPhone ?? this.reporterPhone,
      latitude: latitude ?? this.latitude,
      longitude: longitude ?? this.longitude,
      locationName: locationName ?? this.locationName,
      photoUrls: photoUrls ?? this.photoUrls,
      reportedAt: reportedAt ?? this.reportedAt,
      updatedAt: updatedAt ?? this.updatedAt,
      assignedOfficerId: assignedOfficerId ?? this.assignedOfficerId,
      assignedOfficerName: assignedOfficerName ?? this.assignedOfficerName,
      adminComments: adminComments ?? this.adminComments,
      resolutionNotes: resolutionNotes ?? this.resolutionNotes,
      resolvedAt: resolvedAt ?? this.resolvedAt,
    );
  }

  static HazardType _hazardTypeFromString(String type) {
    switch (type) {
      case 'pothole':
        return HazardType.pothole;
      case 'roadblock':
        return HazardType.roadblock;
      case 'accident':
        return HazardType.accident;
      case 'flooding':
        return HazardType.flooding;
      case 'construction':
        return HazardType.construction;
      case 'brokenTrafficLight':
        return HazardType.brokenTrafficLight;
      case 'debris':
        return HazardType.debris;
      case 'other':
      default:
        return HazardType.other;
    }
  }

  static String _hazardTypeToString(HazardType type) {
    return type.toString().split('.').last;
  }

  static ReportStatus _reportStatusFromString(String status) {
    switch (status) {
      case 'inReview':
        return ReportStatus.inReview;
      case 'resolved':
        return ReportStatus.resolved;
      case 'dismissed':
        return ReportStatus.dismissed;
      case 'pending':
      default:
        return ReportStatus.pending;
    }
  }

  static String _reportStatusToString(ReportStatus status) {
    return status.toString().split('.').last;
  }

  static ReportPriority _reportPriorityFromString(String priority) {
    switch (priority) {
      case 'medium':
        return ReportPriority.medium;
      case 'high':
        return ReportPriority.high;
      case 'critical':
        return ReportPriority.critical;
      case 'low':
      default:
        return ReportPriority.low;
    }
  }

  static String _reportPriorityToString(ReportPriority priority) {
    return priority.toString().split('.').last;
  }
}

class AdminComment {
  final String id;
  final String adminId;
  final String adminName;
  final String comment;
  final DateTime createdAt;

  AdminComment({
    required this.id,
    required this.adminId,
    required this.adminName,
    required this.comment,
    required this.createdAt,
  });

  factory AdminComment.fromJson(Map<String, dynamic> json) {
    return AdminComment(
      id: json['id'],
      adminId: json['admin_id'],
      adminName: json['admin_name'],
      comment: json['comment'],
      createdAt: DateTime.parse(json['created_at']),
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'admin_id': adminId,
      'admin_name': adminName,
      'comment': comment,
      'created_at': createdAt.toIso8601String(),
    };
  }
}
