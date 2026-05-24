import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../../../core/constants/app_colors.dart';
import '../../../core/constants/app_spacing.dart';
import '../../../models/complaint_model.dart';
import '../../../providers/app_state_provider.dart';

class StatsRow extends StatelessWidget {
  final int pending;
  final int inProgress;
  final int completed;

  const StatsRow({
    super.key,
    required this.pending,
    required this.inProgress,
    required this.completed,
  });

  @override
  Widget build(BuildContext context) {
    return Row(
      children: [
        _buildStatCard(
          context,
          label: 'Pending',
          count: pending,
          color: AppColors.statusPending,
          status: ComplaintStatus.pending,
        ),
        const SizedBox(width: AppSpacing.sm),
        _buildStatCard(
          context,
          label: 'In Progress',
          count: inProgress,
          color: AppColors.statusInProgress,
          status: ComplaintStatus.inProgress,
        ),
        const SizedBox(width: AppSpacing.sm),
        _buildStatCard(
          context,
          label: 'Completed',
          count: completed,
          color: AppColors.statusCompleted,
          status: ComplaintStatus.completed,
        ),
      ],
    );
  }

  Widget _buildStatCard(
    BuildContext context, {
    required String label,
    required int count,
    required Color color,
    required ComplaintStatus status,
  }) {
    return Expanded(
      child: GestureDetector(
        onTap: () {
          final appState = context.read<AppStateProvider>();
          appState.setComplaintStatusFilter(status);
          appState.setNavigationIndex(1); // Track tab
        },
        child: Container(
          padding: const EdgeInsets.symmetric(
            vertical: AppSpacing.md,
            horizontal: AppSpacing.sm,
          ),
          decoration: BoxDecoration(
            color: Colors.white,
            borderRadius: BorderRadius.circular(12),
            border: Border.all(color: color.withValues(alpha: 0.15)),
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
                label,
                style: const TextStyle(
                  fontSize: 11,
                  color: AppColors.textSecondary,
                  fontWeight: FontWeight.w500,
                ),
                textAlign: TextAlign.center,
              ),
              const SizedBox(height: 6),
              Text(
                count.toString(),
                style: TextStyle(
                  fontSize: 24,
                  fontWeight: FontWeight.w700,
                  color: color,
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}