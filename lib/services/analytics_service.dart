import 'package:myfirst_app/services/user_service.dart';
import 'package:myfirst_app/services/reports_service.dart';
import 'package:myfirst_app/models/user_model.dart';
import 'package:myfirst_app/models/report_model.dart';

class AnalyticsData {
  final String label;
  final double value;
  final DateTime? date;
  final String? category;

  AnalyticsData({
    required this.label,
    required this.value,
    this.date,
    this.category,
  });
}

class AnalyticsService {
  static final AnalyticsService _instance = AnalyticsService._internal();
  factory AnalyticsService() => _instance;
  AnalyticsService._internal();

  final UserService _userService = UserService();
  final ReportsService _reportsService = ReportsService();

  // Get overview metrics
  Future<Map<String, dynamic>> getOverviewMetrics() async {
    await Future.delayed(const Duration(milliseconds: 500));
    
    final users = await _userService.getAllUsers();
    final reports = await _reportsService.getAllReports();
    
    // Calculate metrics
    final totalUsers = users.length;
    final totalReports = reports.length;
    final pendingReports = reports.where((r) => r.status == ReportStatus.pending).length;
    final resolvedReports = reports.where((r) => r.status == ReportStatus.resolved).length;
    final criticalReports = reports.where((r) => r.priority == ReportPriority.critical).length;
    
    // Calculate average resolution time (in hours)
    final resolvedWithTime = reports.where((r) => r.resolvedAt != null).toList();
    double avgResolutionTime = 0;
    if (resolvedWithTime.isNotEmpty) {
      final totalHours = resolvedWithTime.fold<double>(0, (sum, report) {
        return sum + report.resolvedAt!.difference(report.reportedAt).inHours;
      });
      avgResolutionTime = totalHours / resolvedWithTime.length;
    }
    
    // Recent activity (last 7 days)
    final weekAgo = DateTime.now().subtract(const Duration(days: 7));
    final recentUsers = users.where((u) => u.createdAt.isAfter(weekAgo)).length;
    final recentReports = reports.where((r) => r.reportedAt.isAfter(weekAgo)).length;
    
    return {
      'totalUsers': totalUsers,
      'totalReports': totalReports,
      'pendingReports': pendingReports,
      'resolvedReports': resolvedReports,
      'criticalReports': criticalReports,
      'avgResolutionTime': avgResolutionTime,
      'recentUsers': recentUsers,
      'recentReports': recentReports,
      'resolutionRate': totalReports > 0 ? (resolvedReports / totalReports * 100) : 0,
    };
  }

  // Get user analytics
  Future<Map<String, dynamic>> getUserAnalytics() async {
    await Future.delayed(const Duration(milliseconds: 400));
    
    final users = await _userService.getAllUsers();
    
    // User type breakdown
    final drivers = users.where((u) => u.userType == UserType.driver).length;
    final officers = users.where((u) => u.userType == UserType.officer).length;
    final admins = users.where((u) => u.userType == UserType.admin).length;
    
    // User growth over last 30 days
    final now = DateTime.now();
    final growthData = <AnalyticsData>[];
    
    for (int i = 29; i >= 0; i--) {
      final date = now.subtract(Duration(days: i));
      final usersOnDate = users.where((u) => 
        u.createdAt.isBefore(date.add(const Duration(days: 1))) &&
        u.createdAt.isAfter(date.subtract(const Duration(days: 1)))
      ).length;
      
      growthData.add(AnalyticsData(
        label: '${date.day}/${date.month}',
        value: usersOnDate.toDouble(),
        date: date,
      ));
    }
    
    // Most active users (mock data based on report submissions)
    final reports = await _reportsService.getAllReports();
    final userReportCounts = <String, int>{};
    
    for (final report in reports) {
      userReportCounts[report.reporterName] = 
          (userReportCounts[report.reporterName] ?? 0) + 1;
    }
    
    final topUsers = userReportCounts.entries
        .map((e) => AnalyticsData(label: e.key, value: e.value.toDouble()))
        .toList()
      ..sort((a, b) => b.value.compareTo(a.value));
    
    return {
      'userTypeBreakdown': [
        AnalyticsData(label: 'Drivers', value: drivers.toDouble(), category: 'driver'),
        AnalyticsData(label: 'Officers', value: officers.toDouble(), category: 'officer'),
        AnalyticsData(label: 'Admins', value: admins.toDouble(), category: 'admin'),
      ],
      'userGrowth': growthData,
      'topUsers': topUsers.take(5).toList(),
      'totalUsers': users.length,
    };
  }

