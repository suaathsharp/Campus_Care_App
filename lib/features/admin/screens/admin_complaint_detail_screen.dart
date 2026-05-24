import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../../../core/constants/app_colors.dart';
import '../../../core/constants/app_spacing.dart';
import '../../../core/widgets/status_chip.dart';
import '../../../models/complaint_model.dart';
import '../providers/admin_provider.dart';
import '../widgets/reporter_info_card.dart';
import '../widgets/status_update_sheet.dart';

class AdminComplaintDetailScreen extends StatelessWidget {
  final String complaintId;

  const AdminComplaintDetailScreen({
    super.key,
    required this.complaintId,
  });

  @override
  Widget build(BuildContext context) {
    // adminProvider must already exist above in tree (from AdminDashboard)
    // If navigating independently, wrap with its own provider
    return Consumer<AdminProvider>(
      builder: (context, adminProvider, _) {
        final complaint = adminProvider.getComplaintById(complaintId);

        if (complaint == null) {
          return Scaffold(
            appBar: AppBar(title: const Text('Complaint Detail')),
            body: const Center(
              child: Text('Complaint not found.'),
            ),
          );
        }

        return Scaffold(
          backgroundColor: AppColors.background,
          body: SafeArea(
            child: CustomScrollView(
              physics: const BouncingScrollPhysics(),
              slivers: [
                SliverToBoxAdapter(child: _buildAppBar(context, complaint)),

                SliverPadding(
                  padding: const EdgeInsets.all(AppSpacing.md),
                  sliver: SliverList(
                    delegate: SliverChildListDelegate([
                      // Header card
                      _buildHeaderCard(complaint),

                      const SizedBox(height: AppSpacing.md),

                      // Description
                      _buildDescriptionCard(complaint),

                      const SizedBox(height: AppSpacing.md),

                      // Media section
                      if (complaint.mediaUrls.isNotEmpty) ...[
                        _buildMediaSection(complaint),
                        const SizedBox(height: AppSpacing.md),
                      ],

                      // Status timeline
                      _buildTimelineCard(complaint),

                      const SizedBox(height: AppSpacing.md),

                      // Reporter info (with anonymous logic)
                      ReporterInfoCard(complaint: complaint),

                      const SizedBox(height: AppSpacing.md),

                      // Complaint metadata
                      _buildMetadataCard(complaint),

                      const SizedBox(height: AppSpacing.md),

                      // Activity log
                      _buildActivityLog(complaint),

                      const SizedBox(height: AppSpacing.xl),
                    ]),
                  ),
                ),
              ],
            ),
          ),

          // Bottom CTA — open status update sheet
          bottomNavigationBar: _buildBottomBar(context, complaint),
        );
      },
    );
  }

  // ── App Bar ──────────────────────────────────────────────────────
  Widget _buildAppBar(BuildContext context, ComplaintModel complaint) {
    return Padding(
      padding: const EdgeInsets.fromLTRB(
        AppSpacing.sm, AppSpacing.sm, AppSpacing.md, 0,
      ),
      child: Row(
        children: [
          IconButton(
            icon: const Icon(Icons.arrow_back_rounded, color: AppColors.primary),
            onPressed: () => Navigator.pop(context),
          ),
          const Expanded(
            child: Text(
              'Complaint Detail',
              style: TextStyle(
                fontSize: 18,
                fontWeight: FontWeight.w700,
                color: AppColors.primary,
              ),
            ),
          ),
          CircleAvatar(
            radius: 18,
            backgroundColor: AppColors.primary.withValues(alpha: 0.1),
            child: const Icon(
              Icons.admin_panel_settings_outlined,
              size: 20,
              color: AppColors.primary,
            ),
          ),
        ],
      ),
    );
  }

  // ── Header card ──────────────────────────────────────────────────
  Widget _buildHeaderCard(ComplaintModel complaint) {
    return Container(
      padding: const EdgeInsets.all(AppSpacing.md),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(16),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withValues(alpha: 0.04),
            blurRadius: 8,
            offset: const Offset(0, 2),
          ),
        ],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          // Category label
          Text(
            complaint.subCategory.toUpperCase(),
            style: TextStyle(
              fontSize: 11,
              fontWeight: FontWeight.w700,
              color: complaint.categoryColor,
              letterSpacing: 1.0,
            ),
          ),

          const SizedBox(height: 8),

