import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:prv2/main.dart';

Future<void> tapText(WidgetTester tester, String text) async {
  final all = find.text(text);
  if (all.evaluate().isEmpty) {
    await tester.scrollUntilVisible(
      all,
      160,
      scrollable: find
          .byWidgetPredicate(
            (widget) =>
                widget is Scrollable &&
                widget.axisDirection == AxisDirection.down,
          )
          .first,
    );
  }
  final target = all.last;
  await tester.ensureVisible(target);
  await tester.tap(target);
  await tester.pumpAndSettle();
}

Future<void> openRide(WidgetTester tester) async {
  await tester.pumpWidget(const UniVersePreview());
  await tester.enterText(
    find.byKey(const ValueKey('demo-email')),
    'student@campus.example',
  );
  await tapText(tester, 'Send demo code');
  await tester.enterText(find.byKey(const ValueKey('demo-code')), '123456');
  await tapText(tester, 'Verify code');
  expect(find.text('Your campus, connected'), findsOneWidget);
  await tapText(tester, 'Explore campus');
  await tapText(tester, 'Cab Pool');
  await tapText(tester, 'IIITG → Guwahati Airport');
}

void main() {
  testWidgets('sign-in offers validation, resend and change email', (
    tester,
  ) async {
    await tester.pumpWidget(const UniVersePreview());
    await tapText(tester, 'Send demo code');
    expect(find.text('Enter a complete email address.'), findsOneWidget);
    await tester.enterText(
      find.byKey(const ValueKey('demo-email')),
      'student@campus.example',
    );
    await tapText(tester, 'Send demo code');
    await tester.enterText(find.byKey(const ValueKey('demo-code')), '654321');
    await tapText(tester, 'Verify code');
    expect(find.text('Use 123456 for this preview.'), findsOneWidget);
    await tapText(tester, 'Resend demo code');
    expect(find.text('Demo code refreshed. Use 123456.'), findsOneWidget);
    await tapText(tester, 'Change email');
    expect(find.byKey(const ValueKey('demo-email')), findsOneWidget);
  });

  testWidgets('request holds no seat; approval unlocks local ride chat', (
    tester,
  ) async {
    await openRide(tester);
    await tapText(tester, 'Request a seat');
    await tapText(tester, 'Send request');
    expect(find.text('Request sent · Seat not reserved'), findsOneWidget);
    expect(find.text('2 seats open'), findsOneWidget);
    expect(find.text('Open ride chat'), findsNothing);
    await tapText(tester, 'Organizer view (demo)');
    await tapText(tester, 'Approve 1 seat');
    await tapText(tester, 'Back to ride');
    expect(find.text('Seat confirmed'), findsOneWidget);
    expect(find.text('1 seat open'), findsOneWidget);
    await tapText(tester, 'Open ride chat');
    await tester.enterText(
      find.byKey(const ValueKey('ride-message')),
      'See you at the gate.',
    );
    await tapText(tester, 'Send in demo');
    expect(find.text('See you at the gate.'), findsOneWidget);
  });

  testWidgets('decline and withdraw leave the seat count unchanged', (
    tester,
  ) async {
    await openRide(tester);
    await tapText(tester, 'Request a seat');
    await tapText(tester, 'Send request');
    await tapText(tester, 'Organizer view (demo)');
    await tapText(tester, 'Decline request');
    await tapText(tester, 'Back to ride');
    expect(find.text('Request declined'), findsOneWidget);
    expect(find.text('2 seats open'), findsOneWidget);
    await tapText(tester, 'Request a seat');
    await tapText(tester, 'Send request');
    await tapText(tester, 'Withdraw request');
    expect(
      find.text('Request a seat to join this campus ride.'),
      findsOneWidget,
    );
    expect(find.text('2 seats open'), findsOneWidget);
  });

  testWidgets('390px preview fits at 1.4x text size', (tester) async {
    tester.view.physicalSize = const Size(390, 844);
    tester.view.devicePixelRatio = 1;
    tester.platformDispatcher.textScaleFactorTestValue = 1.4;
    addTearDown(tester.view.resetPhysicalSize);
    addTearDown(tester.view.resetDevicePixelRatio);
    addTearDown(tester.platformDispatcher.clearTextScaleFactorTestValue);
    await openRide(tester);
    expect(tester.takeException(), isNull);
  });
}
