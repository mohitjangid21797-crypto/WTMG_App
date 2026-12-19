import 'package:material_ui/material_ui.dart';
import '../../core/constants/app_colors.dart';
import '../../core/layout/content_width.dart';
import '../../core/widgets/app_card.dart';
import '../../core/widgets/app_section_header.dart';
import '../../data/models/category.dart';
import '../../state/app_state.dart';
import 'widgets/admin_access_denied.dart';

class CategoriesScreen extends StatefulWidget {
  const CategoriesScreen({super.key});

  @override
  State<CategoriesScreen> createState() => _CategoriesScreenState();
}

class _CategoriesScreenState extends State<CategoriesScreen> {
  final TextEditingController _nameController = TextEditingController();
  final TextEditingController _descController = TextEditingController();
  String _iconLabel = 'modeling';
  bool _busy = false;

  @override
  void dispose() {
    _nameController.dispose();
    _descController.dispose();
    super.dispose();
  }

  Future<void> _addCategory(AppState appState, bool isDark) async {
    final name = _nameController.text.trim();
    if (name.isEmpty) return;

    setState(() => _busy = true);
    final category = Category(
      id: 'cat-${DateTime.now().millisecondsSinceEpoch % 10000}',
      name: name,
      iconLabel: _iconLabel,
      displayColor: AppColors.accent(isDark),
      description: _descController.text.trim().isEmpty
          ? 'Custom research category.'
          : _descController.text.trim(),
    );
    final res = await appState.createServerCategory(category);
    if (!mounted) return;
    setState(() => _busy = false);
    if (res.ok) {
      _nameController.clear();
      _descController.clear();
    }
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(content: Text(res.message)),
    );
  }

  @override
  Widget build(BuildContext context) {
    final appState = AppStateScope.of(context);
    final theme = Theme.of(context);
    final isDark = theme.brightness == Brightness.dark;
    final muted = AppColors.mutedText(isDark);

    if (!appState.canManageCategories) {
      return Scaffold(
        appBar: AppBar(title: const Text('Categories & Templates')),
        body: const AdminAccessDenied(
          requiredRole: 'Category Admin (Approved PhD Scholar, Owner, or Developer)',
        ),
      );
    }

    return Scaffold(
      appBar: AppBar(
        title: const Text('Categories & Templates'),
      ),
      body: SingleChildScrollView(
        child: ContentWidth(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              const AppSectionHeader(title: 'Add Category'),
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
                      initialValue: _iconLabel,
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
                      onPressed:
                          _busy ? null : () => _addCategory(appState, isDark),
                      icon: const Icon(Icons.add_rounded, size: 18),
                      label: Text(_busy ? 'Saving...' : 'Add Category'),
                    ),
                  ],
                ),
              ),
              const SizedBox(height: 20),
              AppSectionHeader(
                title: 'Shared Categories',
                subtitle: '${appState.listState.categories.length} configured',
              ),
              if (appState.listState.categories.isEmpty)
                AppCard(
                  child: Text(
                    'No categories added yet. Create one above to organize lists and tasks.',
                    style: theme.textTheme.bodySmall?.copyWith(color: muted),
                  ),
                )
              else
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
                            color: AppColors.border(isDark),
                          ),
                        Builder(
                          builder: (context) {
                            final cat = appState.listState.categories[i];
                            return ListTile(
                              leading: Container(
                                width: 38,
                                height: 38,
                                decoration: BoxDecoration(
                                  color: cat.displayColor
                                      .withAlpha(isDark ? 38 : 24),
                                  borderRadius: BorderRadius.circular(11),
                                  border: Border.all(
                                    color: cat.displayColor
                                        .withAlpha(isDark ? 80 : 48),
                                  ),
                                ),
                                child: Icon(
                                  cat.iconData,
                                  size: 18,
                                  color: cat.displayColor,
                                ),
                              ),
                              title: Text(
                                cat.name,
                                style: const TextStyle(
                                  fontWeight: FontWeight.w700,
                                ),
                              ),
                              subtitle: Text(
                                cat.description,
                                style: theme.textTheme.bodySmall?.copyWith(
                                  color: muted,
                                ),
                              ),
                              trailing: IconButton(
                                tooltip: 'Delete category',
                                icon: Icon(
                                  Icons.delete_outline,
                                  size: 20,
                                  color: muted,
                                ),
                                onPressed: _busy
                                    ? null
                                    : () async {
                                        final res = await appState
                                            .deleteServerCategory(cat.id);
                                        if (!context.mounted) return;
                                        ScaffoldMessenger.of(context)
                                            .showSnackBar(
                                          SnackBar(content: Text(res.message)),
                                        );
                                      },
                              ),
                            );
                          },
                        ),
                      ],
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
