import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../../../core/constants/app_colors.dart';
import '../../../core/constants/app_spacing.dart';
import '../../../providers/app_state_provider.dart';

class NotificationSettingsScreen extends StatelessWidget {
  const NotificationSettingsScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColors.background,
      body: SafeArea(
        child: Consumer<AppStateProvider>(
          builder: (context, appState, _) {
            return Column(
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
                      const Text('Notification Settings',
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
                      const Text(
                        'Control how you receive updates about your reports and campus maintenance.',
                        style: TextStyle(
                            fontSize: 13,
                            color: AppColors.textSecondary,
                            height: 1.5),
                      ),
                      const SizedBox(height: AppSpacing.lg),

                      _buildSectionTitle('Global Settings'),
                      _buildToggleItem(
                        'Enable Notifications',
                        'Receive push notifications on this device',
                        appState.enableNotifications,
                        (val) => appState.toggleNotifications(val),
                      ),
                      const SizedBox(height: AppSpacing.lg),

                      _buildSectionTitle('Alert Categories'),
                      _buildToggleItem(
                        'Complaint Status',
                        'Updates when your report status changes',
                        appState.statusUpdates,
                        appState.enableNotifications
                            ? (val) => appState.toggleStatusUpdates(val)
                            : null,
                      ),
                      _divider(),
                      _buildToggleItem(
                        'Repair Updates',
                        'Notifications about worker assignments and visits',
                        appState.repairUpdates,
                        appState.enableNotifications
                            ? (val) => appState.toggleRepairUpdates(val)
                            : null,
                      ),
                      const SizedBox(height: AppSpacing.lg),
                      
                      const Padding(
                        padding: EdgeInsets.symmetric(horizontal: AppSpacing.sm),
                        child: Text(
                          'Note: Critical security alerts and system updates will always be sent regardless of these settings.',
                          style: TextStyle(
                              fontSize: 11,
                              color: AppColors.textSecondary,
                              fontStyle: FontStyle.italic),
                        ),
                      ),
                    ],
                  ),
                ),
              ],
            );
          },
        ),
      ),
    );
  }

  Widget _buildSectionTitle(String title) {
    return Padding(
      padding: const EdgeInsets.only(left: 4, bottom: AppSpacing.sm),
      child: Text(
        title.toUpperCase(),
        style: const TextStyle(
            fontSize: 11,
            fontWeight: FontWeight.w700,
            color: AppColors.textSecondary,
            letterSpacing: 1.0),
      ),
    );
  }

  Widget _buildToggleItem(
      String title, String subtitle, bool value, Function(bool)? onChanged) {
    return Container(
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(16),
        boxShadow: [
          BoxShadow(
              color: Colors.black.withValues(alpha: 0.04),
              blurRadius: 8,
              offset: const Offset(0, 2)),
        ],
      ),
      child: SwitchListTile(
        value: value,
        onChanged: onChanged,
        activeThumbColor: AppColors.primary,
        activeTrackColor: AppColors.primary.withValues(alpha: 0.5),
        title: Text(title,
            style: const TextStyle(
                fontSize: 15,
                fontWeight: FontWeight.w600,
                color: AppColors.textPrimary)),
        subtitle: Text(subtitle,
            style: const TextStyle(fontSize: 12, color: AppColors.textSecondary)),
        contentPadding:
            const EdgeInsets.symmetric(horizontal: AppSpacing.md, vertical: 4),
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
      ),
    );
  }

  Widget _divider() => const SizedBox(height: AppSpacing.sm);
}
