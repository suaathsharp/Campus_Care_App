import 'package:flutter/material.dart';
import '../constants/app_colors.dart';
import '../../models/complaint_model.dart';

class StatusChip extends StatelessWidget {
  final ComplaintStatus status;

  const StatusChip({super.key, required this.status});

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
      decoration: BoxDecoration(
        color: _backgroundColor,
        borderRadius: BorderRadius.circular(20),
      ),
      child: Text(
        _label,
        style: TextStyle(
          fontSize: 11,
          fontWeight: FontWeight.w600,
          color: _textColor,
        ),
      ),
    );
  }

  String get _label {
    switch (status) {
      case ComplaintStatus.pending:
        return 'Pending';
      case ComplaintStatus.inProgress:
        return 'In Progress';
      case ComplaintStatus.completed:
        return 'Completed';
    }
  }

  Color get _backgroundColor {
    switch (status) {
      case ComplaintStatus.pending:
        return AppColors.statusPending.withValues(alpha: 0.12);
      case ComplaintStatus.inProgress:
        return AppColors.statusInProgress.withValues(alpha: 0.12);
      case ComplaintStatus.completed:
        return AppColors.statusCompleted.withValues(alpha: 0.12);
    }
  }

  Color get _textColor {
    switch (status) {
      case ComplaintStatus.pending:
        return AppColors.statusPending;
      case ComplaintStatus.inProgress:
        return AppColors.statusInProgress;
      case ComplaintStatus.completed:
        return AppColors.statusCompleted;
    }
  }
}