import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../../../core/constants/app_colors.dart';
import '../../../core/constants/app_spacing.dart';
import '../../../providers/app_state_provider.dart';
import '../../../providers/complaint_form_provider.dart';
import '../../../routes/app_router.dart';

class CategoryScreen extends StatelessWidget {
  const CategoryScreen({super.key});

  static const _categories = [
    {
      'title': 'Hostel',
      'label': 'Hostel Issues',
      'description': 'Issues related to room maintenance, electricity, plumbing, or residential facilities.',
      'icon': Icons.bed_rounded,
      'color': AppColors.hostelColor,
    },
    {
      'title': 'Canteen',
      'label': 'Canteen Issues',
      'description': 'Reports concerning food quality, hygiene standards, or dining hall environment.',
      'icon': Icons.restaurant_rounded,
      'color': AppColors.canteenColor,
    },
    {
      'title': 'Behavior',
      'label': 'Behavior Issues',
      'description': 'Concerns regarding campus conduct, harassment, or disciplinary violations.',
      'icon': Icons.shield_outlined,
      'color': AppColors.behaviorColor,
    },
  ];

  @override
  Widget build(BuildContext context) {
    final user = context.read<AppStateProvider>().currentUser;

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
                  const Spacer(),
                  CircleAvatar(
                    radius: 18,
                    backgroundColor: AppColors.primary.withValues(alpha: 0.1),
                    child: Text(
                      user?.firstName[0].toUpperCase() ?? 'S',
                      style: const TextStyle(
                          color: AppColors.primary,
                          fontWeight: FontWeight.w700,
                          fontSize: 14),
                    ),
                  ),
                ],
              ),
            ),

            Expanded(
              child: ListView(
                padding: const EdgeInsets.all(AppSpacing.md),
                physics: const BouncingScrollPhysics(),
                children: [
                  const Text('Select Category',
                      style: TextStyle(
                          fontSize: 26,
                          fontWeight: FontWeight.w800,
                          color: AppColors.primary)),
                  const SizedBox(height: 6),
                  const Text(
                    'Choose the department for your report to ensure it reaches the right authority quickly.',
                    style: TextStyle(
                        fontSize: 13, color: AppColors.textSecondary, height: 1.5),
                  ),
                  const SizedBox(height: AppSpacing.lg),

                  ..._categories.map((cat) {
                    final color = cat['color'] as Color;
                    return Padding(
                      padding:
                          const EdgeInsets.only(bottom: AppSpacing.md),
                      child: _CategoryCard(
                        title: cat['title'] as String,
                        label: cat['label'] as String,
                        description: cat['description'] as String,
                        icon: cat['icon'] as IconData,
                        color: color,
                        onTap: () {
                          context
                              .read<ComplaintFormProvider>()
                              .setCategory(cat['title'] as String);
                          Navigator.pushNamed(
                            context,
                            AppRouter.subCategory,
                            arguments: cat['title'] as String,
                          );
                        },
                      ),
                    );
                  }),

                  // Need something else card
                  Container(
                    padding: const EdgeInsets.all(AppSpacing.md),
                    decoration: BoxDecoration(
                      color: Colors.white,
                      borderRadius: BorderRadius.circular(16),
                      boxShadow: [
                        BoxShadow(
                            color: Colors.black.withValues(alpha: 0.04),
                            blurRadius: 8,
                            offset: const Offset(0, 2))
                      ],
                    ),
                    child: Row(
                      children: [
                        Container(
                          width: 36,
                          height: 36,
                          decoration: BoxDecoration(
                            color: AppColors.primary.withValues(alpha: 0.08),
                            shape: BoxShape.circle,
                          ),
                          child: const Icon(Icons.info_outline_rounded,
                              size: 18, color: AppColors.primary),
                        ),
                        const SizedBox(width: AppSpacing.sm),
                        const Expanded(
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Text('Need something else?',
                                  style: TextStyle(
                                      fontSize: 14,
                                      fontWeight: FontWeight.w700,
                                      color: AppColors.textPrimary)),
                              SizedBox(height: 3),
                              Text(
                                'If your concern doesn\'t fit these categories, please visit the main administrative office or contact campus support directly.',
                                style: TextStyle(
                                    fontSize: 12,
                                    color: AppColors.textSecondary,
                                    height: 1.4),
                              ),
                            ],
                          ),
                        ),
                      ],
                    ),
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _CategoryCard extends StatelessWidget {
  final String title;
  final String label;
  final String description;
  final IconData icon;
  final Color color;
  final VoidCallback onTap;

  const _CategoryCard({
    required this.title,
    required this.label,
    required this.description,
    required this.icon,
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
          borderRadius: BorderRadius.circular(16),
          border: Border.all(color: AppColors.divider),
          boxShadow: [
            BoxShadow(
                color: Colors.black.withValues(alpha: 0.04),
                blurRadius: 8,
                offset: const Offset(0, 2))
          ],
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Container(
              width: 44,
              height: 44,
              decoration: BoxDecoration(
                color: color.withValues(alpha: 0.12),
                borderRadius: BorderRadius.circular(12),
              ),
              child: Icon(icon, color: color, size: 22),
            ),
            const SizedBox(height: AppSpacing.sm),
            Text(label,
                style: TextStyle(
                    fontSize: 17,
                    fontWeight: FontWeight.w700,
                    color: color)),
            const SizedBox(height: 5),
            Text(description,
                style: const TextStyle(
                    fontSize: 13,
                    color: AppColors.textSecondary,
                    height: 1.4)),
            const SizedBox(height: AppSpacing.sm),
            Text('START REPORT →',
                style: TextStyle(
                    fontSize: 12,
                    fontWeight: FontWeight.w700,
                    color: color,
                    letterSpacing: 0.5)),
          ],
        ),
      ),
    );
  }
}