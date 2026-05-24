import 'package:flutter/material.dart';

enum NotificationType { statusUpdate, workerAssigned, completed, general }

class AppNotification {
  final String id;
  final String title;
  final String body;
  final String complaintId;
  final NotificationType type;
  final DateTime createdAt;
  bool isRead;

  AppNotification({
    required this.id,
    required this.title,
    required this.body,
    required this.complaintId,
    required this.type,
    required this.createdAt,
    this.isRead = false,
  });

  Map<String, dynamic> toJson() => {
    'id': id,
    'title': title,
    'body': body,
    'complaintId': complaintId,
    'type': type.name,
    'createdAt': createdAt.toIso8601String(),
    'isRead': isRead,
  };

  factory AppNotification.fromJson(Map<String, dynamic> json) => AppNotification(
    id: json['id'] as String,
    title: json['title'] as String,
    body: json['body'] as String,
    complaintId: json['complaintId'] as String,
    type: NotificationType.values.firstWhere(
      (e) => e.name == json['type'],
      orElse: () => NotificationType.general,
    ),
    createdAt: DateTime.parse(json['createdAt'] as String),
    isRead: json['isRead'] as bool? ?? false,
  );

  String get timeAgo {
    final diff = DateTime.now().difference(createdAt);
    if (diff.inMinutes < 1) return 'Just now';
    if (diff.inMinutes < 60) return '${diff.inMinutes}m ago';
    if (diff.inHours < 24) return '${diff.inHours}h ago';
    return '${diff.inDays}d ago';
  }

  IconData get icon {
    switch (type) {
      case NotificationType.statusUpdate:
        return Icons.update_rounded;
      case NotificationType.workerAssigned:
        return Icons.engineering_rounded;
      case NotificationType.completed:
        return Icons.check_circle_rounded;
      case NotificationType.general:
        return Icons.notifications_rounded;
    }
  }

  Color get iconColor {
    switch (type) {
      case NotificationType.statusUpdate:
        return const Color(0xFF0EA5E9);
      case NotificationType.workerAssigned:
        return const Color(0xFFF59E0B);
      case NotificationType.completed:
        return const Color(0xFF10B981);
      case NotificationType.general:
        return const Color(0xFF1E3A8A);
    }
  }
}