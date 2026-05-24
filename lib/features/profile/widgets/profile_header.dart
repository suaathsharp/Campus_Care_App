import 'dart:io';
import 'package:flutter/material.dart';
import '../../../core/constants/app_colors.dart';
import '../../../core/constants/app_spacing.dart';
import '../../../models/user_model.dart';

class ProfileHeader extends StatelessWidget {
  final UserModel user;
  final int totalComplaints;
  final int resolved;

  const ProfileHeader({
    super.key,
    required this.user,
    required this.totalComplaints,
    required this.resolved,
  });

  @override
  Widget build(BuildContext context) {
    return Column(
      children: [
        // Avatar with edit badge
        Stack(
          alignment: Alignment.bottomRight,
          children: [
            CircleAvatar(
              radius: 48,
              backgroundColor: Color.fromRGBO(52, 97, 244, 0.1),
              backgroundImage: user.avatarPath != null
                  ? FileImage(File(user.avatarPath!))
                  : null,
              child: user.avatarPath == null
                  ? Text(
                      user.firstName[0].toUpperCase(),
                      style: const TextStyle(
                        fontSize: 36,
                        fontWeight: FontWeight.w700,
                        color: AppColors.primary,
                      ),
                    )
                  : null,
            ),
            Container(
              width: 28,
              height: 28,
              decoration: BoxDecoration(
                color: AppColors.accent,
                shape: BoxShape.circle,
                border: Border.all(color: Colors.white, width: 2),
              ),
              child: const Icon(
                Icons.edit_rounded,
                size: 14,
                color: Colors.white,
              ),
            ),
          ],
        ),

        const SizedBox(height: AppSpacing.sm),

        // Name
        Text(
          user.firstName,
          style: const TextStyle(
            fontSize: 22,
            fontWeight: FontWeight.w700,
            color: AppColors.textPrimary,
          ),
        ),

        const SizedBox(height: 4),

        // Student ID
        Text(
          '#${user.studentId}',
          style: const TextStyle(
            fontSize: 13,
            fontWeight: FontWeight.w600,
            color: AppColors.accent,
          ),
        ),

        const SizedBox(height: 4),

        // Department
        Text(
          user.department,
          style: const TextStyle(
            fontSize: 13,
            color: AppColors.textSecondary,
          ),
        ),

        const SizedBox(height: AppSpacing.lg),

        // Stats row
        Row(
          children: [
            _buildStatBox(
              count: totalComplaints,
              label: 'Total Complaints',
              color: AppColors.primary,
            ),
            const SizedBox(width: AppSpacing.md),
            _buildStatBox(
              count: resolved,
              label: 'Resolved',
              color: AppColors.statusCompleted,
            ),
          ],
        ),
      ],
    );
  }

  Widget _buildStatBox({
    required int count,
    required String label,
    required Color color,
  }) {
    return Expanded(
      child: Container(
        padding: const EdgeInsets.symmetric(
          vertical: AppSpacing.md,
          horizontal: AppSpacing.sm,
        ),
        decoration: BoxDecoration(
          color: Colors.white,
          borderRadius: BorderRadius.circular(12),
          boxShadow: [
            BoxShadow(
              color: Colors.black.withValues(alpha: 0.04),
              blurRadius: 8,
              offset: const Offset(0, 2),
            ),
          ],
        ),
        child: Column(
          children: [
            Text(
              count.toString(),
              style: TextStyle(
                fontSize: 28,
                fontWeight: FontWeight.w700,
                color: color,
              ),
            ),
            const SizedBox(height: 4),
            Text(
              label,
              style: const TextStyle(
                fontSize: 12,
                color: AppColors.textSecondary,
              ),
              textAlign: TextAlign.center,
            ),
          ],
        ),
      ),
    );
  }
}