import 'package:flutter/material.dart';
import '../core/constants/app_colors.dart';
import 'worker_assignment_model.dart';

enum ComplaintStatus { pending, inProgress, completed }
enum ComplaintUrgency { low, medium, high }

class TimelineEvent {
  final String title;
  final String subtitle;
  final String timestamp;
  final bool isCompleted;
  final bool isActive;

  const TimelineEvent({
    required this.title,
    required this.subtitle,
    required this.timestamp,
    this.isCompleted = false,
    this.isActive = false,
  });

  Map<String, dynamic> toJson() => {
    'title': title,
    'subtitle': subtitle,
    'timestamp': timestamp,
    'isCompleted': isCompleted,
    'isActive': isActive,
  };

  factory TimelineEvent.fromJson(Map<String, dynamic> json) => TimelineEvent(
    title: json['title'] as String,
    subtitle: json['subtitle'] as String,
    timestamp: json['timestamp'] as String,
    isCompleted: json['isCompleted'] as bool? ?? false,
    isActive: json['isActive'] as bool? ?? false,
  );
}

class ComplaintModel {
  final String id;
  final String title;
  final String description;
  final String category;
  final String subCategory;
  final ComplaintStatus status;
  final bool isAnonymous;
  final String submittedBy;
  final String submittedById;        
  final String? submitterEmail;
  final String? submitterStudentId;
  final DateTime createdAt;
  final List<String> mediaUrls;      
  final ComplaintUrgency urgency;
  final String? assignedTo;
  final String? adminNotes;
  final List<TimelineEvent> timeline;
  final WorkerAssignment? workerAssignment;
  final String? roomNumber;        
  final String? hostelBlock;       
  final String? foodItem;          
  final String? incidentDate;      
  final String? incidentLocation;  
  final List<String> receivers;    
  final bool isEscalated;          
  final int attemptCount;          
  final String targetDepartment;     
  final List<String> tags;           

  ComplaintModel({
    required this.id,
    required this.title,
    required this.description,
    required this.category,
    required this.subCategory,
    required this.status,
    required this.isAnonymous,
    required this.submittedBy,
    required this.submittedById,
    this.submitterEmail,
    this.submitterStudentId,
    required this.createdAt,
    this.mediaUrls = const [],
    this.urgency = ComplaintUrgency.medium,
    this.assignedTo,
    this.adminNotes,
    this.timeline = const [],
    this.workerAssignment,
    this.roomNumber,
    this.hostelBlock,
    this.foodItem,
    this.incidentDate,
    this.incidentLocation,
    this.receivers = const [],
    this.isEscalated = false,
    this.attemptCount = 1,
    this.targetDepartment = 'Management',
    this.tags = const [],
  });

  // ── Firebase Serialization ────────────────────────────────────────
  Map<String, dynamic> toJson() => {
    'id': id,
    'title': title,
    'description': description,
    'category': category,
    'subCategory': subCategory,
    'status': status.name,
    'isAnonymous': isAnonymous,
    'submittedBy': submittedBy,
    'submittedById': submittedById,
    'submitterEmail': submitterEmail,
    'submitterStudentId': submitterStudentId,
    'createdAt': createdAt.toIso8601String(),
    'mediaUrls': mediaUrls,
    'urgency': urgency.name,
    'assignedTo': assignedTo,
    'adminNotes': adminNotes,
    'timeline': timeline.map((e) => e.toJson()).toList(),
    'workerAssignment': workerAssignment?.toJson(),
    'roomNumber': roomNumber,
    'hostelBlock': hostelBlock,
    'foodItem': foodItem,
    'incidentDate': incidentDate,
    'incidentLocation': incidentLocation,
    'receivers': receivers,
    'isEscalated': isEscalated,
    'attemptCount': attemptCount,
    'targetDepartment': targetDepartment,
    'tags': tags,
  };

