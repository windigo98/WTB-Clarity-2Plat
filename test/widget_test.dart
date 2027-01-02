import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:wtb_clarity/main.dart';
import 'package:wtb_clarity/src/data/store.dart';
import 'package:wtb_clarity/src/screens/settings.dart';
import 'package:wtb_clarity/src/services/gateways.dart';
import 'package:wtb_clarity/src/state/app_state.dart';
import 'package:wtb_clarity/src/widgets/common.dart';

void main() {
  testWidgets('today lists the first habit and checks it in', (tester) async {
    final state = AppState(
      MemoryStore(),
      const PurchaseGateway(),
      const CrewGateway(),
      clock: () => DateTime(2026, 10, 13, 9),
    );
    await state.load();
    state.finishOnboarding(name: 'Ada', habitName: 'Drink water', glyph: '💧');

    await tester.pumpWidget(ClarityApp(state: state));
    expect(find.text('Drink water'), findsOneWidget);
    await tester.scrollUntilVisible(find.byKey(Key('check-${state.data.habits.single.id}')), 200);
    await tester.tap(find.byKey(Key('check-${state.data.habits.single.id}')));
    await tester.pump();
    expect(state.data.habits.single.checkIns, isNotEmpty);
    expect(find.byIcon(Icons.check_circle), findsWidgets);
    expect(find.text('Done today. Tap to undo.'), findsOneWidget);

    await tester.tap(find.byKey(Key('check-${state.data.habits.single.id}')));
    await tester.pump();
    expect(state.data.habits.single.checkIns, isEmpty);
    expect(state.data.profile.xp, 0);
    expect(find.byIcon(Icons.circle_outlined), findsWidgets);
  });

  testWidgets('screen readers get a check-off name and the keep-progress card', (tester) async {
    final semantics = tester.ensureSemantics();

    final state = AppState(
      MemoryStore(),
      const PurchaseGateway(),
      const CrewGateway(),
      clock: () => DateTime(2026, 10, 13, 9),
    );
    await state.load();
    state.finishOnboarding(name: 'Ada', habitName: 'Drink water', glyph: '💧');

    await tester.pumpWidget(ClarityApp(state: state));
    final check = find.byKey(Key('check-${state.data.habits.single.id}'));
    await tester.scrollUntilVisible(check, 200);
    expect(find.bySemanticsLabel('Check off Drink water'), findsOneWidget);
    expect(find.bySemanticsLabel('Drink water, not done'), findsOneWidget);

    await tester.tap(find.text('Keep'));
    await tester.pump();
    await tester.scrollUntilVisible(find.text('Settings'), 250);
    await tester.tap(find.text('Settings'));
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 400));
    final settingsList = find.descendant(
      of: find.byType(SettingsPage),
      matching: find.byWidgetPredicate((widget) => widget is Scrollable && widget.key == null),
    );
    await tester.scrollUntilVisible(find.text('Keep your progress'), 400, scrollable: settingsList);
    expect(find.text('Keep your progress'), findsOneWidget);
    expect(find.textContaining('Open WTB Clarity 2plat from the new icon.'), findsOneWidget);
    expect(
      find.text(
        'Your habits stay on this phone. Use Export data before you switch phones, then Import / restore on the new phone.',
      ),
      findsOneWidget,
    );
    semantics.dispose();
  });

  testWidgets('copyright footer shows the 2027 WingsCrew notice', (tester) async {
    await tester.pumpWidget(
      const MaterialApp(
        home: Scaffold(body: CopyrightFooter()),
      ),
    );
    expect(
      find.text('© 2027 WingsCrew. All rights reserved.', findRichText: true),
      findsOneWidget,
    );
    expect(find.textContaining('2026', findRichText: true), findsNothing);
  });
}
