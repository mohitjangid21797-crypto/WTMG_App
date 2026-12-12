import 'package:flutter/material.dart';
import '../../core/constants/app_strings.dart';
import '../../core/layout/content_width.dart';
import '../../core/widgets/app_card.dart';
import '../../core/widgets/app_section_header.dart';
import '../../core/widgets/demo_data_badge.dart';
import '../../data/models/app_notification.dart';
import '../../state/app_state.dart';

class NotificationSettingsScreen extends StatelessWidget {
  const NotificationSettingsScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final appState = AppStateScope.of(context);
    final theme = Theme.of(context);
    final prefs = appState.notificationState.preferences;

    void save(NotificationPreferences next) {
      appState.notificationState.updatePreferences(next);
    }

    return Scaffold(
      appBar: AppBar(
        title: const Text('Notification Settings'),
        actions: const [
          Padding(
            padding: EdgeInsets.only(right: 16),
            child: DemoDataBadge(compact: true),
          ),
        ],
      ),
      body: SingleChildScrollView(
        child: ContentWidth(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              AppCard(
                backgroundColor:
                    theme.colorScheme.primaryContainer.withAlpha(42),
                padding: const EdgeInsets.all(14),
                child: Row(
                  children: [
                    Icon(
                      Icons.notifications_paused_outlined,
                      size: 18,
                      color: theme.colorScheme.primary,
                    ),
                    const SizedBox(width: 10),
                    Expanded(
                      child: Text(
                        '${AppStrings.notConnectedNotice}. Toggles update local demo preferences only.',
                        style: theme.textTheme.bodySmall,
                      ),
                    ),
                  ],
                ),
              ),
              const SizedBox(height: 18),
              const AppSectionHeader(title: 'Activity Triggers (Demo)'),
              AppCard(
                padding: EdgeInsets.zero,
                child: Column(
                  children: [
                    SwitchListTile(
                      title: const Text('Task assignments'),
                      subtitle: const Text('New tasks assigned to you'),
                      value: prefs.notifyAssignments,
                      onChanged: (v) =>
                          save(prefs.copyWith(notifyAssignments: v)),
                    ),
                    Divider(height: 1, color: theme.colorScheme.outlineVariant),
                    SwitchListTile(
                      title: const Text('Review requests'),
                      subtitle: const Text('Pending review & decision updates'),
                      value: prefs.notifyReviews,
                      onChanged: (v) => save(prefs.copyWith(notifyReviews: v)),
                    ),
                    Divider(height: 1, color: theme.colorScheme.outlineVariant),
                    SwitchListTile(
                      title: const Text('Deadline reminders'),
                      subtitle: const Text('Upcoming & overdue task alerts'),
                      value: prefs.notifyDeadlines,
                      onChanged: (v) =>
                          save(prefs.copyWith(notifyDeadlines: v)),
                    ),
                    Divider(height: 1, color: theme.colorScheme.outlineVariant),
                    SwitchListTile(
                      title: const Text('Comments & mentions'),
                      subtitle: const Text('Replies on watched or owned tasks'),
                      value: prefs.notifyComments,
                      onChanged: (v) => save(prefs.copyWith(notifyComments: v)),
                    ),
                  ],
                ),
              ),
              const SizedBox(height: 20),
              const AppSectionHeader(title: 'Quiet Hours & Privacy'),
              AppCard(
                padding: EdgeInsets.zero,
                child: Column(
                  children: [
                    SwitchListTile(
                      title: const Text('Enable quiet hours'),
                      subtitle: Text(
                        '${prefs.quietHoursStart} – ${prefs.quietHoursEnd} · Daily summary ${prefs.dailySummaryTime}',
                      ),
                      value: prefs.quietHoursEnabled,
                      onChanged: (v) =>
                          save(prefs.copyWith(quietHoursEnabled: v)),
                    ),
                    Divider(height: 1, color: theme.colorScheme.outlineVariant),
                    SwitchListTile(
                      title: const Text('Hide restricted details on lock screen'),
                      subtitle: const Text(
                        'Redacts restricted task titles in future push alerts',
                      ),
                      value: prefs.lockScreenPrivacy,
                      onChanged: (v) =>
                          save(prefs.copyWith(lockScreenPrivacy: v)),
                    ),
                  ],
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
