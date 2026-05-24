import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../../../core/constants/app_colors.dart';
import '../../../core/constants/app_spacing.dart';
import '../../../models/complaint_model.dart';
import '../providers/admin_provider.dart';

class ComplaintFilterBar extends StatelessWidget {
  const ComplaintFilterBar({super.key});

  static const List<String> _categories = [
    'All',
    'Hostel',
    'Canteen',
    'Behavior',
  ];

  @override
  Widget build(BuildContext context) {
    return Consumer<AdminProvider>(
      builder: (context, adminProvider, _) {
        return Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            SingleChildScrollView(
              scrollDirection: Axis.horizontal,
              padding: const EdgeInsets.symmetric(horizontal: AppSpacing.md),
              child: Row(
                children: [
                  // Category filter chips
                  ..._categories.map((cat) => Padding(
                    padding: const EdgeInsets.only(right: 8),
                    child: _FilterChip(
                      label: cat,
                      isSelected: adminProvider.selectedCategory == cat,
                      onTap: () => adminProvider.setCategoryFilter(cat),
                      selectedColor: AppColors.primary,
                    ),
                  )),

                  // Divider
                  Container(
                    width: 1,
                    height: 28,
                    color: AppColors.divider,
                    margin: const EdgeInsets.only(right: 8),
                  ),

                  // Status filter chips
                  _FilterChip(
                    label: 'Pending',
                    isSelected: adminProvider.selectedStatus ==
                        ComplaintStatus.pending,
                    onTap: () => adminProvider.setStatusFilter(
                      adminProvider.selectedStatus == ComplaintStatus.pending
                          ? null
                          : ComplaintStatus.pending,
                    ),
                    selectedColor: AppColors.statusPending,
                  ),
                  const SizedBox(width: 8),
                  _FilterChip(
                    label: 'In Progress',
                    isSelected: adminProvider.selectedStatus ==
                        ComplaintStatus.inProgress,
                    onTap: () => adminProvider.setStatusFilter(
                      adminProvider.selectedStatus == ComplaintStatus.inProgress
                          ? null
                          : ComplaintStatus.inProgress,
                    ),
                    selectedColor: AppColors.statusInProgress,
                  ),
                  const SizedBox(width: 8),
                  _FilterChip(
                    label: 'Completed',
                    isSelected: adminProvider.selectedStatus ==
                        ComplaintStatus.completed,
                    onTap: () => adminProvider.setStatusFilter(
                      adminProvider.selectedStatus == ComplaintStatus.completed
                          ? null
                          : ComplaintStatus.completed,
                    ),
                    selectedColor: AppColors.statusCompleted,
                  ),
                ],
              ),
            ),

            // Sub-category row
            if (adminProvider.selectedCategory != 'All')
              Padding(
                padding: const EdgeInsets.only(top: 8),
                child: SingleChildScrollView(
                  scrollDirection: Axis.horizontal,
                  padding: const EdgeInsets.symmetric(horizontal: AppSpacing.md),
                  child: Row(
                    children: [
                      ...adminProvider.availableSubCategories.map((sub) => Padding(
                        padding: const EdgeInsets.only(right: 8),
                        child: _FilterChip(
                          label: sub,
                          isSelected: adminProvider.selectedSubCategory == sub,
                          onTap: () => adminProvider.setSubCategoryFilter(sub),
                          selectedColor: AppColors.accent,
                        ),
                      )),
                    ],
                  ),
                ),
              ),
          ],
        );
      },
    );
  }
}

class _FilterChip extends StatelessWidget {
  final String label;
  final bool isSelected;
  final VoidCallback onTap;
  final Color selectedColor;

  const _FilterChip({
    required this.label,
    required this.isSelected,
    required this.onTap,
    required this.selectedColor,
  });

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: onTap,
      child: AnimatedContainer(
        duration: const Duration(milliseconds: 200),
        padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 7),
        decoration: BoxDecoration(
          color: isSelected ? selectedColor : Colors.white,
          borderRadius: BorderRadius.circular(20),
          border: Border.all(
            color: isSelected ? selectedColor : AppColors.divider,
          ),
          boxShadow: isSelected
              ? [
                  BoxShadow(
                    color: selectedColor.withValues(alpha: 0.25),
                    blurRadius: 8,
                    offset: const Offset(0, 2),
                  )
                ]
              : null,
        ),
        child: Text(
          label,
          style: TextStyle(
            fontSize: 12,
            fontWeight: FontWeight.w600,
            color: isSelected ? Colors.white : AppColors.textSecondary,
          ),
        ),
      ),
    );
  }
}