import 'package:flutter/material.dart';
import 'package:uuid/uuid.dart';
import '../models/complaint_model.dart';
import '../models/user_model.dart';
import '../models/notification_model.dart';
import '../models/worker_assignment_model.dart';

class AppStateProvider extends ChangeNotifier {
  final _uuid = const Uuid();

  // ── Navigation ──────────────────────────────────────────────────
  int _navigationIndex = 0;
  int get navigationIndex => _navigationIndex;

  void setNavigationIndex(int index) {
    _navigationIndex = index;
    notifyListeners();
  }

  // ── Session ──────────────────────────────────────────────────────
  UserModel? _currentUser;
  UserModel? get currentUser => _currentUser;
  bool get isLoggedIn => _currentUser != null;
  bool get isAdmin => _currentUser?.isAdmin ?? false;

  // ── Filters ──────────────────────────────────────────────────────
  ComplaintStatus? _complaintStatusFilter;
  ComplaintStatus? get complaintStatusFilter => _complaintStatusFilter;

  void setComplaintStatusFilter(ComplaintStatus? status) {
    _complaintStatusFilter = status;
    notifyListeners();
  }

  // ── Complaints (single source of truth) ─────────────────────────
  final List<ComplaintModel> _complaints = _buildInitialComplaints();
  List<ComplaintModel> get allComplaints => List.unmodifiable(_complaints);

  /// Complaints submitted by current user only
  List<ComplaintModel> get myComplaints {
    if (_currentUser == null) return [];
    var list = _complaints.where((c) => c.submittedById == _currentUser!.id);
    if (_complaintStatusFilter != null) {
      list = list.where((c) => c.status == _complaintStatusFilter);
    }
    return list.toList()..sort((a, b) => b.createdAt.compareTo(a.createdAt));
  }

  List<ComplaintModel> get recentComplaints => myComplaints.take(2).toList();

  // ── Stats (computed dynamically) ─────────────────────────────────
  int get pendingCount =>
      myComplaints.where((c) => c.status == ComplaintStatus.pending).length;
  int get inProgressCount =>
      myComplaints.where((c) => c.status == ComplaintStatus.inProgress).length;
  int get completedCount =>
      myComplaints.where((c) => c.status == ComplaintStatus.completed).length;

  // Admin stats use ALL complaints
  int get adminPendingCount =>
      _complaints.where((c) => c.status == ComplaintStatus.pending).length;
  int get adminInProgressCount =>
      _complaints.where((c) => c.status == ComplaintStatus.inProgress).length;
  int get adminCompletedCount =>
      _complaints.where((c) => c.status == ComplaintStatus.completed).length;
  int get adminTotalCount => _complaints.length;

  // ── Notifications ────────────────────────────────────────────────
  final List<AppNotification> _notifications = [];
  List<AppNotification> get notifications =>
      List.unmodifiable(_notifications.reversed.toList());
  int get unreadCount => _notifications.where((n) => !n.isRead).length;

  // ── Notification Settings ──────────────────────────────────────
  bool _enableNotifications = true;
  bool _repairUpdates = true;
  bool _statusUpdates = true;

  bool get enableNotifications => _enableNotifications;
  bool get repairUpdates => _repairUpdates;
  bool get statusUpdates => _statusUpdates;

  void toggleNotifications(bool value) {
    _enableNotifications = value;
    notifyListeners();
  }

  void toggleRepairUpdates(bool value) {
    _repairUpdates = value;
    notifyListeners();
  }

  void toggleStatusUpdates(bool value) {
    _statusUpdates = value;
    notifyListeners();
  }

  // ── Session management ───────────────────────────────────────────

  void login(UserModel user) {
    _currentUser = user;
    notifyListeners();
  }

  void logout() {
    _currentUser = null;
    notifyListeners();
  }

