import 'package:flutter/material.dart';
import '../../core/constants/app_colors.dart';
import '../../core/constants/app_strings.dart';
import '../../core/layout/content_width.dart';
import '../../core/widgets/app_card.dart';
import '../../core/widgets/app_section_header.dart';
import '../../core/widgets/demo_data_badge.dart';
import '../../data/models/admin_role.dart';
import '../../data/models/category.dart';
import '../../state/app_state.dart';

class CategoriesScreen extends StatefulWidget {
  const CategoriesScreen({super.key});

  @override
  State<CategoriesScreen> createState() => _CategoriesScreenState();
}

class _CategoriesScreenState extends State<CategoriesScreen> {
  final TextEditingController _nameController = TextEditingController();
  final TextEditingController _descController = TextEditingController();
  String _iconLabel = 'modeling';

  @override
  void dispose() {
    _nameController.dispose();
    _descController.dispose();
    super.dispose();
  }

  void _addCategory(AppState appState) {
    final name = _nameController.text.trim();
    if (name.isEmpty) return;

    final category = Category(
      id: 'cat-${DateTime.now().millisecondsSinceEpoch % 10000}',
      name: name,
      iconLabel: _iconLabel,
      displayColor: AppColors.secondaryTeal,
      description: _descController.text.trim().isEmpty
          ? 'Custom demo category added locally.'
          : _descController.text.trim(),
    );
    appState.listState.addCategory(category);
    _nameController.clear();
    _descController.clear();
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(content: Text('Added category "${category.name}" (Demo).')),
    );
  }

  @override
  Widget build(BuildContext context) {
    final appState = AppStateScope.of(context);
    final theme = Theme.of(context);
    final user = appState.userState.currentUser;
    final canManage = user.hasAdminRole(AdminRole.categoryAdmin) ||
        user.hasAdminRole(AdminRole.owner);

    return Scaffold(
      appBar: AppBar(
        title: const Text('Categories & Templates'),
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
              if (!canManage)
                AppCard(
                  backgroundColor:
                      theme.colorScheme.tertiaryContainer.withAlpha(65),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        'Category Admin or Owner Role Required (Simulated)',
                        style: theme.textTheme.titleSmall?.copyWith(
                          fontWeight: FontWeight.w700,
                        ),
                      ),
                      const SizedBox(height: 6),
                      Text(
                        AppStrings.simulatedRoleNotice,
                        style: theme.textTheme.bodySmall,
                      ),
                      const SizedBox(height: 12),
                      FilledButton.tonal(
                        onPressed: () => appState.userState
                            .toggleCurrentUserAdminRole(AdminRole.categoryAdmin),
                        child: const Text('Enable Simulated Category Admin'),
                      ),
                    ],
                  ),
                )
              else ...[
                const AppSectionHeader(title: 'Add Demo Category'),
                AppCard(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.stretch,
                    children: [
                      TextField(
                        controller: _nameController,
                        decoration: const InputDecoration(
                          labelText: 'Category name',
                          hintText: 'e.g. Satellite Remote Sensing',
                        ),
                      ),
                      const SizedBox(height: 12),
                      TextField(
                        controller: _descController,
                        decoration: const InputDecoration(
                          labelText: 'Description',
                        ),
                      ),
                      const SizedBox(height: 12),
                      DropdownButtonFormField<String>(
                        value: _iconLabel,
                        isExpanded: true,
                        decoration: const InputDecoration(labelText: 'Icon'),
                        items: const [
                          DropdownMenuItem(
                            value: 'sensors',
                            child: Text('Field & Sensors'),
                          ),
                          DropdownMenuItem(
                            value: 'modeling',
                            child: Text('Modeling & Code'),
                          ),
                          DropdownMenuItem(
                            value: 'manuscripts',
                            child: Text('Manuscripts & Theses'),
                          ),
                          DropdownMenuItem(
                            value: 'grants',
                            child: Text('Grants & Lab Ops'),
                          ),
                        ],
                        onChanged: (v) {
                          if (v != null) setState(() => _iconLabel = v);
                        },
                      ),
                      const SizedBox(height: 14),
                      FilledButton.icon(
                        onPressed: () => _addCategory(appState),
                        icon: const Icon(Icons.add_rounded, size: 18),
                        label: const Text('Add Category (Demo)'),
                      ),
                    ],
                  ),
                ),
                const SizedBox(height: 20),
                AppSectionHeader(
                  title: 'Shared Categories',
                  subtitle: '${appState.listState.categories.length} configured',
                ),
                AppCard(
                  padding: EdgeInsets.zero,
                  child: Column(
                    children: [
                      for (var i = 0;
                          i < appState.listState.categories.length;
                          i++) ...[
                        if (i > 0)
                          Divider(
                            height: 1,
                            color: theme.colorScheme.outlineVariant,
                          ),
                        Builder(
                          builder: (context) {
                            final cat = appState.listState.categories[i];
                            return ListTile(
                              leading: Container(
                                width: 36,
                                height: 36,
                                decoration: BoxDecoration(
                                  color: cat.displayColor.withAlpha(24),
                                  borderRadius: BorderRadius.circular(9),
                                ),
                                child: Icon(
                                  cat.iconData,
                                  size: 18,
                                  color: cat.displayColor,
                                ),
                              ),
                              title: Text(cat.name),
                              subtitle: Text(cat.description),
                            );
                          },
                        ),
                      ],
                    ],
                  ),
                ),
              ],
            ],
          ),
        ),
      ),
    );
  }
}
