import 'package:flutter/material.dart';
import '../../../core/constants/app_colors.dart';
import '../../../core/constants/app_spacing.dart';
import '../../../models/complaint_model.dart';
import '../../../core/widgets/status_chip.dart';
import '../../../routes/app_router.dart';

class RecentComplaintsSection extends StatelessWidget {
  final List<ComplaintModel> complaints;
  final VoidCallback onViewAll;

  const RecentComplaintsSection({
    super.key,
    required this.complaints,
    required this.onViewAll,
  });

  @override
  Widget build(BuildContext context) {
    return Column(
      children: [
        // Section header
        Row(
          mainAxisAlignment: MainAxisAlignment.spaceBetween,
          children: [
            const Text(
              'Recent Complaints',
              style: TextStyle(
                fontSize: 16,
                fontWeight: FontWeight.w700,
                color: AppColors.textPrimary,
              ),
            ),
            GestureDetector(
              onTap: onViewAll,
              child: const Text(
                'VIEW ALL',
                style: TextStyle(
                  fontSize: 12,
                  fontWeight: FontWeight.w600,
                  color: AppColors.accent,
                  letterSpacing: 0.5,
                ),
              ),
            ),
          ],
        ),

        const SizedBox(height: AppSpacing.sm),

        // Complaint cards
        ...complaints.map((complaint) {
          return Padding(
            padding: const EdgeInsets.only(bottom: AppSpacing.sm),
            child: _RecentComplaintCard(complaint: complaint),
          );
        }),
      ],
    );
  }
}

class _RecentComplaintCard extends StatelessWidget {
  final ComplaintModel complaint;

  const _RecentComplaintCard({required this.complaint});

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: () {
        Navigator.pushNamed(
          context,
          AppRouter.complaintDetail,
          arguments: complaint.id,
        );
      },
      child: Container(
        padding: const EdgeInsets.all(AppSpacing.md),
        decoration: BoxDecoration(
          color: Colors.white,
          borderRadius: BorderRadius.circular(14),
          boxShadow: [
            BoxShadow(
              color: Colors.black.withValues(alpha: 0.04),
              blurRadius: 8,
              offset: const Offset(0, 2),
            ),
          ],
        ),
        child: Row(
          children: [
            // Category icon
            Container(
              width: 40,
              height: 40,
              decoration: BoxDecoration(
                color: complaint.categoryColor.withValues(alpha: 0.12),
                shape: BoxShape.circle,
              ),
              child: Icon(
                complaint.categoryIcon,
                size: 20,
                color: complaint.categoryColor,
              ),
            ),

            const SizedBox(width: AppSpacing.sm),

            // Complaint info
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    complaint.title,
                    style: const TextStyle(
                      fontSize: 14,
                      fontWeight: FontWeight.w600,
                      color: AppColors.textPrimary,
                    ),
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                  ),
                  const SizedBox(height: 3),
                  Text(
                    'Submitted: ${complaint.formattedDate}',
                    style: const TextStyle(
                      fontSize: 11,
                      color: AppColors.textSecondary,
                    ),
                  ),
                ],
              ),
            ),

            // Status chip
            StatusChip(status: complaint.status),
          ],
        ),
      ),
    );
  }
}