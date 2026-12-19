import 'package:material_ui/material_ui.dart';
import '../../app/app_theme.dart';
import '../../core/constants/app_colors.dart';
import '../../core/constants/demo_constants.dart';
import '../../core/layout/content_width.dart';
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
          displayColor: AppColors.canalLight,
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
    final theme = Theme.of(context);
    final lists = appState.visibleLists;
    final categories = appState.listState.categories;
    final projects = appState.visibleProjects;
    final isNew = widget.existingTask == null;

    final isDark = theme.brightness == Brightness.dark;
    final accent = AppColors.accent(isDark);
    final onAccent = AppColors.onAccent(isDark);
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
                          Icons.assignment_outlined,
                          color: accent,
                          size: 22,
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 12),
                  Text(
                    isNew ? 'Create New Task' : 'Edit Task',
                    style: theme.textTheme.headlineSmall?.copyWith(
                      fontWeight: FontWeight.w800,
                      fontSize: 24,
                    ),
                  ),
                  const SizedBox(height: 22),
                  TextFormField(
                    controller: _titleController,
                    style: theme.textTheme.titleMedium?.copyWith(
                      fontWeight: FontWeight.w700,
                    ),
                    decoration: const InputDecoration(
                      labelText: 'Task Name',
                      hintText: 'e.g., Verify downstream rating curve',
                    ),
                    validator: (val) => (val == null || val.trim().isEmpty)
                        ? 'Please enter a task title'
                        : null,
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
                        labelText: 'New Category',
                        hintText: 'e.g., Fieldwork',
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
                  const SizedBox(height: 22),
                  Row(
                    crossAxisAlignment: CrossAxisAlignment.end,
                    children: [
                      Expanded(
                        child: InkWell(
                          onTap: _pickDueDate,
                          child: InputDecorator(
                            decoration: const InputDecoration(
                              labelText: 'Date',
                            ),
                            child: Text(
                              DemoConstants.formatDate(_dueDate),
                              style: theme.textTheme.titleMedium?.copyWith(
                                fontWeight: FontWeight.w700,
                                fontFeatures: AppTheme.tabularFeatures,
                              ),
                            ),
                          ),
                        ),
                      ),
                      const SizedBox(width: 14),
                      Material(
                        color: accent,
                        borderRadius: BorderRadius.circular(14),
                        elevation: 0,
                        child: InkWell(
                          onTap: _pickDueDate,
                          borderRadius: BorderRadius.circular(14),
                          child: SizedBox(
                            width: 46,
                            height: 46,
                            child: Icon(
                              Icons.calendar_today_outlined,
                              color: onAccent,
                              size: 20,
                            ),
                          ),
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 18),
                  LayoutBuilder(
                    builder: (context, constraints) {
                      final dueTimeField = TextFormField(
                        controller: _dueTimeController,
                        style: theme.textTheme.titleSmall?.copyWith(
                          fontWeight: FontWeight.w700,
                          fontFeatures: AppTheme.tabularFeatures,
                        ),
                        decoration: const InputDecoration(
                          labelText: 'Due time',
                        ),
                      );
                      final priorityField =
                          DropdownButtonFormField<TaskPriority>(
                        initialValue: _priority,
                        isExpanded: true,
                        decoration:
                            const InputDecoration(labelText: 'Priority'),
                        items: TaskPriority.values
                            .map(
                              (p) => DropdownMenuItem(
                                value: p,
                                child: Text(
                                  p.label,
                                  maxLines: 1,
                                  overflow: TextOverflow.ellipsis,
                                ),
                              ),
                            )
                            .toList(),
                        onChanged: (v) {
                          if (v != null) setState(() => _priority = v);
                        },
                      );

                      if (constraints.maxWidth < 360) {
                        return Column(
                          crossAxisAlignment: CrossAxisAlignment.stretch,
                          children: [
                            dueTimeField,
                            const SizedBox(height: 16),
                            priorityField,
                          ],
                        );
                      }
                      return Row(
                        children: [
                          Expanded(child: dueTimeField),
                          const SizedBox(width: 18),
                          Expanded(child: priorityField),
                        ],
                      );
                    },
                  ),
                  const SizedBox(height: 18),
                  TextFormField(
                    controller: _descriptionController,
                    maxLines: 2,
                    decoration: const InputDecoration(
                      labelText: 'Description',
                      hintText: 'Add research notes or deliverables...',
                    ),
                  ),
                  const SizedBox(height: 18),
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
                              child: Text(
                                '${l.name} (${l.type.label})',
                                maxLines: 1,
                                overflow: TextOverflow.ellipsis,
                              ),
                            ),
                          )
                          .toList(),
                      onChanged: (v) {
                        if (v != null) setState(() => _listId = v);
                      },
                    ),
                  const SizedBox(height: 16),
                  LayoutBuilder(
                    builder: (context, constraints) {
                      final projectField = DropdownButtonFormField<String?>(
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
                            child: Text(
                              'None',
                              maxLines: 1,
                              overflow: TextOverflow.ellipsis,
                            ),
                          ),
                          ...projects.map(
                            (p) => DropdownMenuItem<String?>(
                              value: p.id,
                              child: Text(
                                p.name,
                                maxLines: 1,
                                overflow: TextOverflow.ellipsis,
                              ),
                            ),
                          ),
                        ],
                        onChanged: (v) => setState(() => _projectId = v),
                      );

                      final statusField = DropdownButtonFormField<TaskStatus>(
                        initialValue: _status,
                        isExpanded: true,
                        decoration: const InputDecoration(labelText: 'Status'),
                        items: TaskStatus.values
                            .map(
                              (s) => DropdownMenuItem(
                                value: s,
                                child: Text(
                                  s.label,
                                  maxLines: 1,
                                  overflow: TextOverflow.ellipsis,
                                ),
                              ),
                            )
                            .toList(),
                        onChanged: (v) {
                          if (v != null) setState(() => _status = v);
                        },
                      );

                      if (constraints.maxWidth < 360) {
                        return Column(
                          crossAxisAlignment: CrossAxisAlignment.stretch,
                          children: [
                            projectField,
                            const SizedBox(height: 16),
                            statusField,
                          ],
                        );
                      }
                      return Row(
                        children: [
                          Expanded(child: projectField),
                          const SizedBox(width: 18),
                          Expanded(child: statusField),
                        ],
                      );
                    },
                  ),
                  const SizedBox(height: 14),
                  SwitchListTile(
                    contentPadding: EdgeInsets.zero,
                    value: _restricted,
                    title: const Text('Restricted Task'),
                    subtitle: const Text(
                      'Limits visibility to direct participants only.',
                    ),
                    onChanged: (val) => setState(() => _restricted = val),
                  ),
                  const SizedBox(height: 10),
                  Text(
                    'Assignees',
                    style: theme.textTheme.labelMedium?.copyWith(
                      color: muted,
                      fontWeight: FontWeight.w600,
                    ),
                  ),
                  const SizedBox(height: 8),
                  Wrap(
                    spacing: 8,
                    runSpacing: 6,
                    children: appState.userState.users.map((u) {
                      final selected = _assigneeIds.contains(u.id);
                      return FilterChip(
                        label: Text(u.displayName),
                        selected: selected,
                        showCheckmark: false,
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
                  const SizedBox(height: 14),
                  Text(
                    'Reviewers',
                    style: theme.textTheme.labelMedium?.copyWith(
                      color: muted,
                      fontWeight: FontWeight.w600,
                    ),
                  ),
                  const SizedBox(height: 8),
                  Wrap(
                    spacing: 8,
                    runSpacing: 6,
                    children: appState.userState.users.map((u) {
                      final selected = _reviewerIds.contains(u.id);
                      return FilterChip(
                        label: Text(u.displayName),
                        selected: selected,
                        showCheckmark: false,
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
                  const SizedBox(height: 28),
                  Center(
                    child: ConstrainedBox(
                      constraints: const BoxConstraints(maxWidth: 260),
                      child: SizedBox(
                        width: double.infinity,
                        height: 50,
                        child: FilledButton(
                          onPressed: _save,
                          child: Text(isNew ? 'Create Task' : 'Update Task'),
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
