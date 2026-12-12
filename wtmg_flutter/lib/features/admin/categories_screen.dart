import 'package:flutter/material.dart';
import '../../core/constants/app_colors.dart';
import '../../core/layout/content_width.dart';
import '../../core/widgets/app_card.dart';
import '../../core/widgets/app_section_header.dart';
import '../../core/widgets/demo_data_badge.dart';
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

  @override
  void dispose() {
    _nameController.dispose();
    _descController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final appState = AppStateScope.of(context);
    final theme = Theme.of(context);

    return Scaffold(
      appBar: AppBar(
        title: const Text('Categories & Templates (Demo)'),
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
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: [
                    const AppSectionHeader(title: 'Add Demo Category'),
                    TextField(
                      controller: _nameController,
                      decoration:
                          const InputDecoration(labelText: 'Category Name'),
                    ),
                    const SizedBox(height: 10),
                    TextField(
                      controller: _descController,
                      decoration:
                          const InputDecoration(labelText: 'Description'),
                    ),
                    const SizedBox(height: 12),
                    FilledButton(
                      onPressed: () {
                        if (_nameController.text.trim().isEmpty) return;
                        appState.listState.addCategory(
                          Category(
                            id: 'cat-${DateTime.now().millisecondsSinceEpoch % 10000}',
                            name: _nameController.text.trim(),
                            iconLabel: 'lab',
                            displayColor: AppColors.secondaryTeal,
                            description: _descController.text.trim(),
                          ),
                        );
                        _nameController.clear();
                        _descController.clear();
                      },
                      child: const Text('Add Category (Local Demo)'),
                    ),
                  ],
                ),
              ),
              const SizedBox(height: 16),
              const AppSectionHeader(title: 'Existing Categories'),
              ...appState.listState.categories.map(
                (c) => Padding(
                  padding: const EdgeInsets.only(bottom: 8),
                  child: AppCard(
                    padding: const EdgeInsets.all(12),
                    child: ListTile(
                      contentPadding: EdgeInsets.zero,
                      leading: Icon(c.iconData, color: c.displayColor),
                      title: Text(c.name),
                      subtitle: Text(c.description),
                    ),
                  ),
                ),
              ),
              const SizedBox(height: 16),
              const AppSectionHeader(title: 'Templates'),
              ...appState.listState.templates.map(
                (tpl) => Padding(
                  padding: const EdgeInsets.only(bottom: 8),
                  child: AppCard(
                    padding: const EdgeInsets.all(12),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          tpl.name,
                          style: theme.textTheme.titleSmall,
                        ),
                        Text(
                          tpl.description,
                          style: theme.textTheme.bodySmall,
                        ),
                      ],
                    ),
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
