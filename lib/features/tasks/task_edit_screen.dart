import 'package:material_ui/material_ui.dart';
import '../../core/constants/demo_constants.dart';
import '../../core/layout/content_width.dart';
import '../../core/widgets/app_card.dart';
import '../../data/models/category.dart';
import '../../data/models/task.dart';
import '../../data/models/task_priority.dart';
import '../../data/models/task_status.dart';
import '../../data/models/work_list.dart';
import '../../state/app_state.dart';

class TaskEditScreen extends StatefulWidget {
  const TaskEditScreen({
    super.key,
    this.existingTask,
    this.initialListId,
  });

  final Task? existingTask;
  final String? initialListId;

  @override
  State<TaskEditScreen> createState() => _TaskEditScreenState();
}

class _TaskEditScreenState extends State<TaskEditScreen> {
  final _formKey = GlobalKey<FormState>();
  late final TextEditingController _titleController;
  late final TextEditingController _descriptionController;
  late final TextEditingController _dueTimeController;
  late final TextEditingController _newListController;
  late final TextEditingController _newCategoryController;

  late TaskStatus _status;
  late TaskPriority _priority;
  String? _listId;
  String? _categoryId;
  String? _projectId;
  late DateTime _dueDate;
  late bool _restricted;
  late List<String> _assigneeIds;
  late List<String> _reviewerIds;
  bool _initialized = false;

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    if (_initialized) return;
    final appState = AppStateScope.of(context);
    final existing = widget.existingTask;
    final lists = appState.visibleLists.isNotEmpty
        ? appState.visibleLists
        : appState.listState.allLists;
    final categories = appState.listState.categories;

