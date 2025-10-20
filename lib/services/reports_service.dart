import 'package:myfirst_app/models/report_model.dart';

class ReportsService {
  static final ReportsService _instance = ReportsService._internal();
  factory ReportsService() => _instance;
  ReportsService._internal();

  // Mock reports data
  final List<HazardReport> _reports = [
    HazardReport(
      id: 'report_001',
      title: 'Large Pothole on Main Street',
      description: 'There is a very large pothole near the intersection of Main Street and Oak Avenue. It\'s causing damage to vehicles and creating a safety hazard.',
      hazardType: HazardType.pothole,
      status: ReportStatus.pending,
      priority: ReportPriority.high,
      reporterId: '1',
      reporterName: 'John Doe',
      reporterPhone: '+233501234567',
      latitude: 5.6037,
      longitude: -0.1870,
      locationName: 'Main Street & Oak Avenue, Accra',
      photoUrls: ['https://example.com/pothole1.jpg', 'https://example.com/pothole2.jpg'],
      reportedAt: DateTime.now().subtract(const Duration(hours: 2)),
      updatedAt: DateTime.now().subtract(const Duration(hours: 2)),
      adminComments: [],
    ),
    HazardReport(
      id: 'report_002',
      title: 'Traffic Light Malfunction',
      description: 'The traffic light at the busy intersection is not working properly. It\'s stuck on red in all directions, causing major traffic congestion.',
      hazardType: HazardType.brokenTrafficLight,
      status: ReportStatus.inReview,
      priority: ReportPriority.critical,
      reporterId: '2',
      reporterName: 'Jane Smith',
      reporterPhone: '+233507654321',
      latitude: 5.6143,
      longitude: -0.2058,
      locationName: 'Ring Road Central, Accra',
      photoUrls: ['https://example.com/traffic_light.jpg'],
      reportedAt: DateTime.now().subtract(const Duration(hours: 6)),
      updatedAt: DateTime.now().subtract(const Duration(hours: 1)),
      assignedOfficerId: '3',
      assignedOfficerName: 'Mike Johnson',
      adminComments: [
        AdminComment(
          id: 'comment_001',
          adminId: '5',
          adminName: 'David Brown',
          comment: 'Assigned to Officer Johnson for immediate attention. This is a critical safety issue.',
          createdAt: DateTime.now().subtract(const Duration(hours: 1)),
        ),
      ],
    ),
    HazardReport(
      id: 'report_003',
      title: 'Road Debris After Storm',
      description: 'Large tree branches and debris scattered across the highway after last night\'s storm. Multiple lanes are partially blocked.',
      hazardType: HazardType.debris,
      status: ReportStatus.resolved,
      priority: ReportPriority.high,
      reporterId: '4',
      reporterName: 'Sarah Wilson',
      reporterPhone: '+233502468135',
      latitude: 5.6500,
      longitude: -0.1670,
      locationName: 'N1 Highway, Tema Junction',
      photoUrls: ['https://example.com/debris1.jpg', 'https://example.com/debris2.jpg'],
      reportedAt: DateTime.now().subtract(const Duration(days: 1)),
      updatedAt: DateTime.now().subtract(const Duration(hours: 3)),
      assignedOfficerId: '7',
      assignedOfficerName: 'Robert Miller',
      adminComments: [
        AdminComment(
          id: 'comment_002',
          adminId: '5',
          adminName: 'David Brown',
          comment: 'Debris removal team has been dispatched to the location.',
          createdAt: DateTime.now().subtract(const Duration(hours: 8)),
        ),
        AdminComment(
          id: 'comment_003',
          adminId: '7',
          adminName: 'Robert Miller',
          comment: 'Debris cleared successfully. Road is now safe for normal traffic.',
          createdAt: DateTime.now().subtract(const Duration(hours: 3)),
        ),
      ],
      resolutionNotes: 'Debris removal completed by highway maintenance team. Road inspected and cleared for normal traffic flow.',
      resolvedAt: DateTime.now().subtract(const Duration(hours: 3)),
    ),
    HazardReport(
      id: 'report_004',
      title: 'Flooding on Spintex Road',
      description: 'Heavy flooding on Spintex Road near the mall. Water level is about 2 feet deep, making it dangerous for small vehicles.',
      hazardType: HazardType.flooding,
      status: ReportStatus.inReview,
      priority: ReportPriority.high,
      reporterId: '6',
      reporterName: 'Lisa Davis',
      reporterPhone: '+233503691472',
      latitude: 5.6108,
      longitude: -0.1673,
      locationName: 'Spintex Road, near Junction Mall',
      photoUrls: ['https://example.com/flooding.jpg'],
      reportedAt: DateTime.now().subtract(const Duration(hours: 4)),
      updatedAt: DateTime.now().subtract(const Duration(minutes: 30)),
      assignedOfficerId: '3',
      assignedOfficerName: 'Mike Johnson',
      adminComments: [
        AdminComment(
          id: 'comment_004',
          adminId: '5',
          adminName: 'David Brown',
          comment: 'Drainage team has been notified. Setting up traffic diversions.',
          createdAt: DateTime.now().subtract(const Duration(minutes: 30)),
        ),
      ],
    ),
    HazardReport(
      id: 'report_005',
      title: 'Construction Work Blocking Lane',
      description: 'Unscheduled construction work is blocking the left lane without proper signage or traffic control.',
      hazardType: HazardType.construction,
      status: ReportStatus.pending,
      priority: ReportPriority.medium,
      reporterId: '8',
      reporterName: 'Emily Garcia',
      reporterPhone: '+233504173658',
      latitude: 5.5965,
      longitude: -0.1848,
      locationName: 'Liberation Road, near 37 Military Hospital',
      photoUrls: ['https://example.com/construction.jpg'],
      reportedAt: DateTime.now().subtract(const Duration(minutes: 45)),
      updatedAt: DateTime.now().subtract(const Duration(minutes: 45)),
      adminComments: [],
    ),
    HazardReport(
      id: 'report_006',
      title: 'Minor Vehicle Breakdown',
      description: 'A broken-down vehicle is partially blocking the shoulder lane. Driver is waiting for assistance.',
      hazardType: HazardType.roadblock,
      status: ReportStatus.dismissed,
      priority: ReportPriority.low,
      reporterId: '1',
      reporterName: 'John Doe',
      reporterPhone: '+233501234567',
      latitude: 5.6200,
      longitude: -0.1950,
      locationName: 'Achimota Forest Road',
      photoUrls: [],
      reportedAt: DateTime.now().subtract(const Duration(hours: 8)),
      updatedAt: DateTime.now().subtract(const Duration(hours: 6)),
      adminComments: [
        AdminComment(
          id: 'comment_005',
          adminId: '5',
          adminName: 'David Brown',
          comment: 'Vehicle has been towed away. No further action required.',
          createdAt: DateTime.now().subtract(const Duration(hours: 6)),
        ),
      ],
      resolutionNotes: 'Vehicle breakdown resolved by private towing service. No traffic impact.',
      resolvedAt: DateTime.now().subtract(const Duration(hours: 6)),
    ),
  ];

