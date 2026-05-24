import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:image_picker/image_picker.dart';
import '../../../core/constants/app_colors.dart';
import '../../../core/constants/app_spacing.dart';
import '../../../core/utils/snackbar_utils.dart';
import '../../../providers/app_state_provider.dart';
import '../../../providers/complaint_form_provider.dart';
import '../../../models/complaint_model.dart';
import '../../../routes/app_router.dart';

class ComplaintFormScreen extends StatefulWidget {
  const ComplaintFormScreen({super.key});
  @override
  State<ComplaintFormScreen> createState() => _ComplaintFormScreenState();
}

class _ComplaintFormScreenState extends State<ComplaintFormScreen> {
  final _titleController = TextEditingController();
  final _descController = TextEditingController();
  final _picker = ImagePicker();

  @override
  void dispose() {
    _titleController.dispose();
    _descController.dispose();
    super.dispose();
  }

  Future<void> _pickImage(ComplaintFormProvider formProvider) async {
    try {
      final file = await _picker.pickImage(
          source: ImageSource.gallery, imageQuality: 70);
      if (file != null) formProvider.addMedia(file.path);
    } catch (_) {
      if (mounted) {
        SnackbarUtils.showError(context, 'Could not access gallery.');
      }
    }
  }

  Future<void> _pickVideo(ComplaintFormProvider formProvider) async {
    try {
      final file =
          await _picker.pickVideo(source: ImageSource.gallery);
      if (file != null) formProvider.addMedia(file.path);
    } catch (_) {
      if (mounted) {
        SnackbarUtils.showError(context, 'Could not access gallery.');
      }
    }
  }

  Future<void> _handleSubmit(
    ComplaintFormProvider formProvider,
    AppStateProvider appState,
  ) async {
    formProvider.setTitle(_titleController.text);
    formProvider.setDescription(_descController.text);

    final error = formProvider.validate();
    if (error != null) {
      SnackbarUtils.showError(context, error);
      return;
    }

    formProvider.setSubmitting(true);
    await Future.delayed(const Duration(milliseconds: 800));

    appState.submitComplaint(
      title: formProvider.effectiveTitle,
      description: _descController.text.trim(),
      category: formProvider.category,
      subCategory: formProvider.subCategory,
      isAnonymous: formProvider.isAnonymous,
      mediaUrls: formProvider.mediaPaths,
      roomNumber: formProvider.roomNumber,
      hostelBlock: formProvider.hostelBlock,
      foodItem: formProvider.foodItem,
      incidentDate: formProvider.incidentDate,
      incidentLocation: formProvider.incidentLocation,
      receivers: formProvider.selectedReceivers,
      urgencyOverride: formProvider.urgency,
    );

    formProvider.reset();
    formProvider.setSubmitting(false);

    if (!mounted) return;

    SnackbarUtils.showSuccess(
        context, 'Complaint submitted successfully!');

    // Navigate to detail screen
    Navigator.pushNamedAndRemoveUntil(
      context,
      AppRouter.home,
      (route) => false,
    );
  }

  @override
  Widget build(BuildContext context) {
    return Consumer2<ComplaintFormProvider, AppStateProvider>(
      builder: (context, formProvider, appState, _) {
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
                  child: SingleChildScrollView(
                    padding: const EdgeInsets.all(AppSpacing.md),
                    physics: const BouncingScrollPhysics(),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        const Text('New Complaint',
                            style: TextStyle(
                                fontSize: 24,
                                fontWeight: FontWeight.w800,
                                color: AppColors.textPrimary)),
                        const SizedBox(height: 4),
                        const Text(
                            'Submit your concerns directly to the administration.',
                            style: TextStyle(
                                fontSize: 13,
                                color: AppColors.textSecondary)),

                        const SizedBox(height: AppSpacing.lg),

                        // Category-Specific Form Sections
                        if (formProvider.isHostelCategory) 
                          _HostelFormSection(formProvider: formProvider)
                        else if (formProvider.isCanteenCategory)
                          _CanteenFormSection(formProvider: formProvider)
                        else if (formProvider.isBehaviorCategory)
                          _BehaviorFormSection(formProvider: formProvider),

                        const SizedBox(height: AppSpacing.md),

                        // Common: Title (if required or custom)
                        if (formProvider.isTitleRequired || formProvider.isBehaviorCategory) ...[
                          _buildSectionLabel('Complaint Title *'),
                          const SizedBox(height: AppSpacing.xs),
                          TextFormField(
                            controller: _titleController,
                            onChanged: formProvider.setTitle,
                            style: const TextStyle(
                                fontSize: 14, color: AppColors.textPrimary),
                            decoration: _fieldDeco(hint: 'Enter a specific title'),
                          ),
                          const SizedBox(height: AppSpacing.md),
                        ],

                        // Common: Description
                        _buildSectionLabel('Detailed Description *'),
                        const SizedBox(height: AppSpacing.xs),
                        TextFormField(
                          controller: _descController,
                          onChanged: formProvider.setDescription,
                          maxLines: 5,
                          style: const TextStyle(
                              fontSize: 14, color: AppColors.textPrimary),
                          decoration: _fieldDeco(
                              hint: 'Provide details about the issue...'),
                        ),

                        const SizedBox(height: AppSpacing.md),

                        // Anonymous toggle (Behavior only)
                        if (formProvider.isBehaviorCategory) ...[
                          _AnonymousToggle(formProvider: formProvider),
                          const SizedBox(height: AppSpacing.md),
                        ],

                        // Media upload
                        _buildSectionLabel('Upload Media (Photos/Videos)'),
                        const SizedBox(height: AppSpacing.xs),
                        Row(
                          children: [
                            Expanded(
                              child: _MediaButton(
                                icon: Icons.image_outlined,
                                label: 'Add Photos',
                                onTap: () => _pickImage(formProvider),
                              ),
                            ),
                            const SizedBox(width: AppSpacing.sm),
                            Expanded(
                              child: _MediaButton(
                                icon: Icons.videocam_outlined,
                                label: 'Add Video',
                                onTap: () => _pickVideo(formProvider),
                              ),
                            ),
                          ],
                        ),

                        // Media preview
                        if (formProvider.mediaPaths.isNotEmpty) ...[
                          const SizedBox(height: AppSpacing.sm),
                          _MediaPreview(
                            paths: formProvider.mediaPaths,
                            onRemove: formProvider.removeMedia,
                          ),
                        ],

                        const SizedBox(height: AppSpacing.xl),
                      ],
                    ),
                  ),
                ),

