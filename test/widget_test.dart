import 'dart:io';

import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:event_management_app/main.dart';
import 'package:event_management_app/database/database_helper.dart';
import 'package:event_management_app/services/session_service.dart';
import 'package:path/path.dart' as path;
import 'package:sqflite_common_ffi/sqflite_ffi.dart';

void main() {
  test('event QR values identify only Gather events', () {
    expect(eventIdFromQrCode(eventQrCodeData(42)), 42);
    expect(eventIdFromQrCode('attendee:42'), isNull);
  });

  setUp(() async {
    sqfliteFfiInit();
    databaseFactory = databaseFactoryFfi;
    await databaseFactoryFfi.setDatabasesPath(
      path.join(Directory.systemTemp.path, 'gather_widget_tests'),
    );
    await DatabaseHelper.instance.close();
    await deleteDatabase(
      path.join(await getDatabasesPath(), 'smart_events.db'),
    );
    await DatabaseHelper.instance.database;
    SessionService.instance.signOut();
  });

  Future<void> loginAsAttendee(WidgetTester tester) async {
    await tester.pumpWidget(const GatherApp());
    await tester.pump();
    expect(find.text('Demo accounts · password 123456'), findsNothing);
    expect(find.text('Continue as attendee'), findsNothing);
    expect(find.text('Continue as organizer'), findsNothing);
    await tester.enterText(
      find.byType(TextFormField).at(0),
      'attendee@campus.edu',
    );
    await tester.enterText(find.byType(TextFormField).at(1), '123456');
    await tester.tap(find.text('Sign in'));
    await tester.pump();
    await tester.runAsync(
      () => Future<void>.delayed(const Duration(milliseconds: 500)),
    );
    await tester.pump();
    await tester.runAsync(
      () => Future<void>.delayed(const Duration(milliseconds: 500)),
    );
    await tester.pump();
    expect(find.text('Good morning, Alex 👋'), findsOneWidget);
  }

  testWidgets('organizer account opens event management and analytics', (
    tester,
  ) async {
    await tester.pumpWidget(const GatherApp());
    await tester.pump();
    await tester.enterText(
      find.byType(TextFormField).at(0),
      'organizer@campus.edu',
    );
    await tester.enterText(find.byType(TextFormField).at(1), '123456');
    await tester.tap(find.text('Sign in'));
    await tester.pump();
    await tester.runAsync(
      () => Future<void>.delayed(const Duration(milliseconds: 500)),
    );
    await tester.pump();
    await tester.runAsync(
      () => Future<void>.delayed(const Duration(milliseconds: 500)),
    );
    await tester.pump();
    await tester.runAsync(
      () => Future<void>.delayed(const Duration(seconds: 1)),
    );
    await tester.pumpAndSettle();

    expect(find.text('Organizer dashboard'), findsOneWidget);
    expect(find.text('Create event'), findsOneWidget);
    expect(find.text('Download event QR PDF'), findsOneWidget);
    expect(find.text('Show event QR on screen'), findsOneWidget);

    await tester.tap(find.text('Show event QR on screen'));
    await tester.pumpAndSettle();
    expect(
      find.text('Attendees can scan this QR code to check in.'),
      findsOneWidget,
    );
  });

  testWidgets('dashboard shows event check-in and scaffold navigation', (
    tester,
  ) async {
    await loginAsAttendee(tester);

    expect(find.text('Good morning, Alex 👋'), findsOneWidget);
    expect(find.text('Scan to check in'), findsOneWidget);
    expect(find.byKey(const Key('scan-fab')), findsOneWidget);

    await tester.tap(find.byKey(const Key('nav-events')));
    await tester.pumpAndSettle();
    expect(find.text('Explore events'), findsOneWidget);

    await tester.tap(find.byKey(const Key('nav-tickets')));
    await tester.pumpAndSettle();
    expect(find.text('My tickets'), findsOneWidget);
    expect(find.text('No tickets yet'), findsOneWidget);
  });

  testWidgets('RSVP creates a ticket with a digital pass', (tester) async {
    await loginAsAttendee(tester);

    await tester.tap(find.byKey(const Key('nav-events')));
    await tester.pumpAndSettle();

    final events = await tester.runAsync(
      DatabaseHelper.instance.getUpcomingEvents,
    );
    final event = events!.first;
    final eventButton = find.byKey(Key('event-action-${event.id}'));
    await tester.tap(eventButton);
    await tester.pump();
    await tester.runAsync(
      () => Future<void>.delayed(const Duration(milliseconds: 500)),
    );
    await tester.pump();
    await tester.runAsync(
      () => Future<void>.delayed(const Duration(milliseconds: 500)),
    );
    await tester.pump();

    await tester.tap(find.byKey(const Key('nav-tickets')));
    await tester.pumpAndSettle();
    expect(find.text(event.title), findsOneWidget);
    expect(find.text('Your event entry pass'), findsOneWidget);

    final checkIns = await tester.runAsync(() async {
      final attendee = await DatabaseHelper.instance.loginUser(
        'attendee@campus.edu',
        '123456',
      );
      final first = await DatabaseHelper.instance.checkInAttendeeForEvent(
        event.id!,
        attendee!.id!,
      );
      final duplicate = await DatabaseHelper.instance.checkInAttendeeForEvent(
        event.id!,
        attendee.id!,
      );
      return [first, duplicate];
    });
    expect(checkIns!.first.success, isTrue);
    expect(checkIns.last.success, isFalse);
  });

  testWidgets('drawer navigation opens the event list', (tester) async {
    await loginAsAttendee(tester);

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
