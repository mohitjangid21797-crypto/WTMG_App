import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:wtmg_app/app/wtmg_app.dart';

void main() {
  testWidgets('WTMG clean-slate onboarding creates workspace and opens Home',
      (tester) async {
    await tester.pumpWidget(const WtmgApp());
    expect(find.text('Set Up Your Workspace'), findsOneWidget);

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

    expect(find.text('Hello Dr. Elena Alvarez'), findsOneWidget);
    expect(find.text('Ongoing Task'), findsOneWidget);
    expect(find.text('This Week'), findsOneWidget);
    expect(find.text('Dr. Elena Alvarez'), findsAtLeastNWidgets(1));
  });

  testWidgets('Home opens Schedule chronological timeline and month toggle',
      (tester) async {
    await tester.pumpWidget(const WtmgApp());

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

    final scheduleBtn = find.text('Schedule').first;
    await tester.ensureVisible(scheduleBtn);
    await tester.tap(scheduleBtn);
    await tester.pumpAndSettle();

    expect(find.text('Schedule'), findsAtLeastNWidgets(1));
    expect(find.text('Daily Timeline'), findsOneWidget);
    expect(find.text('Month Grid'), findsOneWidget);
  });
}
