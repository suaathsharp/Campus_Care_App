import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../../../core/constants/app_colors.dart';
import '../../../core/constants/app_spacing.dart';
import '../../../core/widgets/empty_state_widget.dart';
import '../../../routes/app_router.dart';
import '../../../core/utils/export_utils.dart';
import '../../../models/complaint_model.dart';
import '../providers/admin_provider.dart';
import '../widgets/admin_stat_card.dart';
import '../widgets/admin_complaint_card.dart';
import '../widgets/complaint_filter_bar.dart';

class AdminDashboardScreen extends StatelessWidget {
  const AdminDashboardScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return const _AdminDashboardContent();
  }
}

class _AdminDashboardContent extends StatefulWidget {
  const _AdminDashboardContent();

  @override
  State<_AdminDashboardContent> createState() => _AdminDashboardContentState();
}

class _AdminDashboardContentState extends State<_AdminDashboardContent> {
  bool _isSearching = false;
  final TextEditingController _searchController = TextEditingController();

  @override
  void dispose() {
    _searchController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColors.background,
      body: SafeArea(
        child: CustomScrollView(
          physics: const BouncingScrollPhysics(),
          slivers: [
            // App bar
            SliverToBoxAdapter(child: _buildAppBar(context)),

            // Search Bar (Visible when _isSearching is true)
            if (_isSearching)
              SliverToBoxAdapter(child: _buildSearchBar()),

            // Stats section
            SliverToBoxAdapter(child: _buildStatsSection()),

            // Global feed header
            SliverToBoxAdapter(child: _buildFeedHeader()),

            // Filter bar
            const SliverToBoxAdapter(
              child: Padding(
                padding: EdgeInsets.only(bottom: AppSpacing.sm),
                child: ComplaintFilterBar(),
              ),
            ),

            // Complaint list
            SliverToBoxAdapter(child: _buildComplaintList(context)),

            const SliverToBoxAdapter(
              child: SizedBox(height: AppSpacing.xl),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildAppBar(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.fromLTRB(
        AppSpacing.md, AppSpacing.sm, AppSpacing.md, 0,
      ),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          // Logo
          const Row(
            children: [
              Icon(
                Icons.campaign_rounded,
                color: AppColors.primary,
                size: 22,
              ),
              SizedBox(width: 8),
              Text(
                'CampusCare',
                style: TextStyle(
                  fontSize: 20,
                  fontWeight: FontWeight.w700,
                  color: AppColors.primary,
                ),
              ),
            ],
          ),

          // Action icons
          Row(
            children: [
              IconButton(
                icon: const Icon(
                  Icons.file_download_outlined,
                  color: AppColors.textSecondary,
                ),
                tooltip: 'Export CSV',
                onPressed: () {
                  final adminProvider = context.read<AdminProvider>();
                  ExportUtils.exportComplaints(
                    context,
                    adminProvider.allComplaints,
                    filterCategory: adminProvider.selectedCategory,
                  );
                },
              ),
              IconButton(
                icon: Icon(
                  _isSearching ? Icons.close_rounded : Icons.search_rounded,
                  color: _isSearching ? AppColors.error : AppColors.textSecondary,
                ),
                onPressed: () {
                  setState(() {
                    _isSearching = !_isSearching;
                    if (!_isSearching) {
                      _searchController.clear();
                      context.read<AdminProvider>().setSearchQuery('');
                    }
                  });
                },
              ),
              // Admin avatar
              GestureDetector(
                onTap: () => Navigator.pushNamed(
                  context,
                  AppRouter.adminProfile,
                ),
                child: CircleAvatar(
                  radius: 18,
                  backgroundColor: AppColors.primary.withValues(alpha: 0.1),
                  child: const Icon(
                    Icons.admin_panel_settings_outlined,
                    size: 20,
                    color: AppColors.primary,
                  ),
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }

  Widget _buildSearchBar() {
    return Padding(
      padding: const EdgeInsets.fromLTRB(AppSpacing.md, AppSpacing.sm, AppSpacing.md, 0),
      child: TextField(
        controller: _searchController,
        autofocus: true,
        style: const TextStyle(fontSize: 14, color: AppColors.textPrimary),
        onChanged: (value) => context.read<AdminProvider>().setSearchQuery(value),
        decoration: InputDecoration(
          hintText: 'Search by title, room, name, or status...',
          hintStyle: TextStyle(color: AppColors.textSecondary.withValues(alpha: 0.6)),
          prefixIcon: const Icon(Icons.search_rounded, size: 20, color: AppColors.primary),
          filled: true,
          fillColor: Colors.white,
          contentPadding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
          border: OutlineInputBorder(
            borderRadius: BorderRadius.circular(12),
            borderSide: const BorderSide(color: AppColors.divider),
          ),
          enabledBorder: OutlineInputBorder(
            borderRadius: BorderRadius.circular(12),
            borderSide: const BorderSide(color: AppColors.divider),
          ),
          focusedBorder: OutlineInputBorder(
            borderRadius: BorderRadius.circular(12),
            borderSide: const BorderSide(color: AppColors.primary, width: 1.5),
          ),
        ),
      ),
    );
  }

  Widget _buildStatsSection() {
    return Consumer<AdminProvider>(
      builder: (context, adminProvider, _) {
        return Padding(
          padding: const EdgeInsets.all(AppSpacing.md),
          child: Column(
            children: [
              // Total complaints card
              AdminStatCard(
                label: 'Total Complaints',
                value: adminProvider.allComplaints.length.toString(),
                subtitle: '↗ 8% from last month',
                icon: Icons.description_outlined,
                iconColor: AppColors.primary,
                iconBgColor: AppColors.primary.withValues(alpha: 0.10),
                onTap: () {
                  adminProvider.setStatusFilter(null);
                  adminProvider.setCategoryFilter('All');
                },
              ),

              const SizedBox(height: AppSpacing.sm),

              // Pending review card
              AdminStatCard(
                label: 'Pending Review',
                value: adminProvider.pendingCount.toString(),
                subtitle: '${adminProvider.pendingCount > 3 ? adminProvider.pendingCount - 3 : adminProvider.pendingCount} high priority items',
                icon: Icons.pending_actions_rounded,
                iconColor: AppColors.statusPending,
                iconBgColor: AppColors.statusPending.withValues(alpha: 0.10),
                onTap: () => adminProvider.setStatusFilter(ComplaintStatus.pending),
              ),

              const SizedBox(height: AppSpacing.sm),

              // Resolved this week card
              AdminStatCard(
                label: 'Resolved This Week',
                value: adminProvider.completedCount.toString(),
                subtitle: 'Average resolution: 2.4 days',
                icon: Icons.check_circle_outline_rounded,
                iconColor: AppColors.statusCompleted,
                iconBgColor: AppColors.statusCompleted.withValues(alpha: 0.10),
                onTap: () => adminProvider.setStatusFilter(ComplaintStatus.completed),
              ),
            ],
          ),
        );
      },
    );
  }

  Widget _buildFeedHeader() {
    return Padding(
      padding: const EdgeInsets.fromLTRB(
        AppSpacing.md, 0, AppSpacing.md, AppSpacing.sm,
      ),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          const Text(
            'Global Feed',
            style: TextStyle(
              fontSize: 18,
              fontWeight: FontWeight.w700,
              color: AppColors.textPrimary,
            ),
          ),
          Consumer<AdminProvider>(
            builder: (context, adminProvider, _) {
              final hasFilters = adminProvider.selectedCategory != 'All' ||
                  adminProvider.selectedStatus != null;
              return hasFilters
                  ? GestureDetector(
                      onTap: adminProvider.clearFilters,
                      child: const Text(
                        'Clear Filters',
                        style: TextStyle(
                          fontSize: 12,
                          color: AppColors.error,
                          fontWeight: FontWeight.w600,
                        ),
                      ),
                    )
                  : const SizedBox.shrink();
            },
          ),
        ],
      ),
    );
  }

  Widget _buildComplaintList(BuildContext context) {
    return Consumer<AdminProvider>(
      builder: (context, adminProvider, _) {
        final complaints = adminProvider.filteredComplaints;

        if (complaints.isEmpty) {
          return const Padding(
            padding: EdgeInsets.only(top: 48),
            child: EmptyStateWidget(
              icon: Icons.inbox_outlined,
              title: 'No Complaints Found',
              subtitle: 'Try adjusting your filters to see more complaints.',
            ),
          );
        }

        return Padding(
          padding: const EdgeInsets.symmetric(horizontal: AppSpacing.md),
          child: Column(
            children: [
              ...complaints.map((complaint) => Padding(
                padding: const EdgeInsets.only(bottom: AppSpacing.sm),
                child: AdminComplaintCard(
                  complaint: complaint,
                  onTap: () {
                    Navigator.pushNamed(
                      context,
                      AppRouter.adminComplaintDetail,
                      arguments: complaint.id,
                    );
                  },
                ),
              )),

              // Load more placeholder
              Padding(
                padding: const EdgeInsets.only(top: AppSpacing.sm),
                child: OutlinedButton(
                  onPressed: () {
                    // Load more — Firebase pagination later
                  },
                  style: OutlinedButton.styleFrom(
                    foregroundColor: AppColors.textSecondary,
                    side: const BorderSide(color: AppColors.divider),
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(12),
                    ),
                    padding: const EdgeInsets.symmetric(
                      horizontal: 24,
                      vertical: 12,
                    ),
                  ),
                  child: const Text(
                    'Load More Complaints',
                    style: TextStyle(fontSize: 13, fontWeight: FontWeight.w600),
                  ),
                ),
              ),
            ],
          ),
        );
      },
    );
  }
}