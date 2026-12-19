import 'package:flutter_test/flutter_test.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:sakina/main.dart';

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  setUp(() => SharedPreferences.setMockInitialValues({}));

  testWidgets('SAKINA opens its Arabic home screen', (tester) async {
    await tester.pumpWidget(const SakinaApp());
    await tester.pump(const Duration(milliseconds: 60));
    expect(find.text('سَكِينَة'), findsOneWidget);
    expect(find.text('ابدأ التسبيح'), findsOneWidget);
  });

  testWidgets('tasbeeh counter increments on touch', (tester) async {
    await tester.pumpWidget(const SakinaApp());
    await tester.pump(const Duration(milliseconds: 60));
    await tester.tap(find.text('السبحة').last);
    await tester.pump(const Duration(milliseconds: 60));
    expect(find.text('0'), findsOneWidget);
    await tester.tap(find.text('اضغط للتسبيح'));
    await tester.pump(const Duration(milliseconds: 60));
    expect(find.text('1'), findsOneWidget);
  });
}