                // Submit button
                Container(
                  padding: const EdgeInsets.fromLTRB(
                      AppSpacing.md, AppSpacing.sm, AppSpacing.md, AppSpacing.lg),
                  decoration: BoxDecoration(
                    color: Colors.white,
                    boxShadow: [
                      BoxShadow(
                          color: Colors.black.withValues(alpha: 0.06),
                          blurRadius: 12,
                          offset: const Offset(0, -4)),
                    ],
                  ),
                  child: SizedBox(
                    width: double.infinity,
                    height: 52,
                    child: ElevatedButton.icon(
                      onPressed: formProvider.isSubmitting
                          ? null
                          : () => _handleSubmit(formProvider, appState),
                      style: ElevatedButton.styleFrom(
                        backgroundColor: AppColors.primary,
                        foregroundColor: Colors.white,
                        elevation: 0,
                        shape: RoundedRectangleBorder(
                            borderRadius: BorderRadius.circular(14)),
                      ),
                      icon: formProvider.isSubmitting
                          ? const SizedBox(
                              width: 18,
                              height: 18,
                              child: CircularProgressIndicator(
                                  color: Colors.white, strokeWidth: 2))
                          : const Icon(Icons.send_rounded, size: 18),
                      label: Text(
                        formProvider.isSubmitting
                            ? 'Submitting...'
                            : 'Submit Complaint',
                        style: const TextStyle(
                            fontSize: 15, fontWeight: FontWeight.w700),
                      ),
                    ),
                  ),
                ),
              ],
            ),
          ),
        );
      },
    );
  }

  Widget _buildSectionLabel(String label) => Text(
        label,
        style: const TextStyle(
            fontSize: 12,
            fontWeight: FontWeight.w700,
            color: AppColors.textSecondary,
            letterSpacing: 0.5),
      );

  InputDecoration _fieldDeco({required String hint}) => InputDecoration(
        hintText: hint,
        hintStyle: TextStyle(
            color: AppColors.textSecondary.withValues(alpha: 0.6), fontSize: 13),
        filled: true,
        fillColor: Colors.white,
        contentPadding: const EdgeInsets.all(AppSpacing.md),
        border: OutlineInputBorder(
            borderRadius: BorderRadius.circular(12),
            borderSide: const BorderSide(color: AppColors.divider)),
        enabledBorder: OutlineInputBorder(
            borderRadius: BorderRadius.circular(12),
            borderSide: const BorderSide(color: AppColors.divider)),
        focusedBorder: OutlineInputBorder(
            borderRadius: BorderRadius.circular(12),
            borderSide:
                const BorderSide(color: AppColors.primary, width: 1.5)),
      );
}

// ── Hostel Specific Section ──────────────────────────────────────────