    _titleController = TextEditingController(text: existing?.title ?? '');
    _descriptionController =
        TextEditingController(text: existing?.description ?? '');
    _dueTimeController =
        TextEditingController(text: existing?.dueTimeLabel ?? '17:00');
    _newListController = TextEditingController();
    _newCategoryController = TextEditingController();
    _status = existing?.status ?? TaskStatus.todo;
    _priority = existing?.priority ?? TaskPriority.medium;
    _listId = existing?.listId ??
        widget.initialListId ??
        (lists.isNotEmpty ? lists.first.id : null);
    _categoryId = existing?.categoryId ??
        (categories.isNotEmpty ? categories.first.id : null);
    _projectId = existing?.projectId;
    _dueDate =
        existing?.dueDate ?? DateTime.now().add(const Duration(days: 3));
    _restricted = existing?.restricted ?? false;
    _assigneeIds = List<String>.from(
      existing?.assigneeIds ??
          (appState.userState.hasUsers
              ? [appState.userState.currentUser.id]
              : const <String>[]),
    );
    _reviewerIds = List<String>.from(existing?.reviewerIds ?? const <String>[]);
    _initialized = true;
  }

  @override
  void dispose() {
    _titleController.dispose();
    _descriptionController.dispose();
    _dueTimeController.dispose();
    _newListController.dispose();
    _newCategoryController.dispose();
    super.dispose();
  }

  Future<void> _pickDueDate() async {
    final now = DateTime.now();
    final picked = await showDatePicker(
      context: context,
      initialDate: _dueDate,
      firstDate: DateTime(now.year - 2, 1, 1),
      lastDate: DateTime(now.year + 5, 12, 31),
    );
    if (picked != null) {
      setState(() => _dueDate = picked);
    }
  }

  void _save() {
    if (!(_formKey.currentState?.validate() ?? false)) return;
    final appState = AppStateScope.of(context);
    final currentUserId = appState.userState.currentUser.id;
    final existing = widget.existingTask;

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

    var resolvedListId = _listId;
    if (resolvedListId == null ||
        !appState.listState.listsById.containsKey(resolvedListId)) {
      final listName = _newListController.text.trim();
      final id = 'lst-${DateTime.now().millisecondsSinceEpoch % 100000}';
      appState.listState.addList(
        WorkList(
          id: id,
          name: listName.isEmpty ? 'Research Tasks' : listName,
          description: 'Created from task composer',
          type: WorkListType.work,
          ownerId: currentUserId,
          categoryId: resolvedCategoryId,
          visibilityLabel: 'Work list · Senior & team visibility',
          projectId: _projectId,
          seniorVisibilityEnabled: true,
        ),
      );
      resolvedListId = id;
    }

    if (existing != null) {
      appState.taskState.updateTask(
        existing.copyWith(
          title: _titleController.text.trim(),
          description: _descriptionController.text.trim(),
          status: _status,
          priority: _priority,
          listId: resolvedListId,
          categoryId: resolvedCategoryId,
          projectId: _projectId,
          clearProjectId: _projectId == null,
          dueDate: _dueDate,
          dueTimeLabel: _dueTimeController.text.trim().isEmpty
              ? '17:00'
              : _dueTimeController.text.trim(),
          assigneeIds: _assigneeIds,
          reviewerIds: _reviewerIds,
          restricted: _restricted,
        ),
      );
    } else {
      appState.taskState.createNewTask(
        title: _titleController.text,
        description: _descriptionController.text,
        listId: resolvedListId,
        projectId: _projectId,
        ownerId: currentUserId,
        priority: _priority,
        categoryId: resolvedCategoryId,
        startDate: DateTime.now(),
        dueDate: _dueDate,
        dueTimeLabel: _dueTimeController.text.trim().isEmpty
            ? '17:00'
            : _dueTimeController.text.trim(),
        assigneeIds: _assigneeIds,
        collaboratorIds: const [],
        reviewerIds: _reviewerIds,
        watcherIds: const [],
        restricted: _restricted,
      );
    }

    Navigator.of(context).pop();
  }

  @override
  Widget build(BuildContext context) {
    final appState = AppStateScope.of(context);
    final lists = appState.visibleLists;
    final categories = appState.listState.categories;
    final projects = appState.visibleProjects;

    return Scaffold(
      appBar: AppBar(
        title: Text(widget.existingTask == null ? 'New Task' : 'Edit Task'),
      ),
      body: SingleChildScrollView(
        child: ContentWidth(
          maxWidth: 720,
          child: Form(
            key: _formKey,
            child: AppCard(
              padding: const EdgeInsets.all(20),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  TextFormField(
                    controller: _titleController,
                    decoration: const InputDecoration(
                      labelText: 'Task Title',
                      hintText: 'e.g., Verify downstream rating curve',
                    ),
                    validator: (val) => (val == null || val.trim().isEmpty)
                        ? 'Please enter a task title'
                        : null,
                  ),
                  const SizedBox(height: 12),
                  TextFormField(
                    controller: _descriptionController,
                    maxLines: 3,
                    decoration: const InputDecoration(
                      labelText: 'Description',
                    ),
                  ),
                  const SizedBox(height: 12),
                  if (lists.isEmpty)
                    TextFormField(
                      controller: _newListController,
                      decoration: const InputDecoration(
                        labelText: 'New List Name',
                        hintText: 'e.g., Lab Tasks (auto-created)',
                      ),
                      validator: (v) => (v == null || v.trim().isEmpty)
                          ? 'Please enter a list name to create'
                          : null,
                    )
                  else
                    DropdownButtonFormField<String>(
                      initialValue:
                          lists.any((l) => l.id == _listId) ? _listId : null,
                      isExpanded: true,
                      decoration: const InputDecoration(labelText: 'List'),
                      items: lists
                          .map(
                            (l) => DropdownMenuItem(
                              value: l.id,
                              child: Text('${l.name} (${l.type.label})'),
                            ),
                          )
                          .toList(),
                      onChanged: (v) {
                        if (v != null) setState(() => _listId = v);
                      },
                    ),
                  const SizedBox(height: 12),
                  DropdownButtonFormField<String?>(
                    initialValue: projects.any((p) => p.id == _projectId)
                        ? _projectId
                        : null,
                    isExpanded: true,
                    decoration: const InputDecoration(
                      labelText: 'Project (Optional)',
                    ),
                    items: [
                      const DropdownMenuItem<String?>(
                        value: null,
                        child: Text('None'),
                      ),
                      ...projects.map(
                        (p) => DropdownMenuItem<String?>(
                          value: p.id,
                          child: Text(p.name),
                        ),
                      ),
                    ],
                    onChanged: (v) => setState(() => _projectId = v),
                  ),
                  const SizedBox(height: 12),
                  DropdownButtonFormField<TaskStatus>(
                    initialValue: _status,
                    isExpanded: true,
                    decoration: const InputDecoration(labelText: 'Status'),
                    items: TaskStatus.values
                        .map(
                          (s) => DropdownMenuItem(
                            value: s,
                            child: Text(s.label),
                          ),
                        )
                        .toList(),
                    onChanged: (v) {
                      if (v != null) setState(() => _status = v);
                    },
                  ),
                  const SizedBox(height: 12),
                  Row(
                    children: [
                      Expanded(
                        child: DropdownButtonFormField<TaskPriority>(
                          initialValue: _priority,
                          isExpanded: true,
                          decoration:
                              const InputDecoration(labelText: 'Priority'),
                          items: TaskPriority.values
                              .map(
                                (p) => DropdownMenuItem(
                                  value: p,
                                  child: Text(p.label),
                                ),
                              )
                              .toList(),
                          onChanged: (v) {
                            if (v != null) setState(() => _priority = v);
                          },
                        ),
                      ),
                      const SizedBox(width: 12),
                      Expanded(
                        child: categories.isEmpty
                            ? TextFormField(
                                controller: _newCategoryController,
                                decoration: const InputDecoration(
                                  labelText: 'New Category',
                                  hintText: 'e.g., Fieldwork',
                                ),
                              )
                            : DropdownButtonFormField<String>(
                                initialValue: categories.any((c) => c.id == _categoryId)
                                    ? _categoryId
                                    : null,
                                isExpanded: true,
                                decoration: const InputDecoration(
                                  labelText: 'Category',
                                ),
                                items: categories
                                    .map(
                                      (c) => DropdownMenuItem(
                                        value: c.id,
                                        child: Text(c.name),
                                      ),
                                    )
                                    .toList(),
                                onChanged: (v) {
                                  if (v != null) {
                                    setState(() => _categoryId = v);
                                  }
                                },
                              ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 12),
                  Row(
                    children: [
                      Expanded(
                        child: OutlinedButton.icon(
                          onPressed: _pickDueDate,
                          icon: const Icon(Icons.calendar_today_outlined),
                          label: Text(
                            'Due: ${DemoConstants.formatDate(_dueDate)}',
                          ),
                        ),
                      ),
                      const SizedBox(width: 12),
                      Expanded(
                        child: TextFormField(
                          controller: _dueTimeController,
                          decoration: const InputDecoration(
                            labelText: 'Due Time',
                          ),
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 12),
                  SwitchListTile(
                    contentPadding: EdgeInsets.zero,
                    value: _restricted,
                    title: const Text('Restricted Task'),
                    subtitle: const Text(
                      'Limits visibility to direct participants only.',
                    ),
                    onChanged: (val) => setState(() => _restricted = val),
                  ),
                  const SizedBox(height: 8),
                  Text(
                    'Assignees',
                    style: Theme.of(context).textTheme.labelLarge,
                  ),
                  const SizedBox(height: 6),
                  Wrap(
                    spacing: 8,
                    runSpacing: 6,
                    children: appState.userState.users.map((u) {
                      final selected = _assigneeIds.contains(u.id);
                      return FilterChip(
                        label: Text(u.displayName),
                        selected: selected,
                        onSelected: (isSelected) {
                          setState(() {
                            if (isSelected) {
                              _assigneeIds.add(u.id);
                            } else {
                              _assigneeIds.remove(u.id);
                            }
                          });
                        },
                      );
                    }).toList(),
                  ),
                  const SizedBox(height: 12),
                  Text(
                    'Reviewers',
                    style: Theme.of(context).textTheme.labelLarge,
                  ),
                  const SizedBox(height: 6),
                  Wrap(
                    spacing: 8,
                    runSpacing: 6,
                    children: appState.userState.users.map((u) {
                      final selected = _reviewerIds.contains(u.id);
                      return FilterChip(
                        label: Text(u.displayName),
                        selected: selected,
                        onSelected: (isSelected) {
                          setState(() {
                            if (isSelected) {
                              _reviewerIds.add(u.id);
                            } else {
                              _reviewerIds.remove(u.id);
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
                      widget.existingTask == null
                          ? 'Save Task'
                          : 'Update Task',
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
