import 'package:material_ui/material_ui.dart';
import '../../core/constants/app_colors.dart';
import '../../core/layout/content_width.dart';
import '../../data/models/category.dart';
import '../../data/models/work_list.dart';
import '../../state/app_state.dart';

class ListEditScreen extends StatefulWidget {
  const ListEditScreen({super.key, this.existingList});

  final WorkList? existingList;

  @override
  State<ListEditScreen> createState() => _ListEditScreenState();
}

class _ListEditScreenState extends State<ListEditScreen> {
  final _formKey = GlobalKey<FormState>();
  late final TextEditingController _nameController;
  late final TextEditingController _descController;
  late final TextEditingController _newCategoryController;
  late WorkListType _type;
  String? _categoryId;
  late bool _seniorVisibility;
  late List<String> _sharedUserIds;
  bool _initialized = false;

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    if (_initialized) return;
    final appState = AppStateScope.of(context);
    final existing = widget.existingList;
    final categories = appState.listState.categories;

    _nameController = TextEditingController(text: existing?.name ?? '');
    _descController = TextEditingController(text: existing?.description ?? '');
    _newCategoryController = TextEditingController();
    _type = existing?.type ?? WorkListType.work;
    _categoryId = existing?.categoryId ??
        (categories.isNotEmpty ? categories.first.id : null);
    _seniorVisibility = existing?.seniorVisibilityEnabled ?? true;
    _sharedUserIds = List<String>.from(existing?.sharedWithUserIds ?? []);
    _initialized = true;
  }

  @override
  void dispose() {
    _nameController.dispose();
    _descController.dispose();
    _newCategoryController.dispose();
    super.dispose();
  }

  void _save() {
    if (!(_formKey.currentState?.validate() ?? false)) return;
    final appState = AppStateScope.of(context);
    final existing = widget.existingList;

    var resolvedCategoryId = _categoryId;
    if (resolvedCategoryId == null ||
        !appState.listState.categoriesById.containsKey(resolvedCategoryId)) {
      final catName = _newCategoryController.text.trim();
      final id = 'cat-${DateTime.now().millisecondsSinceEpoch % 100000}';
      appState.listState.addCategory(
        Category(
          id: id,
          name: catName.isEmpty ? 'General Research' : catName,
          iconLabel: 'modeling',
          displayColor: AppColors.canalLight,
          description: 'Workspace task category',
        ),
      );
      resolvedCategoryId = id;
    }

    final visibilityLabel = _type == WorkListType.personal
        ? (_sharedUserIds.isEmpty
            ? 'Personal list · Private to owner'
            : 'Personal list · Explicitly shared')
        : (_seniorVisibility
            ? 'Work list · Senior & team visibility'
            : 'Work list · Restricted to selected members');

    if (existing != null) {
      appState.listState.updateList(
        existing.copyWith(
          name: _nameController.text.trim(),
          description: _descController.text.trim(),
          type: _type,
          categoryId: resolvedCategoryId,
          visibilityLabel: visibilityLabel,
          sharedWithUserIds: _sharedUserIds,
          seniorVisibilityEnabled:
              _type == WorkListType.work ? _seniorVisibility : false,
        ),
      );
    } else {
      appState.listState.addList(
        WorkList(
          id: 'lst-${DateTime.now().millisecondsSinceEpoch % 100000}',
          name: _nameController.text.trim(),
          description: _descController.text.trim(),
          type: _type,
          ownerId: appState.userState.currentUser.id,
          categoryId: resolvedCategoryId,
          visibilityLabel: visibilityLabel,
          sharedWithUserIds: _sharedUserIds,
          seniorVisibilityEnabled:
              _type == WorkListType.work ? _seniorVisibility : false,
        ),
      );
    }

    Navigator.of(context).pop();
  }

  @override
  Widget build(BuildContext context) {
    final appState = AppStateScope.of(context);
    final theme = Theme.of(context);
    final currentUserId = appState.userState.currentUser.id;
    final categories = appState.listState.categories;
    final isNew = widget.existingList == null;

    final isDark = theme.brightness == Brightness.dark;
    final accent = AppColors.accent(isDark);
    final muted = AppColors.mutedText(isDark);

    return Scaffold(
      backgroundColor: theme.scaffoldBackgroundColor,
      body: SafeArea(
        child: SingleChildScrollView(
          child: ContentWidth(
            maxWidth: 640,
            padding: const EdgeInsets.fromLTRB(20, 12, 20, 32),
            child: Form(
              key: _formKey,
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      IconButton(
                        tooltip: 'Back',
                        icon: const Icon(Icons.chevron_left_rounded, size: 28),
                        onPressed: () => Navigator.of(context).pop(),
                      ),
                      Container(
                        width: 44,
                        height: 44,
                        decoration: BoxDecoration(
                          color: AppColors.subtleSurface(isDark),
                          borderRadius: BorderRadius.circular(14),
                          border: Border.all(
                            color: AppColors.border(isDark),
                          ),
                        ),
                        child: Icon(
                          Icons.list_alt_rounded,
                          color: accent,
                          size: 22,
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 12),
                  Text(
                    isNew ? 'Create New List' : 'Edit List',
                    style: theme.textTheme.headlineSmall?.copyWith(
                      fontWeight: FontWeight.w800,
                      fontSize: 24,
                    ),
                  ),
                  const SizedBox(height: 22),
                  TextFormField(
                    controller: _nameController,
                    style: theme.textTheme.titleMedium?.copyWith(
                      fontWeight: FontWeight.w700,
                    ),
                    decoration: const InputDecoration(
                      labelText: 'List Name',
                    ),
                    validator: (v) => (v == null || v.trim().isEmpty)
                        ? 'Please enter a list name'
                        : null,
                  ),
                  const SizedBox(height: 18),
                  TextFormField(
                    controller: _descController,
                    maxLines: 2,
                    decoration: const InputDecoration(
                      labelText: 'Description',
                    ),
                  ),
                  const SizedBox(height: 22),
                  Text(
                    'List Visibility Type',
                    style: theme.textTheme.labelMedium?.copyWith(
                      color: muted,
                      fontWeight: FontWeight.w600,
                    ),
                  ),
                  const SizedBox(height: 10),
                  Wrap(
                    spacing: 10,
                    runSpacing: 8,
                    children: [
                      ChoiceChip(
                        label: const Text('Personal (Private)'),
                        selected: _type == WorkListType.personal,
                        showCheckmark: false,
                        onSelected: (_) =>
                            setState(() => _type = WorkListType.personal),
                      ),
                      ChoiceChip(
                        label: const Text('Work List'),
                        selected: _type == WorkListType.work,
                        showCheckmark: false,
                        onSelected: (_) =>
                            setState(() => _type = WorkListType.work),
                      ),
                    ],
                  ),
                  const SizedBox(height: 22),
                  Text(
                    'Select Category',
                    style: theme.textTheme.labelMedium?.copyWith(
                      color: muted,
                      fontWeight: FontWeight.w600,
                    ),
                  ),
                  const SizedBox(height: 10),
                  if (categories.isEmpty)
                    TextFormField(
                      controller: _newCategoryController,
                      decoration: const InputDecoration(
                        labelText: 'Category Name',
                        hintText: 'e.g., Hydrological Modeling',
                      ),
                    )
                  else
                    SingleChildScrollView(
                      scrollDirection: Axis.horizontal,
                      child: Row(
                        children: categories.map((c) {
                          final selected = _categoryId == c.id;
                          return Padding(
                            padding: const EdgeInsets.only(right: 8),
                            child: ChoiceChip(
                              label: Text(c.name),
                              selected: selected,
                              showCheckmark: false,
                              onSelected: (_) =>
                                  setState(() => _categoryId = c.id),
                            ),
                          );
                        }).toList(),
                      ),
                    ),
                  if (_type == WorkListType.work) ...[
                    const SizedBox(height: 14),
                    SwitchListTile(
                      contentPadding: EdgeInsets.zero,
                      value: _seniorVisibility,
                      title: const Text('Visible to senior academic ranks'),
                      subtitle: const Text(
                        'Allows Group Head, Postdocs, and supervisors to view work list.',
                      ),
                      onChanged: (v) => setState(() => _seniorVisibility = v),
                    ),
                  ],
                  const SizedBox(height: 14),
                  Text(
                    'Explicitly Shared Members',
                    style: theme.textTheme.labelMedium?.copyWith(
                      color: muted,
                      fontWeight: FontWeight.w600,
                    ),
                  ),
                  const SizedBox(height: 8),
                  if (appState.userState.users
                      .where((u) => u.id != currentUserId)
                      .isEmpty)
                    Text(
                      'Add additional team members to share lists directly.',
                      style: theme.textTheme.bodySmall?.copyWith(
                        color: muted,
                      ),
                    )
                  else
                    Wrap(
                      spacing: 8,
                      runSpacing: 6,
                      children: appState.userState.users
                          .where((u) => u.id != currentUserId)
                          .map((u) {
                        final selected = _sharedUserIds.contains(u.id);
                        return FilterChip(
                          label: Text(u.displayName),
                          selected: selected,
                          showCheckmark: false,
                          onSelected: (isSelected) {
                            setState(() {
                              if (isSelected) {
                                _sharedUserIds.add(u.id);
                              } else {
                                _sharedUserIds.remove(u.id);
                              }
                            });
                          },
                        );
                      }).toList(),
                    ),
                  const SizedBox(height: 28),
                  Center(
                    child: ConstrainedBox(
                      constraints: const BoxConstraints(maxWidth: 260),
                      child: SizedBox(
                        width: double.infinity,
                        height: 50,
                        child: FilledButton(
                          onPressed: _save,
                          child: Text(
                            isNew ? 'Create List' : 'Save List Changes',
                          ),
                        ),
                      ),
                    ),
                  ),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }
}