  // Get all reports
  Future<List<HazardReport>> getAllReports() async {
    await Future.delayed(const Duration(milliseconds: 500));
    return List.from(_reports);
  }

  // Get reports by status
  Future<List<HazardReport>> getReportsByStatus(ReportStatus status) async {
    await Future.delayed(const Duration(milliseconds: 300));
    return _reports.where((report) => report.status == status).toList();
  }

  // Get reports by priority
  Future<List<HazardReport>> getReportsByPriority(ReportPriority priority) async {
    await Future.delayed(const Duration(milliseconds: 300));
    return _reports.where((report) => report.priority == priority).toList();
  }

  // Search reports
  Future<List<HazardReport>> searchReports(String query) async {
    await Future.delayed(const Duration(milliseconds: 200));
    if (query.isEmpty) return List.from(_reports);
    
    final lowercaseQuery = query.toLowerCase();
    return _reports.where((report) {
      return report.title.toLowerCase().contains(lowercaseQuery) ||
             report.description.toLowerCase().contains(lowercaseQuery) ||
             report.locationName.toLowerCase().contains(lowercaseQuery) ||
             report.reporterName.toLowerCase().contains(lowercaseQuery);
    }).toList();
  }

  // Get report by ID
  Future<HazardReport?> getReportById(String id) async {
    await Future.delayed(const Duration(milliseconds: 200));
    try {
      return _reports.firstWhere((report) => report.id == id);
    } catch (e) {
      return null;
    }
  }

