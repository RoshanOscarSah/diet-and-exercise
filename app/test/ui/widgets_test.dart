import 'package:diet_exercise/ui/theme.dart';
import 'package:diet_exercise/ui/widgets/parts.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';

/// Shared widgets: the reminder time wheel and the value tiles.
void main() {
  Future<void> show(WidgetTester tester, Widget child) async {
    await tester.binding.setSurfaceSize(const Size(430, 932));
    addTearDown(() => tester.binding.setSurfaceSize(null));
    await tester.pumpWidget(
      MaterialApp(
        theme: buildTheme(),
        home: Scaffold(body: Center(child: child)),
      ),
    );
  }

  testWidgets('the time wheel shows hours as two digits and returns the '
      'picked minute, or -1 for Clear', (tester) async {
    int? result = 0;
    await show(
      tester,
      Builder(
        builder: (context) => TextButton(
          onPressed: () async => result = await showTimeWheel(
            context,
            title: 'Weigh-in',
            initialMinute: 7 * 60 + 30,
          ),
          child: const Text('open'),
        ),
      ),
    );
    await tester.tap(find.text('open'));
    await tester.pumpAndSettle();

    expect(find.text('07'), findsOneWidget);
    expect(find.text('7'), findsNothing);
    expect(find.text('30'), findsOneWidget);

    await tester.tap(find.text('Done'));
    await tester.pumpAndSettle();
    expect(result, 7 * 60 + 30);

    await tester.tap(find.text('open'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Clear'));
    await tester.pumpAndSettle();
    expect(result, -1);
  });

  testWidgets('a value tile keeps its unit apart from the number', (
    tester,
  ) async {
    await show(
      tester,
      ValueTile(
        label: 'Share of Move that counts',
        value: '75',
        unit: '%',
        onTap: () {},
      ),
    );
    final text = tester.widget<Text>(
      find
          .descendant(of: find.byType(ValueTile), matching: find.byType(Text))
          .at(1),
    );
    final spans = (text.textSpan! as TextSpan).children!.cast<TextSpan>();
    expect([for (final s in spans) s.text], ['75', ' %']);
    expect(spans.first.style!.fontFeatures, isNull);
  });
}