          // Title + status row
          Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Container(
                width: 36,
                height: 36,
                decoration: BoxDecoration(
                  color: complaint.categoryColor.withValues(alpha: 0.12),
                  borderRadius: BorderRadius.circular(10),
                ),
                child: Icon(
                  complaint.categoryIcon,
                  size: 18,
                  color: complaint.categoryColor,
                ),
              ),
              const SizedBox(width: AppSpacing.sm),
              Expanded(
                child: Text(
                  complaint.title,
                  style: const TextStyle(
                    fontSize: 18,
                    fontWeight: FontWeight.w700,
                    color: AppColors.textPrimary,
                    height: 1.3,
                  ),
                ),
              ),
              const SizedBox(width: 8),
              StatusChip(status: complaint.status),
            ],
          ),

          const SizedBox(height: AppSpacing.sm),

          // Date + ID row
          Row(
            children: [
              const Icon(
                Icons.calendar_today_outlined,
                size: 13,
                color: AppColors.textSecondary,
              ),
              const SizedBox(width: 5),
              Text(
                complaint.formattedDate,
                style: const TextStyle(
                  fontSize: 12,
                  color: AppColors.textSecondary,
                ),
              ),
              const SizedBox(width: 12),
              const Icon(Icons.tag, size: 13, color: AppColors.textSecondary),
              const SizedBox(width: 5),
              Text(
                'ID: #${complaint.id}',
                style: const TextStyle(
                  fontSize: 12,
                  color: AppColors.textSecondary,
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }

  // ── Description card ─────────────────────────────────────────────
  Widget _buildDescriptionCard(ComplaintModel complaint) {
    return Container(
      padding: const EdgeInsets.all(AppSpacing.md),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(16),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withValues(alpha: 0.04),
            blurRadius: 8,
            offset: const Offset(0, 2),
          ),
        ],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const Text(
            'Description',
            style: TextStyle(
              fontSize: 15,
              fontWeight: FontWeight.w700,
              color: AppColors.accent,
            ),
          ),
          const SizedBox(height: AppSpacing.sm),
          Text(
            complaint.description,
            style: const TextStyle(
              fontSize: 13,
              color: AppColors.textSecondary,
              height: 1.6,
            ),
          ),
        ],
      ),
    );
  }

  // ── Media section ────────────────────────────────────────────────
  Widget _buildMediaSection(ComplaintModel complaint) {
    return Container(
      padding: const EdgeInsets.all(AppSpacing.md),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(16),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withValues(alpha: 0.04),
            blurRadius: 8,
            offset: const Offset(0, 2),
          ),
        ],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const Text(
            'Attached Media',
            style: TextStyle(
              fontSize: 15,
              fontWeight: FontWeight.w700,
              color: AppColors.accent,
            ),
          ),
          const SizedBox(height: AppSpacing.sm),
          SizedBox(
            height: 100,
            child: ListView.separated(
              scrollDirection: Axis.horizontal,
              itemCount: complaint.mediaUrls.length,
              separatorBuilder: (_, __) => const SizedBox(width: 10),
              itemBuilder: (context, index) {
                final mediaUrl = complaint.mediaUrls[index];
                final isVideo = mediaUrl.endsWith('.mp4') ||
                    mediaUrl.endsWith('.mp3');

                return Container(
                  width: 130,
                  decoration: BoxDecoration(
                    color: AppColors.background,
                    borderRadius: BorderRadius.circular(12),
                    border: Border.all(color: AppColors.divider),
                  ),
                  child: isVideo
                      ? Column(
                          mainAxisAlignment: MainAxisAlignment.center,
                          children: [
                            Icon(
                              mediaUrl.endsWith('.mp3')
                                  ? Icons.audiotrack_rounded
                                  : Icons.videocam_outlined,
                              size: 28,
                              color: AppColors.textSecondary,
                            ),
                            const SizedBox(height: 6),
                            Text(
                              mediaUrl,
                              style: const TextStyle(
                                fontSize: 10,
                                color: AppColors.textSecondary,
                              ),
                              textAlign: TextAlign.center,
                              overflow: TextOverflow.ellipsis,
                            ),
                          ],
                        )
                      : ClipRRect(
                          borderRadius: BorderRadius.circular(12),
                          child: Container(
                            color: AppColors.primary.withValues(alpha: 0.08),
                            child: const Icon(
                              Icons.image_outlined,
                              size: 36,
                              color: AppColors.primary,
                            ),
                          ),
                        ),
                );
              },
            ),
          ),
        ],
      ),
    );
  }

  // ── Status timeline ──────────────────────────────────────────────
  Widget _buildTimelineCard(ComplaintModel complaint) {
    return Container(
      padding: const EdgeInsets.all(AppSpacing.md),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(16),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withValues(alpha: 0.04),
            blurRadius: 8,
            offset: const Offset(0, 2),
          ),
        ],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const Text(
            'Status Timeline',
            style: TextStyle(
              fontSize: 15,
              fontWeight: FontWeight.w700,
              color: AppColors.accent,
            ),
          ),

          const SizedBox(height: AppSpacing.md),

          // Timeline items — reversed so newest is at top (Figma style)
          ...complaint.timeline.asMap().entries.map((entry) {
            final index = entry.key;
            final event = entry.value;
            final isLast = index == complaint.timeline.length - 1;

            return _TimelineItem(
              event: event,
              isLast: isLast,
            );
          }),
        ],
      ),
    );
  }

  // ── Metadata card ────────────────────────────────────────────────
  Widget _buildMetadataCard(ComplaintModel complaint) {
    return Container(
      padding: const EdgeInsets.all(AppSpacing.md),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(16),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withValues(alpha: 0.04),
            blurRadius: 8,
            offset: const Offset(0, 2),
          ),
        ],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const Text(
            'COMPLAINT METADATA',
            style: TextStyle(
              fontSize: 10,
              fontWeight: FontWeight.w700,
              color: AppColors.textSecondary,
              letterSpacing: 1.2,
            ),
          ),
          const SizedBox(height: AppSpacing.sm),
          _buildMetaRow('Category', complaint.category),
          _buildMetaRow('Sub-category', complaint.subCategory),
          _buildMetaRow(
            'Urgency',
            complaint.urgencyLabel,
            valueColor: complaint.urgencyColor,
            isBold: true,
          ),
          if (complaint.assignedTo != null)
            _buildMetaRow('Assigned To', complaint.assignedTo!),
          _buildMetaRow('Timeline', '24h Service Level'),
        ],
      ),
    );
  }

  Widget _buildMetaRow(
    String label,
    String value, {
    Color? valueColor,
    bool isBold = false,
  }) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 6),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          Text(
            label,
            style: const TextStyle(
              fontSize: 13,
              color: AppColors.textSecondary,
            ),
          ),
          Container(
            padding: valueColor != null
                ? const EdgeInsets.symmetric(horizontal: 10, vertical: 3)
                : EdgeInsets.zero,
            decoration: valueColor != null
                ? BoxDecoration(
                    color: valueColor.withValues(alpha: 0.12),
                    borderRadius: BorderRadius.circular(20),
                  )
                : null,
            child: Text(
              value,
              style: TextStyle(
                fontSize: 13,
                fontWeight: isBold ? FontWeight.w700 : FontWeight.w500,
                color: valueColor ?? AppColors.textPrimary,
              ),
            ),
          ),
        ],
      ),
    );
  }

  // ── Activity log ─────────────────────────────────────────────────
  Widget _buildActivityLog(ComplaintModel complaint) {
    // Get the last 2 timeline events as activity log
    final events = complaint.timeline.reversed.toList();
    final logEvents = events.take(2).toList();

    if (logEvents.isEmpty) return const SizedBox.shrink();

    return Container(
      padding: const EdgeInsets.all(AppSpacing.md),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(16),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withValues(alpha: 0.04),
            blurRadius: 8,
            offset: const Offset(0, 2),
          ),
        ],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const Text(
            'ACTIVITY LOG',
            style: TextStyle(
              fontSize: 10,
              fontWeight: FontWeight.w700,
              color: AppColors.textSecondary,
              letterSpacing: 1.2,
            ),
          ),
          const SizedBox(height: AppSpacing.sm),
          ...logEvents.map((event) => Padding(
            padding: const EdgeInsets.only(bottom: AppSpacing.sm),
            child: Row(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Container(
                  width: 10,
                  height: 10,
                  margin: const EdgeInsets.only(top: 3, right: 10),
                  decoration: BoxDecoration(
                    color: event.isActive || event.isCompleted
                        ? AppColors.primary
                        : AppColors.divider,
                    shape: BoxShape.circle,
                  ),
                ),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        event.title,
                        style: const TextStyle(
                          fontSize: 13,
                          fontWeight: FontWeight.w600,
                          color: AppColors.textPrimary,
                        ),
                      ),
                      if (event.timestamp.isNotEmpty)
                        Text(
                          event.timestamp,
                          style: const TextStyle(
                            fontSize: 11,
                            color: AppColors.textSecondary,
                          ),
                        ),
                    ],
                  ),
                ),
              ],
            ),
          )),
        ],
      ),
    );
  }

  // ── Bottom bar ───────────────────────────────────────────────────
  Widget _buildBottomBar(BuildContext context, ComplaintModel complaint) {
    return Container(
      padding: const EdgeInsets.fromLTRB(
        AppSpacing.md, AppSpacing.sm, AppSpacing.md, AppSpacing.lg,
      ),
      decoration: BoxDecoration(
        color: Colors.white,
        boxShadow: [
          BoxShadow(
            color: Colors.black.withValues(alpha: 0.06),
            blurRadius: 12,
            offset: const Offset(0, -4),
          ),
        ],
      ),
      child: SizedBox(
        width: double.infinity,
        height: 50,
        child: ElevatedButton(
          onPressed: () => _showStatusUpdateSheet(context, complaint),
          style: ElevatedButton.styleFrom(
            backgroundColor: AppColors.primary,
            foregroundColor: Colors.white,
            elevation: 0,
            shape: RoundedRectangleBorder(
              borderRadius: BorderRadius.circular(14),
            ),
          ),
          child: const Text(
            'Update Status',
            style: TextStyle(
              fontSize: 15,
              fontWeight: FontWeight.w700,
            ),
          ),
        ),
      ),
    );
  }

  void _showStatusUpdateSheet(BuildContext context, ComplaintModel complaint) {
    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      backgroundColor: Colors.transparent,
      builder: (_) => StatusUpdateSheet(complaint: complaint),
    );
  }
}