  // Update report status
  Future<bool> updateReportStatus(String reportId, ReportStatus newStatus, {String? resolutionNotes}) async {
    await Future.delayed(const Duration(milliseconds: 600));
    
    final index = _reports.indexWhere((report) => report.id == reportId);
    if (index == -1) {
      throw Exception('Report not found');
    }
    
    final updatedReport = _reports[index].copyWith(
      status: newStatus,
      updatedAt: DateTime.now(),
      resolutionNotes: resolutionNotes,
      resolvedAt: newStatus == ReportStatus.resolved ? DateTime.now() : null,
    );
    
    _reports[index] = updatedReport;
    return true;
  }

  // Assign report to officer
  Future<bool> assignReportToOfficer(String reportId, String officerId, String officerName) async {
    await Future.delayed(const Duration(milliseconds: 400));
    
    final index = _reports.indexWhere((report) => report.id == reportId);
    if (index == -1) {
      throw Exception('Report not found');
    }
    
    final updatedReport = _reports[index].copyWith(
      assignedOfficerId: officerId,
      assignedOfficerName: officerName,
      status: ReportStatus.inReview,
      updatedAt: DateTime.now(),
    );
    
    _reports[index] = updatedReport;
    return true;
  }

  // Add admin comment
  Future<bool> addAdminComment(String reportId, String adminId, String adminName, String comment) async {
    await Future.delayed(const Duration(milliseconds: 300));
    
    final index = _reports.indexWhere((report) => report.id == reportId);
    if (index == -1) {
      throw Exception('Report not found');
    }
    
    final newComment = AdminComment(
      id: 'comment_${DateTime.now().millisecondsSinceEpoch}',
      adminId: adminId,
      adminName: adminName,
      comment: comment,
      createdAt: DateTime.now(),
    );
    
    final updatedComments = List<AdminComment>.from(_reports[index].adminComments);
    updatedComments.add(newComment);
    
    final updatedReport = _reports[index].copyWith(
      adminComments: updatedComments,
      updatedAt: DateTime.now(),
    );
    
    _reports[index] = updatedReport;
    return true;
  }

  // Update report priority
  Future<bool> updateReportPriority(String reportId, ReportPriority newPriority) async {
    await Future.delayed(const Duration(milliseconds: 300));
    
    final index = _reports.indexWhere((report) => report.id == reportId);
    if (index == -1) {
      throw Exception('Report not found');
    }
    
    final updatedReport = _reports[index].copyWith(
      priority: newPriority,
      updatedAt: DateTime.now(),
    );
    
    _reports[index] = updatedReport;
    return true;
  }

  // Get report statistics
  Future<Map<String, int>> getReportStats() async {
    await Future.delayed(const Duration(milliseconds: 300));
    
    final stats = <String, int>{};
    stats['total'] = _reports.length;
    stats['pending'] = _reports.where((r) => r.status == ReportStatus.pending).length;
    stats['inReview'] = _reports.where((r) => r.status == ReportStatus.inReview).length;
    stats['resolved'] = _reports.where((r) => r.status == ReportStatus.resolved).length;
    stats['dismissed'] = _reports.where((r) => r.status == ReportStatus.dismissed).length;
    
    // Priority stats
    stats['critical'] = _reports.where((r) => r.priority == ReportPriority.critical).length;
    stats['high'] = _reports.where((r) => r.priority == ReportPriority.high).length;
    stats['medium'] = _reports.where((r) => r.priority == ReportPriority.medium).length;
    stats['low'] = _reports.where((r) => r.priority == ReportPriority.low).length;
    
    // Recent reports (last 24 hours)
    final dayAgo = DateTime.now().subtract(const Duration(days: 1));
    stats['recent'] = _reports.where((r) => r.reportedAt.isAfter(dayAgo)).length;
    
    return stats;
  }

  // Generate unique ID for new reports
  String generateReportId() {
    final timestamp = DateTime.now().millisecondsSinceEpoch;
    return 'report_$timestamp';
  }
}
