import 'package:flutter_test/flutter_test.dart';
import 'package:wtmg_app/app/wtmg_app.dart';

void main() {
  testWidgets('WTMG home screen renders demo workspace', (tester) async {
    await tester.pumpWidget(const WtmgApp());
    expect(find.text('WTMG'), findsAtLeastNWidgets(1));
    expect(find.text('Demo data'), findsAtLeastNWidgets(1));
    expect(find.text("Today's Tasks"), findsOneWidget);
  });
}
