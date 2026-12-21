import 'package:material_ui/material_ui.dart';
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
                        if (filteredLists.isEmpty)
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
