import 'package:flutter_test/flutter_test.dart';
import 'package:mad_project/main.dart';
import 'package:material_ui/material_ui.dart' show EditableText;
import 'package:shared_preferences/shared_preferences.dart';

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  setUp(() {
    SharedPreferences.setMockInitialValues({});
  });

  testWidgets('guest can open sections and add a schedule', (tester) async {
    await tester.pumpWidget(const RoutineNotesApp());
    await tester.pumpAndSettle();

    expect(find.text('Email'), findsNothing);
    expect(find.text('Password'), findsNothing);
    expect(find.text('Log In'), findsNothing);
    await tester.tap(find.text('Continue as guest'));
    await tester.pumpAndSettle();

    expect(find.text('Courses'), findsWidgets);
    await tester.tap(find.text('Schedule').last);
    await tester.pumpAndSettle();
    await tester.tap(find.text('Add schedule'));
    await tester.pumpAndSettle();
    await tester.enterText(find.byType(EditableText).at(0), '16:00');
    await tester.enterText(find.byType(EditableText).at(1), 'Review Flutter');
    await tester.enterText(
      find.byType(EditableText).at(2),
      'Practice helps reinforce the lesson.',
    );
    await tester.enterText(
      find.byType(EditableText).at(3),
      'Finish one exercise.',
    );
    await tester.tap(find.text('Add schedule').last);
    await tester.pumpAndSettle();
    await tester.scrollUntilVisible(find.text('Review Flutter'), 300);
    expect(find.text('Review Flutter'), findsOneWidget);
    expect(find.text('Finish one exercise.'), findsOneWidget);

    expect(find.text('WHY IT MATTERS'), findsWidgets);
    expect(find.text('WHAT TO DO'), findsWidgets);
    expect(find.text('Edit note'), findsWidgets);

    await tester.tap(find.text('Edit note').first);
    await tester.pumpAndSettle();
    expect(find.text('What to do'), findsOneWidget);
    await tester.enterText(
      find.byType(EditableText).last,
      'Review the first lecture chapter.',
    );
    await tester.tap(find.text('Save'));
    await tester.pumpAndSettle();
    expect(find.text('Review the first lecture chapter.'), findsOneWidget);

    await tester.tap(find.text('Goals').last);
    await tester.pumpAndSettle();
    expect(find.text('Weekly'), findsOneWidget);
    expect(find.text('Monthly'), findsOneWidget);
    expect(find.text('Yearly'), findsOneWidget);

    await tester.tap(find.text('Plans').last);
    await tester.pumpAndSettle();
    expect(find.text('Prepare for tomorrow’s classes'), findsOneWidget);
  });
}