  factory ComplaintModel.fromJson(Map<String, dynamic> json) => ComplaintModel(
    id: json['id'] as String,
    title: json['title'] as String,
    description: json['description'] as String,
    category: json['category'] as String,
    subCategory: json['subCategory'] as String,
    status: ComplaintStatus.values.firstWhere(
      (e) => e.name == json['status'],
      orElse: () => ComplaintStatus.pending,
    ),
    isAnonymous: json['isAnonymous'] as bool? ?? false,
    submittedBy: json['submittedBy'] as String,
    submittedById: json['submittedById'] as String,
    submitterEmail: json['submitterEmail'] as String?,
    submitterStudentId: json['submitterStudentId'] as String?,
    createdAt: DateTime.parse(json['createdAt'] as String),
    mediaUrls: List<String>.from(json['mediaUrls'] ?? []),
    urgency: ComplaintUrgency.values.firstWhere(
      (e) => e.name == json['urgency'],
      orElse: () => ComplaintUrgency.medium,
    ),
    assignedTo: json['assignedTo'] as String?,
    adminNotes: json['adminNotes'] as String?,
    timeline: (json['timeline'] as List?)
            ?.map((e) => TimelineEvent.fromJson(e as Map<String, dynamic>))
            .toList() ??
        [],
    workerAssignment: json['workerAssignment'] != null
        ? WorkerAssignment.fromJson(json['workerAssignment'] as Map<String, dynamic>)
        : null,
    roomNumber: json['roomNumber'] as String?,
    hostelBlock: json['hostelBlock'] as String?,
    foodItem: json['foodItem'] as String?,
    incidentDate: json['incidentDate'] as String?,
    incidentLocation: json['incidentLocation'] as String?,
    receivers: List<String>.from(json['receivers'] ?? []),
    isEscalated: json['isEscalated'] as bool? ?? false,
    attemptCount: json['attemptCount'] as int? ?? 1,
    targetDepartment: json['targetDepartment'] as String? ?? 'Management',
    tags: List<String>.from(json['tags'] ?? []),
  );

  ComplaintModel copyWith({
    ComplaintStatus? status,
    String? adminNotes,
    String? assignedTo,
    List<TimelineEvent>? timeline,
    WorkerAssignment? workerAssignment,
    String? targetDepartment,
    List<String>? tags,
    bool? isEscalated,
    int? attemptCount,
  }) {
    return ComplaintModel(
      id: id,
      title: title,
      description: description,
      category: category,
      subCategory: subCategory,
      status: status ?? this.status,
      isAnonymous: isAnonymous,
      submittedBy: submittedBy,
      submittedById: submittedById,
      submitterEmail: submitterEmail,
      submitterStudentId: submitterStudentId,
      createdAt: createdAt,
      mediaUrls: mediaUrls,
      urgency: urgency,
      assignedTo: assignedTo ?? this.assignedTo,
      adminNotes: adminNotes ?? this.adminNotes,
      timeline: timeline ?? this.timeline,
      workerAssignment: workerAssignment ?? this.workerAssignment,
      roomNumber: roomNumber,
      hostelBlock: hostelBlock,
      foodItem: foodItem,
      incidentDate: incidentDate,
      incidentLocation: incidentLocation,
      receivers: receivers,
      isEscalated: isEscalated ?? this.isEscalated,
      attemptCount: attemptCount ?? this.attemptCount,
      targetDepartment: targetDepartment ?? this.targetDepartment,
      tags: tags ?? this.tags,
    );
  }

  // ── Display helpers ──────────────────────────────────────
  String get formattedDate {
    const months = ['Jan','Feb','Mar','Apr','May','Jun',
                    'Jul','Aug','Sep','Oct','Nov','Dec'];
    return '${months[createdAt.month - 1]} ${createdAt.day}, ${createdAt.year}';
  }

  String get displayReporterName {
    if (isAnonymous) {
      return 'Anonymous Student';
    }
    return submittedBy;
  }

  bool get isBehaviorAnonymous =>
      isAnonymous && category.toLowerCase() == 'behavior';

  String get statusLabel {
    switch (status) {
      case ComplaintStatus.pending: return 'Pending';
      case ComplaintStatus.inProgress: return 'In Progress';
      case ComplaintStatus.completed: return 'Completed';
    }
  }

  String get urgencyLabel {
    switch (urgency) {
      case ComplaintUrgency.high: return 'HIGH';
      case ComplaintUrgency.medium: return 'MEDIUM';
      case ComplaintUrgency.low: return 'LOW';
    }
  }

  Color get categoryColor {
    switch (category.toLowerCase()) {
      case 'hostel': return AppColors.hostelColor;
      case 'canteen': return AppColors.canteenColor;
      case 'behavior': return AppColors.behaviorColor;
      default: return AppColors.primary;
    }
  }

  IconData get categoryIcon {
    switch (category.toLowerCase()) {
      case 'hostel': return Icons.bed_rounded;
      case 'canteen': return Icons.restaurant_rounded;
      case 'behavior': return Icons.shield_outlined;
      default: return Icons.report_outlined;
    }
  }

  Color get urgencyColor {
    switch (urgency) {
      case ComplaintUrgency.high: return AppColors.error;
      case ComplaintUrgency.medium: return AppColors.statusPending;
      case ComplaintUrgency.low: return AppColors.statusCompleted;
    }
  }
}
