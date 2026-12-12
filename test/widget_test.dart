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

    await tester.tap(find.text('Create Workspace'));
    await tester.pumpAndSettle();

    expect(find.text('WTMG'), findsAtLeastNWidgets(1));
    expect(find.text("Today's Tasks"), findsOneWidget);
    expect(find.text('Dr. Elena Alvarez'), findsAtLeastNWidgets(1));
  });
}