  void updateUser({
    String? firstName,
    String? lastName,
    String? phone,
    String? department,
    String? hostelRoom,
    String? avatarPath,
  }) {
    if (_currentUser == null) return;
    if (firstName != null) _currentUser!.firstName = firstName;
    if (lastName != null) _currentUser!.lastName = lastName;
    if (phone != null) _currentUser!.phone = phone;
    if (department != null) _currentUser!.department = department;
    if (hostelRoom != null) _currentUser!.hostelRoom = hostelRoom;
    if (avatarPath != null) _currentUser!.avatarPath = avatarPath;
    notifyListeners();
  }

  // ── Complaint submission ─────────────────────────────────────────

  ComplaintModel submitComplaint({
    required String title,
    required String description,
    required String category,
    required String subCategory,
    required bool isAnonymous,
    required List<String> mediaUrls,
    String? roomNumber,
    String? hostelBlock,
    String? foodItem,
    String? incidentDate,
    String? incidentLocation,
    List<String> receivers = const [],
    ComplaintUrgency? urgencyOverride,
  }) {
    final user = _currentUser!;
    final urgency = urgencyOverride ?? _deriveUrgency(subCategory);

    // ── Smart Routing Logic ──────────────────────────────────────────
    String targetDept = 'Management';
    List<String> tags = [];
    final lowerCat = category.toLowerCase();

    if (lowerCat == 'hostel') {
      targetDept = 'Hostel Management';
    } else if (lowerCat == 'canteen') {
      targetDept = receivers.join(', ');
      if (receivers.contains('Management/Admin')) {
        tags.add('High Priority');
      }
    } else if (lowerCat == 'behavior') {
      targetDept = receivers.join(', ');
      tags.add('Identity Hidden');
    }

    // ── Escalation Logic ─────────────────────────────────────────────
    // Check if a similar complaint exists and is unresolved
    final similar = _complaints.where((c) =>
        c.submittedById == user.id &&
        c.subCategory == subCategory &&
        c.status != ComplaintStatus.completed).toList();

    final isEscalated = similar.isNotEmpty;
    final attemptCount = similar.length + 1;

    if (isEscalated) {
      tags.add('Escalated');
      targetDept = 'Management/Admin (Escalated)';
    }

    final complaint = ComplaintModel(
      id: 'CC-${_uuid.v4().substring(0, 5).toUpperCase()}',
      title: title,
      description: description,
      category: category,
      subCategory: subCategory,
      status: ComplaintStatus.pending,
      isAnonymous: isAnonymous,
      submittedBy: user.fullName,
      submittedById: user.id,
      submitterEmail: isAnonymous ? null : user.email,
      submitterStudentId: isAnonymous ? null : user.studentId,
      createdAt: DateTime.now(),
      mediaUrls: mediaUrls,
      urgency: isEscalated ? ComplaintUrgency.high : urgency,
      targetDepartment: targetDept,
      tags: tags,
      roomNumber: roomNumber,
      hostelBlock: hostelBlock,
      foodItem: foodItem,
      incidentDate: incidentDate,
      incidentLocation: incidentLocation,
      receivers: receivers,
      isEscalated: isEscalated,
      attemptCount: attemptCount,
      timeline: [
        TimelineEvent(
          title: isEscalated ? 'Complaint Escalated' : 'Submitted',
          subtitle: isEscalated 
              ? 'Automatically escalated due to repeat issue (Attempt $attemptCount)'
              : 'Complaint logged for $targetDept',
          timestamp: _formattedNow(),
          isCompleted: true,
          isActive: false,
        ),
      ],
    );

    _complaints.insert(0, complaint);

    // ── Notification Logic ───────────────────────────────────────────
    _addNotification(AppNotification(
      id: _uuid.v4(),
      title: isEscalated ? 'Complaint Escalated' : 'Complaint Submitted',
      body: isEscalated 
          ? 'Your repeated complaint about "$subCategory" has been escalated to Management.'
          : 'Your complaint "${complaint.title}" has been received.',
      complaintId: complaint.id,
      type: isEscalated ? NotificationType.statusUpdate : NotificationType.general,
      createdAt: DateTime.now(),
    ));

    notifyListeners();
    return complaint;
  }