class _HostelFormSection extends StatelessWidget {
  final ComplaintFormProvider formProvider;
  const _HostelFormSection({required this.formProvider});

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Row(
          children: [
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  const Text('Room Number *', style: _labelStyle),
                  const SizedBox(height: 8),
                  TextFormField(
                    onChanged: formProvider.setRoomNumber,
                    decoration: _fieldDeco(hint: 'e.g. 402'),
                    keyboardType: TextInputType.number,
                  ),
                ],
              ),
            ),
            const SizedBox(width: 16),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  const Text('Hostel Block *', style: _labelStyle),
                  const SizedBox(height: 8),
                  TextFormField(
                    onChanged: formProvider.setHostelBlock,
                    decoration: _fieldDeco(hint: 'e.g. Block C'),
                  ),
                ],
              ),
            ),
          ],
        ),
        const SizedBox(height: 16),
        const Text('Urgency Level', style: _labelStyle),
        const SizedBox(height: 8),
        Row(
          children: ComplaintUrgency.values.map((urgency) {
            final isSelected = formProvider.urgency == urgency;
            Color color = AppColors.primary;
            switch (urgency) {
              case ComplaintUrgency.high: color = AppColors.error; break;
              case ComplaintUrgency.medium: color = AppColors.statusPending; break;
              case ComplaintUrgency.low: color = AppColors.statusCompleted; break;
            }
            return Expanded(
              child: GestureDetector(
                onTap: () => formProvider.setUrgency(urgency),
                child: Container(
                  margin: EdgeInsets.only(right: urgency == ComplaintUrgency.high ? 0 : 8),
                  padding: const EdgeInsets.symmetric(vertical: 10),
                  decoration: BoxDecoration(
                    color: isSelected ? color.withValues(alpha: 0.1) : Colors.white,
                    borderRadius: BorderRadius.circular(10),
                    border: Border.all(color: isSelected ? color : AppColors.divider),
                  ),
                  child: Center(
                    child: Text(
                      urgency.name.toUpperCase(),
                      style: TextStyle(
                        fontSize: 10,
                        fontWeight: FontWeight.w700,
                        color: isSelected ? color : AppColors.textSecondary,
                      ),
                    ),
                  ),
                ),
              ),
            );
          }).toList(),
        ),
      ],
    );
  }
}

// ── Canteen Specific Section ─────────────────────────────────────────

class _CanteenFormSection extends StatelessWidget {
  final ComplaintFormProvider formProvider;
  const _CanteenFormSection({required this.formProvider});

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        const Text('Food Item Name *', style: _labelStyle),
        const SizedBox(height: 8),
        TextFormField(
          onChanged: formProvider.setFoodItem,
          decoration: _fieldDeco(hint: 'e.g. Morning Breakfast Bread'),
        ),
        const SizedBox(height: 16),
        const Text('Send Complaint To (Multi-Select) *', style: _labelStyle),
        const SizedBox(height: 8),
        _MultiSelectTargets(
          options: const ['Canteen Owner', 'Food Society Leader', 'Management/Admin'],
          selected: formProvider.selectedReceivers,
          onToggle: formProvider.toggleReceiver,
        ),
      ],
    );
  }
}

// ── Behavior Specific Section ────────────────────────────────────────

class _BehaviorFormSection extends StatelessWidget {
  final ComplaintFormProvider formProvider;
  const _BehaviorFormSection({required this.formProvider});

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        const Text('Incident Location *', style: _labelStyle),
        const SizedBox(height: 8),
        TextFormField(
          onChanged: formProvider.setIncidentLocation,
          decoration: _fieldDeco(hint: 'e.g. Library 2nd Floor'),
        ),
        const SizedBox(height: 16),
        const Text('Select Target Authorities (Multi-Select) *', style: _labelStyle),
        const SizedBox(height: 8),
        _MultiSelectTargets(
          options: const ['Student President', 'Registrar', 'Chairman', 'Management'],
          selected: formProvider.selectedReceivers,
          onToggle: formProvider.toggleReceiver,
        ),
      ],
    );
  }
}

// ── Helper UI Components ─────────────────────────────────────────────

class _MultiSelectTargets extends StatelessWidget {
  final List<String> options;
  final List<String> selected;
  final Function(String) onToggle;

  const _MultiSelectTargets({
    required this.options,
    required this.selected,
    required this.onToggle,
  });

  @override
  Widget build(BuildContext context) {
    return Wrap(
      spacing: 8,
      runSpacing: 8,
      children: options.map((option) {
        final isSelected = selected.contains(option);
        return GestureDetector(
          onTap: () => onToggle(option),
          child: AnimatedContainer(
            duration: const Duration(milliseconds: 200),
            padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 10),
            decoration: BoxDecoration(
              color: isSelected ? AppColors.primary : Colors.white,
              borderRadius: BorderRadius.circular(20),
              border: Border.all(color: isSelected ? AppColors.primary : AppColors.divider),
              boxShadow: isSelected ? [
                BoxShadow(
                  color: AppColors.primary.withValues(alpha: 0.3),
                  blurRadius: 8,
                  offset: const Offset(0, 3),
                )
              ] : [],
            ),
            child: Row(
              mainAxisSize: MainAxisSize.min,
              children: [
                if (isSelected) 
                  const Padding(
                    padding: EdgeInsets.only(right: 6),
                    child: Icon(Icons.check_circle_rounded, size: 14, color: Colors.white),
                  ),
                Text(
                  option,
                  style: TextStyle(
                    fontSize: 12,
                    fontWeight: isSelected ? FontWeight.w700 : FontWeight.w500,
                    color: isSelected ? Colors.white : AppColors.textPrimary,
                  ),
                ),
              ],
            ),
          ),
        );
      }).toList(),
    );
  }
}

