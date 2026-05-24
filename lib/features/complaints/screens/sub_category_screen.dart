import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../../../core/constants/app_colors.dart';
import '../../../core/constants/app_spacing.dart';
import '../../../providers/complaint_form_provider.dart';
import '../../../routes/app_router.dart';

class SubCategoryScreen extends StatelessWidget {
  final String category;
  const SubCategoryScreen({super.key, required this.category});

  static const Map<String, List<Map<String, dynamic>>> _subCats = {
    'Hostel': [
      {'label': 'Water / Pipeline Issues', 'icon': Icons.water_drop_outlined, 'examples': 'Water leakage, No water, Broken pipeline'},
      {'label': 'Electricity Issues', 'icon': Icons.bolt_rounded, 'examples': 'Fan not working, Light damaged, Power issue'},
      {'label': 'Other Issues', 'icon': Icons.more_horiz_rounded, 'examples': 'Broken door, Window damage, Room maintenance'},
    ],
    'Canteen': [
      {'label': 'Food Quality', 'icon': Icons.fastfood_rounded, 'examples': 'Bad food quality, Expired food'},
      {'label': 'Hygiene Issues', 'icon': Icons.clean_hands_rounded, 'examples': 'Dirty tables, Unclean kitchen'},
      {'label': 'Food Delay', 'icon': Icons.access_time_rounded, 'examples': 'Late food service, Long waiting time'},
      {'label': 'Others', 'icon': Icons.more_horiz_rounded, 'examples': 'Wrong pricing, Staff issue'},
    ],
    'Behavior': [
      {'label': 'Misconduct', 'icon': Icons.warning_amber_rounded, 'examples': 'Fighting, Harassment'},
      {'label': 'Bad Behavior', 'icon': Icons.block_rounded, 'examples': 'Threatening behavior, Disturbance'},
      {'label': 'Others', 'icon': Icons.more_horiz_rounded, 'examples': 'Any sensitive issue'},
    ],
  };

  @override
  Widget build(BuildContext context) {
    final subs = _subCats[category] ?? [];
    final categoryColor = _color(category);

    return Scaffold(
      backgroundColor: AppColors.background,
      body: SafeArea(
        child: Column(
          children: [
            // App bar
            Padding(
              padding: const EdgeInsets.fromLTRB(
                  AppSpacing.sm, AppSpacing.sm, AppSpacing.md, 0),
              child: Row(
                children: [
                  IconButton(
                    icon: const Icon(Icons.arrow_back_rounded,
                        color: AppColors.primary),
                    onPressed: () => Navigator.pop(context),
                  ),
                  const Text('CampusCare',
                      style: TextStyle(
                          fontSize: 18,
                          fontWeight: FontWeight.w700,
                          color: AppColors.primary)),
                ],
              ),
            ),

            Expanded(
              child: ListView(
                padding: const EdgeInsets.all(AppSpacing.md),
                physics: const BouncingScrollPhysics(),
                children: [
                  Text(
                    '$category Issues',
                    style: TextStyle(
                        fontSize: 24,
                        fontWeight: FontWeight.w800,
                        color: categoryColor),
                  ),
                  const SizedBox(height: 6),
                  const Text('Select the specific type of issue:',
                      style: TextStyle(
                          fontSize: 13, color: AppColors.textSecondary)),
                  const SizedBox(height: AppSpacing.lg),
                  ...subs.map((sub) => Padding(
                        padding: const EdgeInsets.only(bottom: AppSpacing.sm),
                        child: _SubCategoryCard(
                          label: sub['label'] as String,
                          icon: sub['icon'] as IconData,
                          examples: sub['examples'] as String,
                          color: categoryColor,
                          onTap: () {
                            context
                                .read<ComplaintFormProvider>()
                                .setSubCategory(sub['label'] as String);
                            Navigator.pushNamed(
                              context,
                              AppRouter.submission,
                            );
                          },
                        ),
                      )),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }

  Color _color(String cat) {
    switch (cat) {
      case 'Hostel': return AppColors.hostelColor;
      case 'Canteen': return AppColors.canteenColor;
      case 'Behavior': return AppColors.behaviorColor;
      default: return AppColors.primary;
    }
  }
}

class _SubCategoryCard extends StatelessWidget {
  final String label;
  final IconData icon;
  final String examples;
  final Color color;
  final VoidCallback onTap;

  const _SubCategoryCard({
    required this.label,
    required this.icon,
    required this.examples,
    required this.color,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: onTap,
      child: Container(
        padding: const EdgeInsets.all(AppSpacing.md),
        decoration: BoxDecoration(
          color: Colors.white,
          borderRadius: BorderRadius.circular(14),
          border: Border.all(color: AppColors.divider),
          boxShadow: [
            BoxShadow(
                color: Colors.black.withValues(alpha: 0.04),
                blurRadius: 8,
                offset: const Offset(0, 2)),
          ],
        ),
        child: Row(
          children: [
            Container(
              width: 44,
              height: 44,
              decoration: BoxDecoration(
                color: color.withValues(alpha: 0.10),
                borderRadius: BorderRadius.circular(12),
              ),
              child: Icon(icon, color: color, size: 22),
            ),
            const SizedBox(width: AppSpacing.sm),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(label,
                      style: const TextStyle(
                          fontSize: 15,
                          fontWeight: FontWeight.w700,
                          color: AppColors.textPrimary)),
                  const SizedBox(height: 3),
                  Text(examples,
                      style: const TextStyle(
                          fontSize: 12, color: AppColors.textSecondary)),
                ],
              ),
            ),
            const Icon(Icons.chevron_right_rounded,
                color: AppColors.textSecondary, size: 22),
          ],
        ),
      ),
    );
  }
}