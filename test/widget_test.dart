import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:event_management_app/main.dart';

void main() {
  testWidgets('dashboard shows event check-in and scaffold navigation', (
    tester,
  ) async {
    await tester.pumpWidget(const GatherApp());

    expect(find.text('Good morning, Alex 👋'), findsOneWidget);
    expect(find.text('Scan to check in'), findsOneWidget);
    expect(find.byKey(const Key('scan-fab')), findsOneWidget);

    await tester.tap(find.byKey(const Key('nav-events')));
    await tester.pumpAndSettle();
    expect(find.text('Explore events'), findsOneWidget);

    await tester.tap(find.byKey(const Key('nav-tickets')));
    await tester.pumpAndSettle();
    expect(find.text('My tickets'), findsOneWidget);
    expect(find.text('Design Week 2026'), findsOneWidget);
  });

  testWidgets('events can be added to and removed from tickets', (
    tester,
  ) async {
    await tester.pumpWidget(const GatherApp());

    await tester.tap(find.byKey(const Key('nav-events')));
    await tester.pumpAndSettle();

    final designWeekButton = find.byKey(const Key('event-action-design-week'));
    await tester.tap(designWeekButton);
    await tester.pumpAndSettle();

    await tester.tap(find.byKey(const Key('nav-tickets')));
    await tester.pumpAndSettle();
    expect(find.text('Design Week 2026'), findsNothing);

    await tester.tap(find.byKey(const Key('nav-events')));
    await tester.pumpAndSettle();
    await tester.tap(designWeekButton);
    await tester.pumpAndSettle();

    await tester.tap(find.byKey(const Key('nav-tickets')));
    await tester.pumpAndSettle();
    expect(find.text('Design Week 2026'), findsOneWidget);
  });

  testWidgets('drawer navigation opens the event list', (tester) async {
    await tester.pumpWidget(const GatherApp());

    await tester.tap(find.byTooltip('Open menu'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Explore events'));
    await tester.pumpAndSettle();

    expect(find.text('Explore events'), findsOneWidget);
    expect(
      find.text('Good things happen when we get together.'),
      findsOneWidget,
    );
  });
}
