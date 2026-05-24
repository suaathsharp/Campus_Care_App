import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../../../core/constants/app_colors.dart';
import '../../../core/constants/app_spacing.dart';
import '../../../core/utils/snackbar_utils.dart';
import '../../../providers/app_state_provider.dart';

class WorkerAssignmentSheet extends StatefulWidget {
  final String complaintId;
  const WorkerAssignmentSheet({super.key, required this.complaintId});

  @override
  State<WorkerAssignmentSheet> createState() => _WorkerAssignmentSheetState();
}

class _WorkerAssignmentSheetState extends State<WorkerAssignmentSheet> {
  final _workerNameController = TextEditingController();
  final _deptController = TextEditingController();
  final _visitController = TextEditingController();
  final _notesController = TextEditingController();
  bool _isAssigning = false;

  static const List<String> _departments = [
    'Plumbing Department',
    'Electrical Department',
    'Housekeeping',
    'Maintenance Team',
    'Canteen Management',
    'Security Department',
    'Dean of Housing',
  ];

  String _selectedDept = 'Maintenance Team';

  @override
  void initState() {
    super.initState();
    _deptController.text = _selectedDept;
  }

  @override
  void dispose() {
    _workerNameController.dispose();
    _deptController.dispose();
    _visitController.dispose();
    _notesController.dispose();
    super.dispose();
  }

  Future<void> _assign() async {
    if (_workerNameController.text.trim().isEmpty) {
      SnackbarUtils.showError(context, 'Worker name is required.');
      return;
    }
    if (_visitController.text.trim().isEmpty) {
      SnackbarUtils.showError(context, 'Expected visit time is required.');
      return;
    }

    setState(() => _isAssigning = true);
    await Future.delayed(const Duration(milliseconds: 600));

    if (!mounted) return;

    context.read<AppStateProvider>().assignWorker(
      widget.complaintId,
      workerName: _workerNameController.text.trim(),
      department: _selectedDept,
      expectedVisit: _visitController.text.trim(),
      notes: _notesController.text.trim(),
    );

    setState(() => _isAssigning = false);
    Navigator.pop(context, true);
    SnackbarUtils.showSuccess(context, 'Worker assigned successfully!');
  }

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: EdgeInsets.only(
          bottom: MediaQuery.of(context).viewInsets.bottom),
      child: Container(
        padding: const EdgeInsets.all(AppSpacing.lg),
        decoration: const BoxDecoration(
          color: Colors.white,
          borderRadius: BorderRadius.vertical(top: Radius.circular(24)),
        ),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Center(
              child: Container(
                width: 40,
                height: 4,
                decoration: BoxDecoration(
                    color: AppColors.divider,
                    borderRadius: BorderRadius.circular(2)),
              ),
            ),
            const SizedBox(height: AppSpacing.md),
            const Text('Assign Worker',
                style: TextStyle(
                    fontSize: 18,
                    fontWeight: FontWeight.w700,
                    color: AppColors.textPrimary)),
            const SizedBox(height: AppSpacing.lg),
            _buildLabel('Worker Name *'),
            const SizedBox(height: AppSpacing.xs),
            _buildTextField(_workerNameController, 'e.g. Mr. Sharma'),
            const SizedBox(height: AppSpacing.md),
            _buildLabel('Department'),
            const SizedBox(height: AppSpacing.xs),
            _buildDeptDropdown(),
            const SizedBox(height: AppSpacing.md),
            _buildLabel('Expected Visit Time *'),
            const SizedBox(height: AppSpacing.xs),
            _buildTextField(
                _visitController, 'e.g. Tomorrow morning 9AM'),
            const SizedBox(height: AppSpacing.md),
            _buildLabel('Notes for Worker'),
            const SizedBox(height: AppSpacing.xs),
            _buildTextField(_notesController,
                'e.g. Check the motor in room 402', maxLines: 3),
            const SizedBox(height: AppSpacing.lg),
            SizedBox(
              width: double.infinity,
              height: 50,
              child: ElevatedButton(
                onPressed: _isAssigning ? null : _assign,
                style: ElevatedButton.styleFrom(
                  backgroundColor: AppColors.primary,
                  foregroundColor: Colors.white,
                  elevation: 0,
                  shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(14)),
                ),
                child: _isAssigning
                    ? const SizedBox(
                        width: 22,
                        height: 22,
                        child: CircularProgressIndicator(
                            color: Colors.white, strokeWidth: 2.5))
                    : const Text('Assign Worker',
                        style: TextStyle(
                            fontSize: 15,
                            fontWeight: FontWeight.w700)),
              ),
            ),
            const SizedBox(height: AppSpacing.sm),
          ],
        ),
      ),
    );
  }

  Widget _buildLabel(String label) => Text(label,
      style: const TextStyle(
          fontSize: 12,
          fontWeight: FontWeight.w600,
          color: AppColors.textSecondary));

  Widget _buildTextField(TextEditingController ctrl, String hint,
      {int maxLines = 1}) {
    return TextField(
      controller: ctrl,
      maxLines: maxLines,
      style: const TextStyle(fontSize: 14, color: AppColors.textPrimary),
      decoration: InputDecoration(
        hintText: hint,
        hintStyle: TextStyle(
            color: AppColors.textSecondary.withValues(alpha: 0.6), fontSize: 13),
        filled: true,
        fillColor: AppColors.background,
        contentPadding: const EdgeInsets.all(AppSpacing.sm),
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
      ),
    );
  }

  Widget _buildDeptDropdown() {
    return Container(
      decoration: BoxDecoration(
        color: AppColors.background,
        borderRadius: BorderRadius.circular(12),
        border: Border.all(color: AppColors.divider),
      ),
      padding: const EdgeInsets.symmetric(horizontal: AppSpacing.md),
      child: DropdownButtonHideUnderline(
        child: DropdownButton<String>(
          value: _selectedDept,
          isExpanded: true,
          icon: const Icon(Icons.keyboard_arrow_down_rounded,
              color: AppColors.textSecondary),
          style: const TextStyle(
              fontSize: 14,
              color: AppColors.textPrimary,
              fontFamily: 'Roboto'),
          items: _departments
              .map((d) => DropdownMenuItem(value: d, child: Text(d)))
              .toList(),
          onChanged: (v) => setState(() => _selectedDept = v!),
        ),
      ),
    );
  }
}