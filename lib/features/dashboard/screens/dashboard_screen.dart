import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../../../core/constants/app_colors.dart';
import '../../../core/constants/app_spacing.dart';
import '../../../providers/app_state_provider.dart';
import '../../../routes/app_router.dart';
import '../widgets/recent_complaints_section.dart';
import '../widgets/category_section.dart';
import '../widgets/stats_row.dart';
import '../../../data/category_data.dart';

class DashboardScreen extends StatelessWidget {
  const DashboardScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return Consumer<AppStateProvider>(
      builder: (context, appState, _) {
        final user = appState.currentUser;
        if (user == null) return const SizedBox.shrink();

        return Scaffold(
          backgroundColor: AppColors.background,
          body: SafeArea(
            child: CustomScrollView(
              physics: const BouncingScrollPhysics(),
              slivers: [
                SliverToBoxAdapter(child: _buildAppBar(context, appState)),
                SliverPadding(
                  padding: const EdgeInsets.symmetric(
                      horizontal: AppSpacing.md),
                  sliver: SliverList(
                    delegate: SliverChildListDelegate([
                      const SizedBox(height: AppSpacing.md),

                      // Welcome
                      RichText(
                        text: TextSpan(
                          style: const TextStyle(
                              fontSize: 20,
                              fontWeight: FontWeight.w700,
                              color: AppColors.textPrimary),
                          children: [
                            TextSpan(
                                text: 'Welcome back, ${user.firstName} '),
                            const TextSpan(text: '👋'),
                          ],
                        ),
                      ),
                      const SizedBox(height: 4),
                      const Text(
                          "Here's an overview of your campus welfare status.",
                          style: TextStyle(
                              fontSize: 13,
                              color: AppColors.textSecondary)),

                      const SizedBox(height: AppSpacing.md),

                      // Report CTA
                      SizedBox(
                        width: double.infinity,
                        height: 48,
                        child: ElevatedButton.icon(
                          onPressed: () => Navigator.pushNamed(
                              context, AppRouter.category),
                          style: ElevatedButton.styleFrom(
                            backgroundColor: AppColors.primary,
                            foregroundColor: Colors.white,
                            elevation: 0,
                            shape: RoundedRectangleBorder(
                                borderRadius: BorderRadius.circular(12)),
                          ),
                          icon: const Icon(
                              Icons.add_circle_outline_rounded,
                              size: 20),
                          label: const Text('Report New Complaint',
                              style: TextStyle(
                                  fontSize: 14,
                                  fontWeight: FontWeight.w600)),
                        ),
                      ),

                      const SizedBox(height: AppSpacing.lg),

                      const Text('Report a Concern',
                          style: TextStyle(
                              fontSize: 16,
                              fontWeight: FontWeight.w700,
                              color: AppColors.textPrimary)),
                      const SizedBox(height: AppSpacing.sm),

                      // Category cards — navigate with ComplaintFormProvider
                      CategorySection(categories: CategoryData.categories),

                      const SizedBox(height: AppSpacing.md),

                      // Recent complaints
                      RecentComplaintsSection(
                        complaints: appState.recentComplaints,
                        onViewAll: () {
                          appState.setComplaintStatusFilter(null);
                          appState.setNavigationIndex(1); // Track tab
                        },
                      ),

                      const SizedBox(height: AppSpacing.md),

                      // Dynamic stats
                      StatsRow(
                        pending: appState.pendingCount,
                        inProgress: appState.inProgressCount,
                        completed: appState.completedCount,
                      ),

                      const SizedBox(height: AppSpacing.xl),
                    ]),
                  ),
                ),
              ],
            ),
          ),
        );
      },
    );
  }

  Widget _buildAppBar(BuildContext context, AppStateProvider appState) {
    return Padding(
      padding: const EdgeInsets.fromLTRB(
          AppSpacing.md, AppSpacing.sm, AppSpacing.md, 0),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          const Row(
            children: [
              Icon(Icons.campaign_rounded,
                  color: AppColors.primary, size: 22),
              SizedBox(width: 8),
              Text('CampusCare',
                  style: TextStyle(
                      fontSize: 20,
                      fontWeight: FontWeight.w700,
                      color: AppColors.primary)),
            ],
          ),
          // Notification badge
          Stack(
            children: [
              IconButton(
                icon: const Icon(Icons.notifications_outlined,
                    color: AppColors.textSecondary),
                onPressed: () =>
                    Navigator.pushNamed(context, AppRouter.notifications),
              ),
              if (appState.unreadCount > 0)
                Positioned(
                  right: 8,
                  top: 8,
                  child: Container(
                    width: 16,
                    height: 16,
                    decoration: const BoxDecoration(
                        color: AppColors.error, shape: BoxShape.circle),
                    child: Text(
                      appState.unreadCount.toString(),
                      style: const TextStyle(
                          fontSize: 9,
                          color: Colors.white,
                          fontWeight: FontWeight.w700),
                      textAlign: TextAlign.center,
                    ),
                  ),
                ),
            ],
          ),
        ],
      ),
    );
  }
}