import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:wtmg_app/app/wtmg_app.dart';
import 'package:wtmg_app/core/storage/session_storage.dart';

void main() {
  testWidgets(
      'WTMG local offline onboarding creates workspace in light dashboard mode and restores across restarts',
      (tester) async {
    final storage = MemorySessionStorage();

    await tester.pumpWidget(WtmgApp(sessionStorage: storage));
    await tester.pumpAndSettle();

    expect(find.text('Set Up Your Workspace'), findsOneWidget);
    expect(find.text('Continue'), findsOneWidget);

    final context = tester.element(find.text('Set Up Your Workspace'));
    expect(Theme.of(context).brightness, Brightness.light);

    await tester.tap(find.text('Local Offline'));
    await tester.pumpAndSettle();

    await tester.enterText(
      find.widgetWithText(TextFormField, 'Full Name'),
      'Dr. Elena Alvarez',
    );
    await tester.enterText(
      find.widgetWithText(TextFormField, 'Institutional Email'),
      'elena@university.edu',
    );

    final createBtn = find.text('Create Workspace');
    await tester.ensureVisible(createBtn);
    await tester.tap(createBtn);
    await tester.pumpAndSettle();

    expect(find.text('Projects Timeline'), findsOneWidget);
    expect(find.text('Task Status'), findsOneWidget);
    expect(find.text('Project Progress'), findsOneWidget);
    expect(find.text("Today's Activity List"), findsOneWidget);
    expect(find.text('Team Insights'), findsOneWidget);
    expect(find.text('Time Tracker'), findsOneWidget);
    expect(find.textContaining('Dr. Elena Alvarez'), findsAtLeastNWidgets(1));

    // Simulate app restart using the same storage instance.
    await tester.pumpWidget(
      WtmgApp(key: const ValueKey('restarted'), sessionStorage: storage),
    );
    await tester.pumpAndSettle();

    expect(find.text('Set Up Your Workspace'), findsNothing);
    expect(find.text('Projects Timeline'), findsOneWidget);
  });

  testWidgets('Phone Quick Create opens sheet and Home opens Schedule timeline',
      (tester) async {
    tester.view.physicalSize = const Size(412, 915);
    tester.view.devicePixelRatio = 1.0;
    addTearDown(tester.view.reset);

    final storage = MemorySessionStorage();
    await tester.pumpWidget(WtmgApp(sessionStorage: storage));
    await tester.pumpAndSettle();

    await tester.tap(find.text('Local Offline'));
    await tester.pumpAndSettle();

    await tester.enterText(
      find.widgetWithText(TextFormField, 'Full Name'),
      'Dr. Marcus Chen',
    );
    await tester.enterText(
      find.widgetWithText(TextFormField, 'Institutional Email'),
      'mchen@university.edu',
    );

    final createBtn = find.text('Create Workspace');
    await tester.ensureVisible(createBtn);
    await tester.tap(createBtn);
    await tester.pumpAndSettle();

    final createFab = find.byTooltip('Create new');
    await tester.tap(createFab);
    await tester.pumpAndSettle();
    expect(find.text('Quick Create'), findsOneWidget);
    expect(find.text('Create New Task'), findsOneWidget);

    await tester.tapAt(const Offset(20, 20));
    await tester.pumpAndSettle();

    final scheduleBtn = find.byTooltip('Schedule');
    await tester.ensureVisible(scheduleBtn);
    await tester.tap(scheduleBtn);
    await tester.pumpAndSettle();

    expect(find.text('Schedule'), findsAtLeastNWidgets(1));
    expect(find.text('Daily Timeline'), findsOneWidget);
    expect(find.text('Month Grid'), findsOneWidget);
  });
}