  // Get reports analytics
  Future<Map<String, dynamic>> getReportsAnalytics() async {
    await Future.delayed(const Duration(milliseconds: 400));
    
    final reports = await _reportsService.getAllReports();
    
    // Status distribution
    final statusData = [
      AnalyticsData(
        label: 'Pending', 
        value: reports.where((r) => r.status == ReportStatus.pending).length.toDouble(),
        category: 'pending'
      ),
      AnalyticsData(
        label: 'In Review', 
        value: reports.where((r) => r.status == ReportStatus.inReview).length.toDouble(),
        category: 'inReview'
      ),
      AnalyticsData(
        label: 'Resolved', 
        value: reports.where((r) => r.status == ReportStatus.resolved).length.toDouble(),
        category: 'resolved'
      ),
      AnalyticsData(
        label: 'Dismissed', 
        value: reports.where((r) => r.status == ReportStatus.dismissed).length.toDouble(),
        category: 'dismissed'
      ),
    ];
    
    // Priority distribution
    final priorityData = [
      AnalyticsData(
        label: 'Critical', 
        value: reports.where((r) => r.priority == ReportPriority.critical).length.toDouble(),
        category: 'critical'
      ),
      AnalyticsData(
        label: 'High', 
        value: reports.where((r) => r.priority == ReportPriority.high).length.toDouble(),
        category: 'high'
      ),
      AnalyticsData(
        label: 'Medium', 
        value: reports.where((r) => r.priority == ReportPriority.medium).length.toDouble(),
        category: 'medium'
      ),
      AnalyticsData(
        label: 'Low', 
        value: reports.where((r) => r.priority == ReportPriority.low).length.toDouble(),
        category: 'low'
      ),
    ];
    
    // Hazard type distribution
    final hazardTypeData = <String, int>{};
    for (final report in reports) {
      final type = report.hazardType.toString().split('.').last;
      hazardTypeData[type] = (hazardTypeData[type] ?? 0) + 1;
    }
    
    final hazardData = hazardTypeData.entries
        .map((e) => AnalyticsData(label: _formatHazardType(e.key), value: e.value.toDouble()))
        .toList()
      ..sort((a, b) => b.value.compareTo(a.value));
    
    // Reports over time (last 30 days)
    final now = DateTime.now();
    final timelineData = <AnalyticsData>[];
    
    for (int i = 29; i >= 0; i--) {
      final date = now.subtract(Duration(days: i));
      final reportsOnDate = reports.where((r) => 
        r.reportedAt.year == date.year &&
        r.reportedAt.month == date.month &&
        r.reportedAt.day == date.day
      ).length;
      
      timelineData.add(AnalyticsData(
        label: '${date.day}/${date.month}',
        value: reportsOnDate.toDouble(),
        date: date,
      ));
    }
    
    // Location hotspots (mock data - group by general area)
    final locationData = <String, int>{};
    for (final report in reports) {
      // Extract general area from location name
      final parts = report.locationName.split(',');
      final area = parts.length > 1 ? parts.last.trim() : report.locationName;
      locationData[area] = (locationData[area] ?? 0) + 1;
    }
    
    final hotspots = locationData.entries
        .map((e) => AnalyticsData(label: e.key, value: e.value.toDouble()))
        .toList()
      ..sort((a, b) => b.value.compareTo(a.value));
    
    return {
      'statusDistribution': statusData,
      'priorityDistribution': priorityData,
      'hazardTypes': hazardData,
      'reportsTimeline': timelineData,
      'locationHotspots': hotspots.take(5).toList(),
      'totalReports': reports.length,
    };
  }

