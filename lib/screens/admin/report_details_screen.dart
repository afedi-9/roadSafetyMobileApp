import 'package:flutter/material.dart';
import 'package:myfirst_app/theme/app_theme.dart';
import 'package:myfirst_app/models/report_model.dart';
import 'package:myfirst_app/services/reports_service.dart';
import 'package:myfirst_app/services/user_service.dart';
import 'package:myfirst_app/models/user_model.dart';

class ReportDetailsScreen extends StatefulWidget {
  final HazardReport report;
  
  const ReportDetailsScreen({
    super.key,
    required this.report,
  });

  @override
  _ReportDetailsScreenState createState() => _ReportDetailsScreenState();
}

class _ReportDetailsScreenState extends State<ReportDetailsScreen> {
  final ReportsService _reportsService = ReportsService();
  final UserService _userService = UserService();
  final TextEditingController _commentController = TextEditingController();
  
  late HazardReport _report;
  List<User> _officers = [];
  bool _isLoading = false;

  @override
  void initState() {
    super.initState();
    _report = widget.report;
    _loadOfficers();
  }

  @override
  void dispose() {
    _commentController.dispose();
    super.dispose();
  }

  Future<void> _loadOfficers() async {
    try {
      final officers = await _userService.getUsersByType(UserType.officer);
      setState(() {
        _officers = officers;
      });
    } catch (e) {
      _showErrorSnackBar('Failed to load officers: $e');
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Report Details'),
        actions: [
          PopupMenuButton<String>(
            onSelected: _handleMenuAction,
            itemBuilder: (context) => [
              if (_report.status != ReportStatus.resolved)
                const PopupMenuItem(
                  value: 'resolve',
                  child: Row(
                    children: [
                      Icon(Icons.check_circle, color: Colors.green),
                      SizedBox(width: 8),
                      Text('Mark as Resolved'),
                    ],
                  ),
                ),
              if (_report.status == ReportStatus.pending)
                const PopupMenuItem(
                  value: 'review',
                  child: Row(
                    children: [
                      Icon(Icons.rate_review, color: Colors.blue),
                      SizedBox(width: 8),
                      Text('Start Review'),
                    ],
                  ),
                ),
              const PopupMenuItem(
                value: 'dismiss',
                child: Row(
                  children: [
                    Icon(Icons.cancel, color: Colors.red),
                    SizedBox(width: 8),
                    Text('Dismiss Report'),
                  ],
                ),
              ),
            ],
          ),
        ],
      ),
      body: SingleChildScrollView(
        child: Column(
          children: [
            _buildReportHeader(),
            _buildReportDetails(),
            _buildLocationSection(),
            _buildPhotosSection(),
            _buildAssignmentSection(),
            _buildCommentsSection(),
            _buildActionButtons(),
            const SizedBox(height: 20),
          ],
        ),
      ),
    );
  }

  Widget _buildReportHeader() {
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(20),
      decoration: BoxDecoration(
        gradient: LinearGradient(
          colors: [_getPriorityColor(_report.priority), _getPriorityColor(_report.priority).withOpacity(0.8)],
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
        ),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Expanded(
                child: Text(
                  _report.title,
                  style: const TextStyle(
                    color: Colors.white,
                    fontSize: 20,
                    fontWeight: FontWeight.bold,
                  ),
                ),
              ),
              _buildStatusChip(_report.status),
            ],
          ),
          const SizedBox(height: 12),
          Row(
            children: [
              Icon(Icons.location_on, color: Colors.white.withOpacity(0.9), size: 16),
              const SizedBox(width: 4),
              Expanded(
                child: Text(
                  _report.locationName,
                  style: TextStyle(
                    color: Colors.white.withOpacity(0.9),
                    fontSize: 14,
                  ),
                ),
              ),
            ],
          ),
          const SizedBox(height: 8),
          Row(
            children: [
              Icon(Icons.access_time, color: Colors.white.withOpacity(0.9), size: 16),
              const SizedBox(width: 4),
              Text(
                'Reported ${_formatDateTime(_report.reportedAt)}',
                style: TextStyle(
                  color: Colors.white.withOpacity(0.9),
                  fontSize: 14,
                ),
              ),
              const Spacer(),
              _buildPriorityBadge(_report.priority),
            ],
          ),
        ],
      ),
    );
  }

  Widget _buildReportDetails() {
    return Container(
      margin: const EdgeInsets.all(16),
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(12),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withOpacity(0.05),
            blurRadius: 10,
            offset: const Offset(0, 4),
          ),
        ],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            'Description',
            style: TextStyle(
              fontSize: 16,
              fontWeight: FontWeight.w600,
              color: Colors.grey[800],
            ),
          ),
          const SizedBox(height: 8),
          Text(
            _report.description,
            style: TextStyle(
              fontSize: 14,
              color: Colors.grey[700],
              height: 1.5,
            ),
          ),
          const SizedBox(height: 16),
          
          // Reporter Info
          Text(
            'Reporter Information',
            style: TextStyle(
              fontSize: 16,
              fontWeight: FontWeight.w600,
              color: Colors.grey[800],
            ),
          ),
          const SizedBox(height: 8),
          _buildInfoRow('Name', _report.reporterName, Icons.person),
          _buildInfoRow('Phone', _report.reporterPhone, Icons.phone),
          _buildInfoRow('Report ID', _report.id, Icons.tag),
        ],
      ),
    );
  }

  Widget _buildLocationSection() {
    return Container(
      margin: const EdgeInsets.symmetric(horizontal: 16),
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(12),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withOpacity(0.05),
            blurRadius: 10,
            offset: const Offset(0, 4),
          ),
        ],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            'Location Details',
            style: TextStyle(
              fontSize: 16,
              fontWeight: FontWeight.w600,
              color: Colors.grey[800],
            ),
          ),
          const SizedBox(height: 12),
          Container(
            height: 120,
            decoration: BoxDecoration(
              color: Colors.grey[200],
              borderRadius: BorderRadius.circular(8),
            ),
            child: Center(
              child: Column(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  Icon(Icons.map, size: 32, color: Colors.grey[600]),
                  const SizedBox(height: 8),
                  Text(
                    'Map View',
                    style: TextStyle(color: Colors.grey[600]),
                  ),
                  Text(
                    '${_report.latitude.toStringAsFixed(4)}, ${_report.longitude.toStringAsFixed(4)}',
                    style: TextStyle(fontSize: 12, color: Colors.grey[500]),
                  ),
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildPhotosSection() {
    if (_report.photoUrls.isEmpty) return const SizedBox.shrink();
    
    return Container(
      margin: const EdgeInsets.all(16),
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(12),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withOpacity(0.05),
            blurRadius: 10,
            offset: const Offset(0, 4),
          ),
        ],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            'Photos (${_report.photoUrls.length})',
            style: TextStyle(
              fontSize: 16,
              fontWeight: FontWeight.w600,
              color: Colors.grey[800],
            ),
          ),
          const SizedBox(height: 12),
          SizedBox(
            height: 100,
            child: ListView.builder(
              scrollDirection: Axis.horizontal,
              itemCount: _report.photoUrls.length,
              itemBuilder: (context, index) {
                return Container(
                  width: 100,
                  height: 100,
                  margin: const EdgeInsets.only(right: 8),
                  decoration: BoxDecoration(
                    color: Colors.grey[300],
                    borderRadius: BorderRadius.circular(8),
                  ),
                  child: Center(
                    child: Icon(Icons.image, color: Colors.grey[600]),
                  ),
                );
              },
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildAssignmentSection() {
    return Container(
      margin: const EdgeInsets.symmetric(horizontal: 16),
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(12),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withOpacity(0.05),
            blurRadius: 10,
            offset: const Offset(0, 4),
          ),
        ],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Text(
                'Assignment',
                style: TextStyle(
                  fontSize: 16,
                  fontWeight: FontWeight.w600,
                  color: Colors.grey[800],
                ),
              ),
              if (_report.assignedOfficerId == null)
                TextButton.icon(
                  onPressed: _showAssignOfficerDialog,
                  icon: const Icon(Icons.person_add, size: 16),
                  label: const Text('Assign Officer'),
                ),
            ],
          ),
          const SizedBox(height: 8),
          if (_report.assignedOfficerId != null) ...[
            _buildInfoRow('Assigned Officer', _report.assignedOfficerName!, Icons.local_police),
            TextButton(
              onPressed: _showAssignOfficerDialog,
              child: const Text('Reassign Officer'),
            ),
          ] else ...[
            Text(
              'No officer assigned yet',
              style: TextStyle(
                color: Colors.grey[600],
                fontSize: 14,
              ),
            ),
          ],
        ],
      ),
    );
  }

  Widget _buildCommentsSection() {
    return Container(
      margin: const EdgeInsets.all(16),
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(12),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withOpacity(0.05),
            blurRadius: 10,
            offset: const Offset(0, 4),
          ),
        ],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            'Admin Comments (${_report.adminComments.length})',
            style: TextStyle(
              fontSize: 16,
              fontWeight: FontWeight.w600,
              color: Colors.grey[800],
            ),
          ),
          const SizedBox(height: 12),
          
          // Add Comment Field
          Row(
            children: [
              Expanded(
                child: TextField(
                  controller: _commentController,
                  decoration: InputDecoration(
                    hintText: 'Add a comment...',
                    border: OutlineInputBorder(
                      borderRadius: BorderRadius.circular(8),
                    ),
                    contentPadding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
                  ),
                  maxLines: 2,
                ),
              ),
              const SizedBox(width: 8),
              ElevatedButton(
                onPressed: _addComment,
                style: ElevatedButton.styleFrom(
                  backgroundColor: AppTheme.primaryColor,
                  foregroundColor: Colors.white,
                ),
                child: const Text('Add'),
              ),
            ],
          ),
          
          const SizedBox(height: 16),
          
          // Comments List
          if (_report.adminComments.isEmpty)
            Text(
              'No comments yet',
              style: TextStyle(
                color: Colors.grey[600],
                fontSize: 14,
              ),
            )
          else
            ...(_report.adminComments.map((comment) => _buildCommentItem(comment)).toList()),
        ],
      ),
    );
  }

  Widget _buildCommentItem(AdminComment comment) {
    return Container(
      margin: const EdgeInsets.only(bottom: 12),
      padding: const EdgeInsets.all(12),
      decoration: BoxDecoration(
        color: Colors.grey[50],
        borderRadius: BorderRadius.circular(8),
        border: Border.all(color: Colors.grey[200]!),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              CircleAvatar(
                radius: 12,
                backgroundColor: AppTheme.primaryColor.withOpacity(0.2),
                child: Icon(Icons.person, size: 12, color: AppTheme.primaryColor),
              ),
              const SizedBox(width: 8),
              Text(
                comment.adminName,
                style: const TextStyle(
                  fontWeight: FontWeight.w600,
                  fontSize: 14,
                ),
              ),
              const Spacer(),
              Text(
                _formatDateTime(comment.createdAt),
                style: TextStyle(
                  color: Colors.grey[500],
                  fontSize: 12,
                ),
              ),
            ],
          ),
          const SizedBox(height: 8),
          Text(
            comment.comment,
            style: TextStyle(
              color: Colors.grey[700],
              fontSize: 14,
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildActionButtons() {
    return Container(
      padding: const EdgeInsets.all(16),
      child: Row(
        children: [
          if (_report.status != ReportStatus.resolved) ...[
            Expanded(
              child: ElevatedButton.icon(
                onPressed: () => _updateReportStatus(ReportStatus.resolved),
                icon: const Icon(Icons.check_circle),
                label: const Text('Mark as Resolved'),
                style: ElevatedButton.styleFrom(
                  backgroundColor: AppTheme.successColor,
                  foregroundColor: Colors.white,
                  padding: const EdgeInsets.symmetric(vertical: 12),
                ),
              ),
            ),
            const SizedBox(width: 12),
          ],
          if (_report.status == ReportStatus.pending)
            Expanded(
              child: ElevatedButton.icon(
                onPressed: () => _updateReportStatus(ReportStatus.inReview),
                icon: const Icon(Icons.rate_review),
                label: const Text('Start Review'),
                style: ElevatedButton.styleFrom(
                  backgroundColor: Colors.blue,
                  foregroundColor: Colors.white,
                  padding: const EdgeInsets.symmetric(vertical: 12),
                ),
              ),
            ),
        ],
      ),
    );
  }

  Widget _buildInfoRow(String label, String value, IconData icon) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 4),
      child: Row(
        children: [
          Icon(icon, size: 16, color: Colors.grey[600]),
          const SizedBox(width: 8),
          Text(
            '$label: ',
            style: TextStyle(
              fontWeight: FontWeight.w500,
              color: Colors.grey[700],
            ),
          ),
          Expanded(
            child: Text(
              value,
              style: const TextStyle(fontWeight: FontWeight.w400),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildStatusChip(ReportStatus status) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
      decoration: BoxDecoration(
        color: Colors.white.withOpacity(0.2),
        borderRadius: BorderRadius.circular(16),
      ),
      child: Text(
        _getStatusLabel(status),
        style: const TextStyle(
          color: Colors.white,
          fontSize: 12,
          fontWeight: FontWeight.w600,
        ),
      ),
    );
  }

  Widget _buildPriorityBadge(ReportPriority priority) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
      decoration: BoxDecoration(
        color: Colors.white.withOpacity(0.2),
        borderRadius: BorderRadius.circular(12),
      ),
      child: Text(
        '${_getPriorityLabel(priority)} Priority',
        style: const TextStyle(
          color: Colors.white,
          fontSize: 11,
          fontWeight: FontWeight.w600,
        ),
      ),
    );
  }

  Color _getPriorityColor(ReportPriority priority) {
    switch (priority) {
      case ReportPriority.low:
        return Colors.green;
      case ReportPriority.medium:
        return AppTheme.warningColor;
      case ReportPriority.high:
        return Colors.orange;
      case ReportPriority.critical:
        return Colors.red;
    }
  }

  String _getPriorityLabel(ReportPriority priority) {
    switch (priority) {
      case ReportPriority.low:
        return 'Low';
      case ReportPriority.medium:
        return 'Medium';
      case ReportPriority.high:
        return 'High';
      case ReportPriority.critical:
        return 'Critical';
    }
  }

  String _getStatusLabel(ReportStatus status) {
    switch (status) {
      case ReportStatus.pending:
        return 'Pending';
      case ReportStatus.inReview:
        return 'In Review';
      case ReportStatus.resolved:
        return 'Resolved';
      case ReportStatus.dismissed:
        return 'Dismissed';
    }
  }

  String _formatDateTime(DateTime dateTime) {
    return '${dateTime.day}/${dateTime.month}/${dateTime.year} at ${dateTime.hour}:${dateTime.minute.toString().padLeft(2, '0')}';
  }

  void _handleMenuAction(String action) {
    switch (action) {
      case 'resolve':
        _updateReportStatus(ReportStatus.resolved);
        break;
      case 'review':
        _updateReportStatus(ReportStatus.inReview);
        break;
      case 'dismiss':
        _updateReportStatus(ReportStatus.dismissed);
        break;
    }
  }

  Future<void> _updateReportStatus(ReportStatus newStatus) async {
    setState(() => _isLoading = true);
    
    try {
      await _reportsService.updateReportStatus(_report.id, newStatus);
      
      setState(() {
        _report = _report.copyWith(
          status: newStatus,
          updatedAt: DateTime.now(),
          resolvedAt: newStatus == ReportStatus.resolved ? DateTime.now() : null,
        );
        _isLoading = false;
      });
      
      _showSuccessSnackBar('Report status updated successfully');
    } catch (e) {
      setState(() => _isLoading = false);
      _showErrorSnackBar('Failed to update status: $e');
    }
  }

  void _showAssignOfficerDialog() {
    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('Assign Officer'),
        content: Column(
          mainAxisSize: MainAxisSize.min,
          children: _officers.map((officer) {
            return ListTile(
              leading: CircleAvatar(
                backgroundColor: AppTheme.warningColor.withOpacity(0.2),
                child: Icon(Icons.local_police, color: AppTheme.warningColor),
              ),
              title: Text(officer.fullName),
              subtitle: Text(officer.email),
              onTap: () {
                Navigator.of(context).pop();
                _assignOfficer(officer);
              },
            );
          }).toList(),
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.of(context).pop(),
            child: const Text('Cancel'),
          ),
        ],
      ),
    );
  }

  Future<void> _assignOfficer(User officer) async {
    setState(() => _isLoading = true);
    
    try {
      await _reportsService.assignReportToOfficer(_report.id, officer.id, officer.fullName);
      
      setState(() {
        _report = _report.copyWith(
          assignedOfficerId: officer.id,
          assignedOfficerName: officer.fullName,
          status: ReportStatus.inReview,
          updatedAt: DateTime.now(),
        );
        _isLoading = false;
      });
      
      _showSuccessSnackBar('Officer assigned successfully');
    } catch (e) {
      setState(() => _isLoading = false);
      _showErrorSnackBar('Failed to assign officer: $e');
    }
  }

  Future<void> _addComment() async {
    final comment = _commentController.text.trim();
    if (comment.isEmpty) return;
    
    setState(() => _isLoading = true);
    
    try {
      await _reportsService.addAdminComment(_report.id, 'admin_1', 'Admin User', comment);
      
      final newComment = AdminComment(
        id: 'comment_${DateTime.now().millisecondsSinceEpoch}',
        adminId: 'admin_1',
        adminName: 'Admin User',
        comment: comment,
        createdAt: DateTime.now(),
      );
      
      final updatedComments = List<AdminComment>.from(_report.adminComments);
      updatedComments.add(newComment);
      
      setState(() {
        _report = _report.copyWith(
          adminComments: updatedComments,
          updatedAt: DateTime.now(),
        );
        _isLoading = false;
      });
      
      _commentController.clear();
      _showSuccessSnackBar('Comment added successfully');
    } catch (e) {
      setState(() => _isLoading = false);
      _showErrorSnackBar('Failed to add comment: $e');
    }
  }

  void _showSuccessSnackBar(String message) {
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Row(
          children: [
            const Icon(Icons.check_circle, color: Colors.white),
            const SizedBox(width: 8),
            Text(message),
          ],
        ),
        backgroundColor: AppTheme.successColor,
        behavior: SnackBarBehavior.floating,
      ),
    );
  }

  void _showErrorSnackBar(String message) {
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Row(
          children: [
            const Icon(Icons.error, color: Colors.white),
            const SizedBox(width: 8),
            Expanded(child: Text(message)),
          ],
        ),
        backgroundColor: AppTheme.errorColor,
        behavior: SnackBarBehavior.floating,
      ),
    );
  }
}
