import 'package:material_ui/material_ui.dart';
import '../../core/layout/content_width.dart';
import '../../core/widgets/app_card.dart';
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
          displayColor: const Color(0xFF1A56DB),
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
    final currentUserId = appState.userState.currentUser.id;
    final categories = appState.listState.categories;

    return Scaffold(
      appBar: AppBar(
        title: Text(widget.existingList == null ? 'New List' : 'Edit List'),
      ),
      body: SingleChildScrollView(
        child: ContentWidth(
          maxWidth: 680,
          child: Form(
            key: _formKey,
            child: AppCard(
              padding: const EdgeInsets.all(20),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  TextFormField(
                    controller: _nameController,
                    decoration: const InputDecoration(
                      labelText: 'List Name',
                    ),
                    validator: (v) => (v == null || v.trim().isEmpty)
                        ? 'Please enter a list name'
                        : null,
                  ),
                  const SizedBox(height: 12),
                  TextFormField(
                    controller: _descController,
                    maxLines: 2,
                    decoration: const InputDecoration(
                      labelText: 'Description',
                    ),
                  ),
                  const SizedBox(height: 14),
                  SegmentedButton<WorkListType>(
                    segments: const [
                      ButtonSegment(
                        value: WorkListType.personal,
                        label: Text('Personal (Private)'),
                      ),
                      ButtonSegment(
                        value: WorkListType.work,
                        label: Text('Work List'),
                      ),
                    ],
                    selected: {_type},
                    onSelectionChanged: (s) => setState(() => _type = s.first),
                  ),
                  const SizedBox(height: 14),
                  if (categories.isEmpty)
                    TextFormField(
                      controller: _newCategoryController,
                      decoration: const InputDecoration(
                        labelText: 'Category Name',
                        hintText: 'e.g., Hydrological Modeling',
                      ),
                    )
                  else
                    DropdownButtonFormField<String>(
                      initialValue:
                          categories.any((c) => c.id == _categoryId)
                              ? _categoryId
                              : null,
                      decoration: const InputDecoration(labelText: 'Category'),
                      items: categories
                          .map(
                            (c) => DropdownMenuItem(
                              value: c.id,
                              child: Text(c.name),
                            ),
                          )
                          .toList(),
                      onChanged: (v) {
                        if (v != null) setState(() => _categoryId = v);
                      },
                    ),
                  if (_type == WorkListType.work) ...[
                    const SizedBox(height: 8),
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
                  const SizedBox(height: 10),
                  Text(
                    'Explicitly Shared Members',
                    style: Theme.of(context).textTheme.labelLarge,
                  ),
                  const SizedBox(height: 8),
                  if (appState.userState.users
                      .where((u) => u.id != currentUserId)
                      .isEmpty)
                    Text(
                      'Add additional team members to share lists directly.',
                      style: Theme.of(context).textTheme.bodySmall?.copyWith(
                            color: Theme.of(context)
                                .colorScheme
                                .onSurfaceVariant,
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
                  const SizedBox(height: 20),
                  FilledButton.icon(
                    onPressed: _save,
                    icon: const Icon(Icons.save_outlined),
                    label: Text(
                      widget.existingList == null
                          ? 'Create List'
                          : 'Save List Changes',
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