  // Get performance metrics
  Future<Map<String, dynamic>> getPerformanceMetrics() async {
    await Future.delayed(const Duration(milliseconds: 300));
    
    final reports = await _reportsService.getAllReports();
    final users = await _userService.getAllUsers();
    
    // Response time metrics
    final resolvedReports = reports.where((r) => r.resolvedAt != null).toList();
    final responseTimes = resolvedReports.map((r) => 
      r.resolvedAt!.difference(r.reportedAt).inHours.toDouble()
    ).toList();
    
    double avgResponseTime = 0;
    double minResponseTime = 0;
    double maxResponseTime = 0;
    
    if (responseTimes.isNotEmpty) {
      avgResponseTime = responseTimes.reduce((a, b) => a + b) / responseTimes.length;
      minResponseTime = responseTimes.reduce((a, b) => a < b ? a : b);
      maxResponseTime = responseTimes.reduce((a, b) => a > b ? a : b);
    }
    
    // Officer workload
    final officers = users.where((u) => u.userType == UserType.officer).toList();
    final officerWorkload = <AnalyticsData>[];
    
    for (final officer in officers) {
      final assignedReports = reports.where((r) => r.assignedOfficerId == officer.id).length;
      officerWorkload.add(AnalyticsData(
        label: officer.fullName,
        value: assignedReports.toDouble(),
      ));
    }
    
    // System health indicators (mock data)
    final systemHealth = {
      'uptime': 99.8,
      'responseTime': 120, // ms
      'errorRate': 0.2, // %
      'activeUsers': users.length * 0.7, // Assume 70% are active
    };
    
    return {
      'avgResponseTime': avgResponseTime,
      'minResponseTime': minResponseTime,
      'maxResponseTime': maxResponseTime,
      'officerWorkload': officerWorkload,
      'systemHealth': systemHealth,
      'resolutionRate': reports.isNotEmpty ? 
          (resolvedReports.length / reports.length * 100) : 0,
    };
  }

  // Get trend data for a specific metric
  Future<List<AnalyticsData>> getTrendData(String metric, int days) async {
    await Future.delayed(const Duration(milliseconds: 200));
    
    final now = DateTime.now();
    final trendData = <AnalyticsData>[];
    
    for (int i = days - 1; i >= 0; i--) {
      final date = now.subtract(Duration(days: i));
      double value = 0;
      
      switch (metric) {
        case 'users':
          final users = await _userService.getAllUsers();
          value = users.where((u) => u.createdAt.isBefore(date.add(const Duration(days: 1)))).length.toDouble();
          break;
        case 'reports':
          final reports = await _reportsService.getAllReports();
          value = reports.where((r) => r.reportedAt.isBefore(date.add(const Duration(days: 1)))).length.toDouble();
          break;
        default:
          value = (i * 2 + 10).toDouble(); // Mock data
      }
      
      trendData.add(AnalyticsData(
        label: '${date.day}/${date.month}',
        value: value,
        date: date,
      ));
    }
    
    return trendData;
  }

  String _formatHazardType(String type) {
    switch (type) {
      case 'pothole':
        return 'Pothole';
      case 'roadblock':
        return 'Road Block';
      case 'accident':
        return 'Accident';
      case 'flooding':
        return 'Flooding';
      case 'construction':
        return 'Construction';
      case 'brokenTrafficLight':
        return 'Traffic Light';
      case 'debris':
        return 'Debris';
      case 'other':
        return 'Other';
      default:
        return type;
    }
  }
}
