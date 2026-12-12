import 'package:flutter/material.dart';
import '../../core/layout/content_width.dart';
import '../../core/widgets/app_card.dart';
import '../../core/widgets/app_section_header.dart';
import '../../core/widgets/demo_data_badge.dart';
import '../../state/app_state.dart';

class NotificationSettingsScreen extends StatelessWidget {
  const NotificationSettingsScreen({super.key});

  Future<void> _pickTime(
    BuildContext context,
    String initial,
    ValueChanged<String> onSelected,
  ) async {
    final parts = initial.split(':');
    final hour = int.tryParse(parts.first) ?? 8;
    final minute = parts.length > 1 ? (int.tryParse(parts[1]) ?? 30) : 30;
    final picked = await showTimePicker(
      context: context,
      initialTime: TimeOfDay(hour: hour, minute: minute),
    );
    if (picked != null) {
      final hh = picked.hour.toString().padLeft(2, '0');
      final mm = picked.minute.toString().padLeft(2, '0');
      onSelected('$hh:$mm');
    }
  }

  @override
  Widget build(BuildContext context) {
    final appState = AppStateScope.of(context);
    final prefs = appState.notificationState.preferences;

    return Scaffold(
      appBar: AppBar(
        title: const Text('Notification Preferences'),
        actions: const [
          Padding(
            padding: EdgeInsets.only(right: 16),
            child: DemoDataBadge(compact: true),
          ),
        ],
      ),
      body: SingleChildScrollView(
        child: ContentWidth(
          maxWidth: 720,
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              AppCard(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    const AppSectionHeader(
                      title: 'Event Types (Local Demo Preferences)',
                      subtitle:
                          'Saved in memory only; does not request OS notification permissions.',
                    ),
                    SwitchListTile(
                      contentPadding: EdgeInsets.zero,
                      title: const Text('Task assignments'),
                      value: prefs.notifyAssignments,
                      onChanged: (v) => appState.notificationState
                          .updatePreferences(prefs.copyWith(notifyAssignments: v)),
                    ),
                    SwitchListTile(
                      contentPadding: EdgeInsets.zero,
                      title: const Text('Review requests & decisions'),
                      value: prefs.notifyReviews,
                      onChanged: (v) => appState.notificationState
                          .updatePreferences(prefs.copyWith(notifyReviews: v)),
                    ),
                    SwitchListTile(
                      contentPadding: EdgeInsets.zero,
                      title: const Text('Upcoming & overdue deadlines'),
                      value: prefs.notifyDeadlines,
                      onChanged: (v) => appState.notificationState
                          .updatePreferences(prefs.copyWith(notifyDeadlines: v)),
                    ),
                    SwitchListTile(
                      contentPadding: EdgeInsets.zero,
                      title: const Text('Comments & replies'),
                      value: prefs.notifyComments,
                      onChanged: (v) => appState.notificationState
                          .updatePreferences(prefs.copyWith(notifyComments: v)),
                    ),
                  ],
                ),
              ),
              const SizedBox(height: 16),
              AppCard(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    const AppSectionHeader(
                      title: 'Schedule & Privacy',
                    ),
                    SwitchListTile(
                      contentPadding: EdgeInsets.zero,
                      title: const Text('Quiet hours'),
                      subtitle: Text(
                        '${prefs.quietHoursStart} to ${prefs.quietHoursEnd}',
                      ),
                      value: prefs.quietHoursEnabled,
                      onChanged: (v) => appState.notificationState
                          .updatePreferences(prefs.copyWith(quietHoursEnabled: v)),
                    ),
                    ListTile(
                      contentPadding: EdgeInsets.zero,
                      title: const Text('Quiet hours start'),
                      trailing: Text(prefs.quietHoursStart),
                      onTap: () => _pickTime(
                        context,
                        prefs.quietHoursStart,
                        (t) => appState.notificationState
                            .updatePreferences(prefs.copyWith(quietHoursStart: t)),
                      ),
                    ),
                    ListTile(
                      contentPadding: EdgeInsets.zero,
                      title: const Text('Quiet hours end'),
                      trailing: Text(prefs.quietHoursEnd),
                      onTap: () => _pickTime(
                        context,
                        prefs.quietHoursEnd,
                        (t) => appState.notificationState
                            .updatePreferences(prefs.copyWith(quietHoursEnd: t)),
                      ),
                    ),
                    ListTile(
                      contentPadding: EdgeInsets.zero,
                      title: const Text('Daily summary time'),
                      trailing: Text(prefs.dailySummaryTime),
                      onTap: () => _pickTime(
                        context,
                        prefs.dailySummaryTime,
                        (t) => appState.notificationState
                            .updatePreferences(prefs.copyWith(dailySummaryTime: t)),
                      ),
                    ),
                    SwitchListTile(
                      contentPadding: EdgeInsets.zero,
                      title: const Text('Hide task details on lock screen'),
                      subtitle: const Text(
                        'Protects restricted academic titles when connected to push.',
                      ),
                      value: prefs.lockScreenPrivacy,
                      onChanged: (v) => appState.notificationState
                          .updatePreferences(prefs.copyWith(lockScreenPrivacy: v)),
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