  // ── Admin: status update ─────────────────────────────────────────

  void updateComplaintStatus(
    String complaintId, {
    required ComplaintStatus newStatus,
    String? adminNotes,
  }) {
    final index = _complaints.indexWhere((c) => c.id == complaintId);
    if (index == -1) return;

    final existing = _complaints[index];
    final newTimeline = [
      ...existing.timeline,
      TimelineEvent(
        title: _statusTitle(newStatus),
        subtitle: adminNotes ?? 'Status updated by admin',
        timestamp: _formattedNow(),
        isCompleted: newStatus == ComplaintStatus.completed,
        isActive: newStatus == ComplaintStatus.inProgress,
      ),
    ];

    _complaints[index] = existing.copyWith(
      status: newStatus,
      adminNotes: adminNotes,
      timeline: newTimeline,
    );

    _addNotification(AppNotification(
      id: _uuid.v4(),
      title: _notifTitle(newStatus),
      body: _notifBody(newStatus, existing.title, adminNotes),
      complaintId: complaintId,
      type: newStatus == ComplaintStatus.completed
          ? NotificationType.completed
          : NotificationType.statusUpdate,
      createdAt: DateTime.now(),
    ));

    notifyListeners();
  }

  // ── Admin: worker assignment ─────────────────────────────────────

  void assignWorker(
    String complaintId, {
    required String workerName,
    required String department,
    required String expectedVisit,
    required String notes,
  }) {
    final index = _complaints.indexWhere((c) => c.id == complaintId);
    if (index == -1) return;

    final existing = _complaints[index];
    final assignment = WorkerAssignment(
      workerId: _uuid.v4(),
      workerName: workerName,
      department: department,
      expectedVisit: expectedVisit,
      notes: notes,
      assignedAt: DateTime.now(),
    );

    final newTimeline = [
      ...existing.timeline,
      TimelineEvent(
        title: 'In Progress',
        subtitle: '$workerName assigned. Visit: $expectedVisit',
        timestamp: _formattedNow(),
        isCompleted: false,
        isActive: true,
      ),
    ];

    _complaints[index] = existing.copyWith(
      status: ComplaintStatus.inProgress,
      assignedTo: workerName,
      timeline: newTimeline,
      workerAssignment: assignment,
    );

    _addNotification(AppNotification(
      id: _uuid.v4(),
      title: 'Worker Assigned',
      body: '$workerName from $department will visit: $expectedVisit',
      complaintId: complaintId,
      type: NotificationType.workerAssigned,
      createdAt: DateTime.now(),
    ));

    notifyListeners();
  }

  // ── Notifications ────────────────────────────────────────────────

  void markNotificationRead(String notifId) {
    final index = _notifications.indexWhere((n) => n.id == notifId);
    if (index != -1) {
      _notifications[index].isRead = true;
      notifyListeners();
    }
  }

  void markAllRead() {
    for (final n in _notifications) {
      n.isRead = true;
    }
    notifyListeners();
  }

  // ── Helpers ───────────────────────────────────────────────────────

  ComplaintModel? getComplaintById(String id) {
    try {
      return _complaints.firstWhere((c) => c.id == id);
    } catch (_) {
      return null;
    }
  }

  void _addNotification(AppNotification notif) {
    _notifications.add(notif);
  }

  ComplaintUrgency _deriveUrgency(String subCategory) {
    final lower = subCategory.toLowerCase();
    if (lower.contains('water') ||
        lower.contains('electricity') ||
        lower.contains('misconduct')) {
      return ComplaintUrgency.high;
    }
    if (lower.contains('hygiene') || lower.contains('bad behavior')) {
      return ComplaintUrgency.medium;
    }
    return ComplaintUrgency.low;
  }