// ── Timeline Item Widget ──────────────────────────────────────────────

class _TimelineItem extends StatelessWidget {
  final TimelineEvent event;
  final bool isLast;

  const _TimelineItem({required this.event, required this.isLast});

  @override
  Widget build(BuildContext context) {
    Color dotColor;
    Color lineColor;
    Widget dotChild;

    if (event.isCompleted) {
      dotColor = AppColors.primary;
      lineColor = AppColors.primary;
      dotChild = const Icon(
        Icons.check_rounded,
        size: 12,
        color: Colors.white,
      );
    } else if (event.isActive) {
      dotColor = AppColors.primary;
      lineColor = AppColors.divider;
      dotChild = const SizedBox.shrink();
    } else {
      dotColor = AppColors.divider;
      lineColor = AppColors.divider;
      dotChild = const SizedBox.shrink();
    }

    return IntrinsicHeight(
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          // Timeline line + dot column
          SizedBox(
            width: 32,
            child: Column(
              children: [
                // Dot
                Container(
                  width: 22,
                  height: 22,
                  decoration: BoxDecoration(
                    color: dotColor,
                    shape: BoxShape.circle,
                  ),
                  child: Center(child: dotChild),
                ),
                // Connector line
                if (!isLast)
                  Expanded(
                    child: Container(
                      width: 2,
                      color: lineColor,
                      margin: const EdgeInsets.symmetric(vertical: 4),
                    ),
                  ),
              ],
            ),
          ),

          const SizedBox(width: AppSpacing.sm),

          // Content
          Expanded(
            child: Padding(
              padding: const EdgeInsets.only(bottom: AppSpacing.md),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    event.title,
                    style: TextStyle(
                      fontSize: 14,
                      fontWeight: FontWeight.w600,
                      color: event.isActive || event.isCompleted
                          ? AppColors.textPrimary
                          : AppColors.textSecondary,
                    ),
                  ),
                  const SizedBox(height: 2),
                  Text(
                    event.subtitle,
                    style: const TextStyle(
                      fontSize: 12,
                      color: AppColors.textSecondary,
                    ),
                  ),
                  if (event.timestamp.isNotEmpty) ...[
                    const SizedBox(height: 2),
                    Text(
                      event.timestamp,
                      style: const TextStyle(
                        fontSize: 11,
                        color: AppColors.textSecondary,
                      ),
                    ),
                  ],
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }
}