const _labelStyle = TextStyle(
  fontSize: 12,
  fontWeight: FontWeight.w700,
  color: AppColors.textSecondary,
  letterSpacing: 0.5,
);

InputDecoration _fieldDeco({required String hint}) => InputDecoration(
      hintText: hint,
      hintStyle: TextStyle(
          color: AppColors.textSecondary.withValues(alpha: 0.6), fontSize: 13),
      filled: true,
      fillColor: Colors.white,
      contentPadding: const EdgeInsets.all(AppSpacing.md),
      border: OutlineInputBorder(
          borderRadius: BorderRadius.circular(12),
          borderSide: const BorderSide(color: AppColors.divider)),
      enabledBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(12),
          borderSide: const BorderSide(color: AppColors.divider)),
      focusedBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(12),
          borderSide:
              const BorderSide(color: AppColors.primary, width: 1.5)),
    );

// ── Shared UI Widgets (Original) ───────────────────────────────────

class _AnonymousToggle extends StatelessWidget {
  final ComplaintFormProvider formProvider;
  const _AnonymousToggle({required this.formProvider});

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(
          horizontal: AppSpacing.md, vertical: AppSpacing.sm),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(14),
        border: Border.all(color: AppColors.divider),
      ),
      child: Row(
        children: [
          const Icon(Icons.visibility_off_outlined,
              size: 22, color: AppColors.textSecondary),
          const SizedBox(width: AppSpacing.sm),
          const Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text('Report Anonymously',
                    style: TextStyle(
                        fontSize: 14,
                        fontWeight: FontWeight.w700,
                        color: AppColors.textPrimary)),
                Text('Hide your identity from public records',
                    style: TextStyle(
                        fontSize: 11, color: AppColors.textSecondary)),
              ],
            ),
          ),
          Switch(
            value: formProvider.isAnonymous,
            onChanged: formProvider.toggleAnonymous,
            activeThumbColor: AppColors.primary,
          ),
        ],
      ),
    );
  }
}

class _MediaButton extends StatelessWidget {
  final IconData icon;
  final String label;
  final VoidCallback onTap;
  const _MediaButton(
      {required this.icon, required this.label, required this.onTap});

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: onTap,
      child: Container(
        padding: const EdgeInsets.symmetric(vertical: 20),
        decoration: BoxDecoration(
          color: Colors.white,
          borderRadius: BorderRadius.circular(12),
          border: Border.all(
              color: AppColors.divider,
              style: BorderStyle.solid,
              width: 1.5),
        ),
        child: Column(
          children: [
            Icon(icon, size: 28, color: AppColors.textSecondary),
            const SizedBox(height: 6),
            Text(label,
                style: const TextStyle(
                    fontSize: 12, color: AppColors.textSecondary)),
          ],
        ),
      ),
    );
  }
}

class _MediaPreview extends StatelessWidget {
  final List<String> paths;
  final Function(String) onRemove;
  const _MediaPreview({required this.paths, required this.onRemove});

  @override
  Widget build(BuildContext context) {
    return Wrap(
      spacing: 8,
      runSpacing: 8,
      children: paths.map((path) {
        final isVideo = path.endsWith('.mp4') || path.endsWith('.mov');
        return Stack(
          children: [
            Container(
              width: 80,
              height: 80,
              decoration: BoxDecoration(
                color: AppColors.primary.withValues(alpha: 0.08),
                borderRadius: BorderRadius.circular(10),
                border: Border.all(color: AppColors.divider),
              ),
              child: Icon(
                isVideo ? Icons.videocam_rounded : Icons.image_rounded,
                color: AppColors.primary,
                size: 32,
              ),
            ),
            Positioned(
              top: 0,
              right: 0,
              child: GestureDetector(
                onTap: () => onRemove(path),
                child: Container(
                  width: 20,
                  height: 20,
                  decoration: const BoxDecoration(
                    color: AppColors.error,
                    shape: BoxShape.circle,
                  ),
                  child: const Icon(Icons.close_rounded,
                      size: 12, color: Colors.white),
                ),
              ),
            ),
          ],
        );
      }).toList(),
    );
  }
}
