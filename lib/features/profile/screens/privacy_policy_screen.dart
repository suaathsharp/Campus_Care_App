import 'package:flutter/material.dart';
import '../../../core/constants/app_colors.dart';
import '../../../core/constants/app_spacing.dart';

class PrivacyPolicyScreen extends StatelessWidget {
  const PrivacyPolicyScreen({super.key});

  @override
  Widget build(BuildContext context) {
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
                  const Text('Privacy Policy',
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
                    const Text('Last Updated: Oct 2023',
                        style: TextStyle(
                            fontSize: 12,
                            color: AppColors.textSecondary,
                            fontWeight: FontWeight.w600)),
                    const SizedBox(height: AppSpacing.lg),
                    _buildPolicySection('1. Data Collection', 
                      'We collect information you provide when submitting a complaint, including your student ID, name, department, and any media uploaded. For anonymous reports, your identity is hidden from the public feed but may be accessible to high-level administrators if necessary for campus safety.'),
                    _buildPolicySection('2. How We Use Your Data', 
                      'Your data is used to resolve complaints, assign workers, and improve campus facilities. We may use your contact information to send updates about your reports.'),
                    _buildPolicySection('3. Data Sharing', 
                      'We do not sell your personal data. Data is shared only with relevant university departments (Hostel Management, Canteen Society, Dean\'s Office) for the purpose of resolving issues.'),
                    _buildPolicySection('4. Media Storage', 
                      'Images and videos uploaded with complaints are stored securely on university servers and are only accessible to authorized personnel.'),
                    _buildPolicySection('5. Your Rights', 
                      'You have the right to view your complaint history and request corrections to your profile information via the app settings.'),
                    const SizedBox(height: AppSpacing.xl),
                    Center(
                      child: Text('© 2023 University IT Services',
                          style: TextStyle(
                              fontSize: 11,
                              color: AppColors.textSecondary.withValues(alpha: 0.6))),
                    ),
                  ],
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildPolicySection(String title, String content) {
    return Padding(
      padding: const EdgeInsets.only(bottom: AppSpacing.lg),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(title,
              style: const TextStyle(
                  fontSize: 15,
                  fontWeight: FontWeight.w700,
                  color: AppColors.textPrimary)),
          const SizedBox(height: 8),
          Text(content,
              style: const TextStyle(
                  fontSize: 13,
                  color: AppColors.textSecondary,
                  height: 1.5)),
        ],
      ),
    );
  }
}