  String _statusTitle(ComplaintStatus status) {
    switch (status) {
      case ComplaintStatus.pending:
        return 'Pending Review';
      case ComplaintStatus.inProgress:
        return 'In Progress';
      case ComplaintStatus.completed:
        return 'Resolved';
    }
  }

  String _notifTitle(ComplaintStatus status) {
    switch (status) {
      case ComplaintStatus.pending:
        return 'Complaint Under Review';
      case ComplaintStatus.inProgress:
        return 'Complaint In Progress';
      case ComplaintStatus.completed:
        return 'Complaint Resolved ✓';
    }
  }

  String _notifBody(ComplaintStatus status, String title, String? adminNotes) {
    switch (status) {
      case ComplaintStatus.pending:
        return 'Your complaint "$title" is being reviewed.';
      case ComplaintStatus.inProgress:
        return adminNotes != null
            ? '"$title": $adminNotes'
            : 'Management is working on your complaint "$title".';
      case ComplaintStatus.completed:
        return 'Your complaint "$title" has been resolved.';
    }
  }

  String _formattedNow() {
    final now = DateTime.now();
    const months = [
      'JAN', 'FEB', 'MAR', 'APR', 'MAY', 'JUN',
      'JUL', 'AUG', 'SEP', 'OCT', 'NOV', 'DEC'
    ];
    final h = now.hour > 12 ? now.hour - 12 : now.hour;
    final m = now.minute.toString().padLeft(2, '0');
    final period = now.hour >= 12 ? 'PM' : 'AM';
    return '${months[now.month - 1]} ${now.day}, ${h.toString().padLeft(2, '0')}:$m $period';
  }

  // ── Initial seed complaints ───────────────────────────────────────

