import 'package:material_ui/material_ui.dart';
import '../../app/app_theme.dart';
import '../../core/constants/app_colors.dart';
import '../../core/navigation/route_names.dart';
import '../../core/widgets/app_card.dart';
import '../../core/widgets/app_empty_state.dart';
import '../../core/widgets/editorial_hero_widgets.dart';
import '../../data/models/work_list.dart';
import '../../state/app_state.dart';
import 'widgets/list_card.dart';

class ListsScreen extends StatefulWidget {
  const ListsScreen({
    super.key,
    this.embeddedInHub = false,
  });

  final bool embeddedInHub;

  @override
  State<ListsScreen> createState() => _ListsScreenState();
}

class _ListsScreenState extends State<ListsScreen> {
  String _tab = 'all';

  @override
  Widget build(BuildContext context) {
    final appState = AppStateScope.of(context);
    final theme = Theme.of(context);
    final isDark = theme.brightness == Brightness.dark;
    final accent = AppColors.accent(isDark);
    final currentUser = appState.userState.currentUser;
    final visibleLists = appState.visibleLists;

    final filteredLists = visibleLists.where((l) {
      if (_tab == 'personal') return l.type == WorkListType.personal;
      if (_tab == 'work') return l.type == WorkListType.work;
      return true;
    }).toList();

    final tabs = const [
      ('all', 'All Visible'),
      ('personal', 'Personal'),
      ('work', 'Work Lists'),
      ('catalog', 'Templates'),
    ];

    final workCount =
        visibleLists.where((l) => l.type == WorkListType.work).length;
    final pct = visibleLists.isEmpty
        ? 0
        : ((workCount / visibleLists.length) * 100).round();

    return Scaffold(
      body: SafeArea(
        top: !widget.embeddedInHub,
        bottom: false,
        child: SingleChildScrollView(
          child: Center(
            child: ConstrainedBox(
              constraints: const BoxConstraints(maxWidth: 1120),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  EditorialTopBar(
                    leadingLine: 'Organize',
                    accentLine: 'Work Lists',
                    subtitle: '${visibleLists.length} accessible lists',
                    avatarInitials: currentUser.initials,
                    avatarColor: currentUser.avatarColor,
                    unreadCount: appState.notificationState.unreadCount,
                    onAvatarTap: () => Navigator.of(context).pushNamed(
                      RouteNames.profile,
                      arguments: currentUser.id,
                    ),
                    onSearchTap: () =>
                        Navigator.of(context).pushNamed(RouteNames.search),
                    onNotificationsTap: () => Navigator.of(context)
                        .pushNamed(RouteNames.notifications),
                  ),
                  Padding(
                    padding: const EdgeInsets.fromLTRB(16, 4, 16, 88),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.stretch,
                      children: [
                        TealProgressHeroCard(
                          headline:
                              '${visibleLists.length} lists keeping research structured',
                          subtitle:
                              '$workCount shared work lists · ${visibleLists.length - workCount} personal',
                          buttonLabel: 'Create New List',
                          onButtonTap: () => Navigator.of(context)
                              .pushNamed(RouteNames.listEdit),
                          progressPercent: pct,
                          centerLabel: '${visibleLists.length}',
                        ),
                        const SizedBox(height: 16),
                        SingleChildScrollView(
                          scrollDirection: Axis.horizontal,
                          child: Row(
                            children: tabs.map((t) {
                              final selected = _tab == t.$1;
                              return Padding(
                                padding: const EdgeInsets.only(right: 8),
                                child: ChoiceChip(
                                  label: Text(t.$2),
                                  selected: selected,
                                  showCheckmark: false,
                                  onSelected: (_) =>
                                      setState(() => _tab = t.$1),
                                ),
                              );
                            }).toList(),
                          ),
                        ),
                        const SizedBox(height: 16),
                        if (_tab == 'catalog')
                          Column(
                            crossAxisAlignment: CrossAxisAlignment.stretch,
                            children: [
                              Text(
                                'List Templates',
                                style: theme.textTheme.titleMedium?.copyWith(
                                  fontWeight: FontWeight.w800,
                                ),
                              ),
                              const SizedBox(height: 4),
                              Text(
                                'Start a new list pre-seeded with structured research tasks.',
                                style: theme.textTheme.bodySmall?.copyWith(
                                  color: AppColors.mutedText(isDark),
                                ),
                              ),
                              const SizedBox(height: 12),
                              ...List.generate(
                                appState.listState.templates.length,
                                (i) {
                                  final tpl = appState.listState.templates[i];
                                  final useSubtle = i.isEven;
                                  return Padding(
                                    padding: const EdgeInsets.only(bottom: 10),
                                    child: AppCard(
                                      backgroundColor: useSubtle
                                          ? AppColors.subtleSurface(isDark)
                                          : AppColors.surface(isDark),
                                      showShadow: true,
                                      child: Row(
                                        crossAxisAlignment:
                                            CrossAxisAlignment.start,
                                        children: [
                                          Container(
                                            width: 44,
                                            height: 44,
                                            decoration: BoxDecoration(
                                              color: useSubtle
                                                  ? AppColors.surface(isDark)
                                                  : AppColors.subtleSurface(
                                                      isDark,
                                                    ),
                                              borderRadius:
                                                  BorderRadius.circular(14),
                                              border: Border.all(
                                                color: AppColors.border(isDark),
                                              ),
                                            ),
                                            child: Icon(
                                              Icons
                                                  .auto_awesome_mosaic_outlined,
                                              color: accent,
                                              size: 20,
                                            ),
                                          ),
                                          const SizedBox(width: 12),
                                          Expanded(
                                            child: Column(
                                              crossAxisAlignment:
                                                  CrossAxisAlignment.start,
                                              children: [
                                                Text(
                                                  tpl.name,
                                                  style: theme
                                                      .textTheme.titleSmall
                                                      ?.copyWith(
                                                    fontWeight: FontWeight.w800,
                                                  ),
                                                ),
                                                const SizedBox(height: 4),
                                                Text(
                                                  tpl.description,
                                                  style: theme
                                                      .textTheme.bodySmall
                                                      ?.copyWith(
                                                    color: AppColors.mutedText(
                                                      isDark,
                                                    ),
                                                  ),
                                                ),
                                                const SizedBox(height: 6),
                                                Text(
                                                  '${tpl.defaultType.label} list · ${tpl.sampleTaskTitles.length} starter tasks',
                                                  style: theme
                                                      .textTheme.labelSmall
                                                      ?.copyWith(
                                                    fontFeatures:
                                                        AppTheme.tabularFeatures,
                                                  ),
                                                ),
                                              ],
                                            ),
                                          ),
                                          const SizedBox(width: 12),
                                          FilledButton(
                                            onPressed: () {
                                              final created = appState
                                                  .createListFromTemplate(tpl);
                                              Navigator.of(context).pushNamed(
                                                RouteNames.listDetail,
                                                arguments: created.id,
                                              );
                                            },
                                            child: const Text('Use'),
                                          ),
                                        ],
                                      ),
                                    ),
                                  );
                                },
                              ),
                              const SizedBox(height: 20),
                              Text(
                                'Categories',
                                style: theme.textTheme.titleMedium?.copyWith(
                                  fontWeight: FontWeight.w800,
                                ),
                              ),
                              const SizedBox(height: 10),
                              ...appState.listState.categories.map(
                                (cat) => Padding(
                                  padding: const EdgeInsets.only(bottom: 8),
                                  child: AppCard(
                                    showShadow: true,
                                    padding: const EdgeInsets.all(14),
                                    child: Row(
                                      children: [
                                        Container(
                                          width: 40,
                                          height: 40,
                                          decoration: BoxDecoration(
                                            color: cat.displayColor
                                                .withAlpha(24),
                                            borderRadius:
                                                BorderRadius.circular(12),
                                          ),
                                          child: Icon(
                                            cat.iconData,
                                            color: cat.displayColor,
                                            size: 20,
                                          ),
                                        ),
                                        const SizedBox(width: 12),
                                        Expanded(
                                          child: Column(
                                            crossAxisAlignment:
                                                CrossAxisAlignment.start,
                                            children: [
                                              Text(
                                                cat.name,
                                                style:
                                                    theme.textTheme.titleSmall,
                                              ),
                                              Text(
                                                cat.description,
                                                style: theme.textTheme.bodySmall
                                                    ?.copyWith(
                                                  color: AppColors.mutedText(
                                                    isDark,
                                                  ),
                                                ),
                                              ),
                                            ],
                                          ),
                                        ),
                                      ],
                                    ),
                                  ),
                                ),
                              ),
                            ],
                          )
                        else if (filteredLists.isEmpty)
                          AppCard(
                            showShadow: true,
                            child: AppEmptyState(
                              title: 'No lists in this view',
                              message:
                                  'Personal lists belonging to other members remain private unless explicitly shared.',
                              action: FilledButton.icon(
                                onPressed: () => Navigator.of(context)
                                    .pushNamed(RouteNames.listEdit),
                                icon: const Icon(Icons.add_rounded),
                                label: const Text('Create List'),
                              ),
                            ),
                          )
                        else
                          Column(
                            children: [
                              for (var i = 0; i < filteredLists.length; i++)
                                Padding(
                                  padding: EdgeInsets.only(
                                    bottom: i == filteredLists.length - 1
                                        ? 0
                                        : 12,
                                  ),
                                  child: ListCard(
                                    workList: filteredLists[i],
                                    usePeachTone: i.isEven,
                                  ),
                                ),
                            ],
                          ),
                      ],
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
