import 'package:flutter/material.dart';
import '../../core/layout/content_width.dart';
import '../../core/widgets/app_card.dart';
import '../../core/widgets/demo_data_badge.dart';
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
  late WorkListType _type;
  late String _categoryId;
  late bool _seniorVisibility;
  late List<String> _sharedUserIds;
  bool _initialized = false;

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    if (_initialized) return;
    final appState = AppStateScope.of(context);
    final existing = widget.existingList;

    _nameController = TextEditingController(text: existing?.name ?? '');
    _descController = TextEditingController(text: existing?.description ?? '');
    _type = existing?.type ?? WorkListType.work;
    _categoryId =
        existing?.categoryId ?? appState.listState.categories.first.id;
    _seniorVisibility = existing?.seniorVisibilityEnabled ?? true;
    _sharedUserIds = List<String>.from(existing?.sharedWithUserIds ?? []);
    _initialized = true;
  }

  @override
  void dispose() {
    _nameController.dispose();
    _descController.dispose();
    super.dispose();
  }

  void _save() {
    if (!(_formKey.currentState?.validate() ?? false)) return;
    final appState = AppStateScope.of(context);
    final existing = widget.existingList;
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
          categoryId: _categoryId,
          visibilityLabel: visibilityLabel,
          sharedWithUserIds: _sharedUserIds,
          seniorVisibilityEnabled:
              _type == WorkListType.work ? _seniorVisibility : false,
        ),
      );
    } else {
      appState.listState.addList(
        WorkList(
          id: 'lst-${DateTime.now().millisecondsSinceEpoch % 10000}',
          name: _nameController.text.trim(),
          description: _descController.text.trim(),
          type: _type,
          ownerId: appState.userState.currentUser.id,
          categoryId: _categoryId,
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
        actions: const [
          Padding(
            padding: EdgeInsets.only(right: 16),
            child: DemoDataBadge(compact: true),
          ),
        ],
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
                  DropdownButtonFormField<String>(
                    value: _categoryId,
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
                    'Demo Sharing (Explicitly shared users)',
                    style: Theme.of(context).textTheme.labelLarge,
                  ),
                  const SizedBox(height: 8),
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
                          ? 'Create Demo List'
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