  static List<ComplaintModel> _buildInitialComplaints() {
    return [
      ComplaintModel(
        id: 'CC-89231',
        title: 'Broken Ceiling Fan in Room 402',
        description:
            'The ceiling fan in Room 402 has stopped working after voltage fluctuations.',
        category: 'Hostel',
        subCategory: 'Electricity Issues',
        status: ComplaintStatus.inProgress,
        isAnonymous: false,
        submittedBy: 'Suaath Kumar',
        submittedById: 'u-001',
        submitterEmail: 'suaath@university.edu',
        submitterStudentId: 'U-2023-8842',
        createdAt: DateTime(2023, 10, 24, 14, 0),
        urgency: ComplaintUrgency.high,
        assignedTo: 'Mr. Sharma',
        timeline: [
          const TimelineEvent(
              title: 'Submitted',
              subtitle: 'Complaint logged via App',
              timestamp: 'OCT 24, 02:00 PM',
              isCompleted: true),
          const TimelineEvent(
              title: 'Received',
              subtitle: 'Ack by Hostel Warden',
              timestamp: 'OCT 24, 04:15 PM',
              isCompleted: true),
          const TimelineEvent(
              title: 'In Progress',
              subtitle: 'Technician Assigned: Mr. Sharma',
              timestamp: 'OCT 25, 09:30 AM',
              isActive: true),
        ],
      ),
      ComplaintModel(
        id: 'CC-89100',
        title: 'Stale bread served at Breakfast',
        description: 'Stale bread was served at the canteen during breakfast.',
        category: 'Canteen',
        subCategory: 'Food Quality',
        status: ComplaintStatus.pending,
        isAnonymous: false,
        submittedBy: 'Suaath Kumar',
        submittedById: 'u-001',
        submitterEmail: 'suaath@university.edu',
        submitterStudentId: 'U-2023-8842',
        createdAt: DateTime(2023, 10, 23, 8, 0),
        urgency: ComplaintUrgency.medium,
        timeline: [
          const TimelineEvent(
              title: 'Submitted',
              subtitle: 'Complaint logged via App',
              timestamp: 'OCT 23, 08:00 AM',
              isCompleted: true),
        ],
      ),
      ComplaintModel(
        id: 'CC-88990',
        title: 'Noise complaint after hours (Block C)',
        description: 'Persistent loud noise from room 304 after midnight.',
        category: 'Behavior',
        subCategory: 'Bad Behavior',
        status: ComplaintStatus.completed,
        isAnonymous: true,
        submittedBy: 'Priya Patel',
        submittedById: 'u-002',
        submitterEmail: 'priya@university.edu',
        submitterStudentId: 'U-2023-3301',
        createdAt: DateTime(2023, 10, 24, 23, 45),
        urgency: ComplaintUrgency.high,
        assignedTo: 'Dean of Housing',
        adminNotes: 'Students warned. Monitoring for repeat violations.',
        timeline: [
          const TimelineEvent(
              title: 'Submitted',
              subtitle: 'Complaint logged via App',
              timestamp: 'OCT 24, 11:45 PM',
              isCompleted: true),
          const TimelineEvent(
              title: 'In Progress',
              subtitle: 'Dean of Housing notified',
              timestamp: 'OCT 25, 08:30 AM',
              isCompleted: true),
          const TimelineEvent(
              title: 'Resolved',
              subtitle: 'Action taken by Dean',
              timestamp: 'OCT 26, 10:00 AM',
              isCompleted: true),
        ],
      ),
      ComplaintModel(
        id: 'CC-88800',
        title: 'No water in Block B Washroom',
        description: 'No water supply in Block B washroom since morning.',
        category: 'Hostel',
        subCategory: 'Water / Pipeline Issues',
        status: ComplaintStatus.inProgress,
        isAnonymous: false,
        submittedBy: 'Rahul Sharma',
        submittedById: 'u-003',
        submitterEmail: 'rahul@university.edu',
        submitterStudentId: 'U-2023-1201',
        createdAt: DateTime(2023, 10, 24, 7, 0),
        urgency: ComplaintUrgency.high,
        assignedTo: 'Plumbing Dept.',
        timeline: [
          const TimelineEvent(
              title: 'Submitted',
              subtitle: 'Complaint logged via App',
              timestamp: 'OCT 24, 07:00 AM',
              isCompleted: true),
          const TimelineEvent(
              title: 'In Progress',
              subtitle: 'Plumbing team dispatched',
              timestamp: 'OCT 24, 09:00 AM',
              isActive: true),
        ],
      ),
      ComplaintModel(
        id: 'CC-88700',
        title: 'Hygiene concerns in Mess Hall 2',
        description: 'Insects spotted near food preparation area.',
        category: 'Canteen',
        subCategory: 'Hygiene Issues',
        status: ComplaintStatus.pending,
        isAnonymous: false,
        submittedBy: 'Arjun Mehta',
        submittedById: 'u-004',
        createdAt: DateTime(2023, 10, 23, 15, 30),
        urgency: ComplaintUrgency.high,
        timeline: [
          const TimelineEvent(
              title: 'Submitted',
              subtitle: 'Complaint logged via App',
              timestamp: 'OCT 23, 03:30 PM',
              isCompleted: true),
        ],
      ),
      ComplaintModel(
        id: 'CC-88650',
        title: 'Laundry machine #4 not draining',
        description:
            'Laundry machine #4 in Block B has not been draining for 3 days.',
        category: 'Hostel',
        subCategory: 'Other Issues',
        status: ComplaintStatus.pending,
        isAnonymous: false,
        submittedBy: 'Suaath Kumar',
        submittedById: 'u-001',
        createdAt: DateTime(2023, 10, 22, 10, 0),
        urgency: ComplaintUrgency.low,
        timeline: [
          const TimelineEvent(
              title: 'Submitted',
              subtitle: 'Complaint logged via App',
              timestamp: 'OCT 22, 10:00 AM',
              isCompleted: true),
        ],
      ),
    ];
  }
}
