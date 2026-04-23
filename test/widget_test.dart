import 'package:flutter_test/flutter_test.dart';
import 'package:campingbuddy_mobile/main.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

void main() {
  testWidgets('App renders splash screen', (WidgetTester tester) async {
    await tester.pumpWidget(const ProviderScope(child: CampingBuddyApp()));
    await tester.pump();
    expect(find.text('CampingBuddy'), findsAny);
  });
}
