import 'package:flutter/material.dart';
import '../../core/layout/content_width.dart';
import '../../core/widgets/app_card.dart';
import '../../core/widgets/demo_data_badge.dart';
import '../../data/models/academic_rank.dart';
import '../../data/models/admin_role.dart';
import '../../state/app_state.dart';

class PeopleRolesScreen extends StatelessWidget {
  const PeopleRolesScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final appState = AppStateScope.of(context);
    final theme = Theme.of(context);

    return Scaffold(
      appBar: AppBar(
        title: const Text('People & Roles (Demo)'),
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
            children: appState.userState.users.map((u) {
              return Padding(
                padding: const EdgeInsets.only(bottom: 12),
                child: AppCard(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        u.displayName,
                        style: theme.textTheme.titleSmall?.copyWith(
                          fontWeight: FontWeight.w600,
                        ),
                      ),
                      const SizedBox(height: 8),
                      DropdownButtonFormField<AcademicRank>(
                        value: u.academicRank,
                        decoration: const InputDecoration(
                          labelText: 'Academic Rank',
                          isDense: true,
                        ),
                        items: AcademicRank.values
                            .map(
                              (r) => DropdownMenuItem(
                                value: r,
                                child: Text(r.label),
                              ),
                            )
                            .toList(),
                        onChanged: (rank) {
                          if (rank != null) {
                            appState.userState.updateMemberRoleAndRank(
                              u.id,
                              rank: rank,
                              adminRoles: u.adminRoles,
                            );
                          }
                        },
                      ),
                      const SizedBox(height: 10),
                      Wrap(
                        spacing: 8,
                        children: AdminRole.values.map((role) {
                          final active = u.hasAdminRole(role);
                          return FilterChip(
                            label: Text(role.label),
                            selected: active,
                            onSelected: (selected) {
                              final next = List<AdminRole>.from(u.adminRoles);
                              if (selected && !next.contains(role)) {
                                next.add(role);
                              } else if (!selected) {
                                next.remove(role);
                              }
                              appState.userState.updateMemberRoleAndRank(
                                u.id,
                                rank: u.academicRank,
                                adminRoles: next,
                              );
                            },
                          );
                        }).toList(),
                      ),
                    ],
                  ),
                ),
              );
            }).toList(),
          ),
        ),
      ),
    );
  }
}
