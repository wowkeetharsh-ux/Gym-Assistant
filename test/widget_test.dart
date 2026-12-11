import 'package:flutter_test/flutter_test.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:gym_assistant/main.dart';

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  testWidgets('shows workout goal onboarding on first launch', (tester) async {
    SharedPreferences.setMockInitialValues({});
    final prefs = await SharedPreferences.getInstance();
    await tester.pumpWidget(GymAssistantApp(prefs: prefs));
    await tester.pumpAndSettle();
    expect(find.text('Let’s set your target.'), findsOneWidget);
    expect(find.text('CREATE MY PLAN'), findsOneWidget);
  });
}
