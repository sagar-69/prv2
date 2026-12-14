import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:prv2/main.dart';

Future<void> click(WidgetTester tester, String label) async {
  final all = find.text(label);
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
  final f = all.last;
  await tester.ensureVisible(f);
  await tester.tap(f);
  await tester.pumpAndSettle();
}

Future<void> signIn(WidgetTester tester) async {
  tester.view.physicalSize = const Size(390, 844);
  tester.view.devicePixelRatio = 1;
  addTearDown(tester.view.resetPhysicalSize);
  addTearDown(tester.view.resetDevicePixelRatio);
  await tester.pumpWidget(const UniVersePreview());
  await tester.enterText(
    find.byKey(const ValueKey('demo-email')),
    'student@campus.example',
  );
  await click(tester, 'Send demo code');
  await tester.enterText(find.byKey(const ValueKey('demo-code')), '123456');
  await click(tester, 'Verify code');
}

Future<void> openModule(WidgetTester tester, String label) async {
  await click(tester, 'Explore');
  await click(tester, label);
}

Future<void> goBack(WidgetTester tester) async {
  await tester.pageBack();
  await tester.pumpAndSettle();
}

void main() {
  testWidgets('community post and group-only alias room', (tester) async {
    await signIn(tester);
    await click(tester, 'What’s happening on campus?');
    await tester.enterText(
      find.byType(TextFormField).first,
      'Campus review post',
    );
    await tester.enterText(
      find.byType(TextFormField).last,
      'What can we improve?',
    );
    FocusManager.instance.primaryFocus?.unfocus();
    await tester.pumpAndSettle();
    await click(tester, 'Publish');
    await click(tester, 'Anonymous Rooms');
    await click(tester, 'Campus Commons');
    await click(tester, 'Join room with alias');
    expect(find.textContaining('Emerald Finch'), findsOneWidget);
    await tester.enterText(find.byType(TextField), 'Hi room!');
    await click(tester, 'Send message');
    expect(find.text('Hi room!'), findsOneWidget);
    expect(find.text('Direct message'), findsNothing);
  });

  testWidgets('classifieds chat opener is a draft; no checkout', (
    tester,
  ) async {
    await signIn(tester);
    await openModule(tester, 'Buy & Sell');
    await click(tester, 'DSA & OS book set');
    await click(tester, 'Chat with seller');
    await click(tester, 'Is this still available?');
    final field = tester.widget<TextField>(find.byType(TextField));
    expect(field.controller!.text, 'Hi, is this still available?');
    expect(find.text('Start a private demo conversation.'), findsOneWidget);
    await click(tester, 'Send message');
    expect(find.text('Hi, is this still available?'), findsOneWidget);
    expect(find.text('Checkout'), findsNothing);
    await goBack(tester);
    await goBack(tester);
    await goBack(tester);
    await click(tester, 'Messages');
    expect(find.text('Campus seller'), findsOneWidget);
  });

  testWidgets('finder privately reviews proof before opening pickup chat', (
    tester,
  ) async {
    await signIn(tester);
    await openModule(tester, 'Lost & Found');
    await click(tester, 'Wireless earbuds case');
    expect(find.text('Open pickup chat'), findsNothing);
    await click(tester, 'Review private claims');
    await click(tester, 'Approve claim');
    await click(tester, 'Arrange pickup');
    expect(find.text('About: Wireless earbuds case'), findsOneWidget);
    await goBack(tester);
    await goBack(tester);
    await click(tester, 'Confirm return');
    await click(tester, 'Confirm return');
    expect(find.text('Resolved'), findsOneWidget);
  });

  testWidgets(
    'events waitlist is not a registration; gallery is read-only as student',
    (tester) async {
      await signIn(tester);
      await openModule(tester, 'Events');
      await click(tester, 'Intro to Robotics');
      await click(tester, 'Join waitlist');
      await click(tester, 'Join waitlist');
      expect(find.text('Your status: Waitlisted'), findsOneWidget);
      expect(find.text('Your status: Registered'), findsNothing);
      await click(tester, 'Event photos');
      expect(find.text('No photos published yet.'), findsOneWidget);
      expect(find.text('Add sample photo'), findsNothing);
      expect(find.text('Choose event photo'), findsNothing);
    },
  );

  testWidgets('search finds a resource and opens its preview', (tester) async {
    await signIn(tester);
    await tester.tap(find.byTooltip('Campus search'));
    await tester.pumpAndSettle();
    await tester.enterText(find.byType(TextField), 'routing');
    await tester.pumpAndSettle();
    await click(tester, 'Computer Networks: Routing slides');
    await click(tester, 'Open preview');
    expect(find.text('Resource preview'), findsOneWidget);
    await click(tester, 'Bookmark resource');
    expect(find.text('Bookmarked in preview'), findsOneWidget);
  });

  testWidgets(
    'admin event gallery publishes a local preview that students can view',
    (tester) async {
      await signIn(tester);
      await click(tester, 'Profile');
      await click(tester, 'Demo admin mode');
      await openModule(tester, 'Events');
      await click(tester, 'Design Jam: Campus Edition');
      await click(tester, 'Event photos');
      await click(tester, 'Add sample photo');
      await tester.enterText(find.byType(TextField), 'Design Jam group photo');
      FocusManager.instance.primaryFocus?.unfocus();
      await tester.pumpAndSettle();
      await click(tester, 'Submit');
      await tester.pumpAndSettle();
      expect(find.text('Event photos'), findsOneWidget);
      expect(find.text('Design Jam group photo'), findsOneWidget);
      expect(find.widgetWithText(TextButton, 'Remove photo'), findsOneWidget);
      await goBack(tester);
      await goBack(tester);
      await goBack(tester);
      await click(tester, 'Profile');
      await click(tester, 'Demo admin mode');
      await openModule(tester, 'Events');
      await click(tester, 'Design Jam: Campus Edition');
      await click(tester, 'Event photos');
      expect(find.text('Design Jam group photo'), findsOneWidget);
      expect(find.text('Add sample photo'), findsNothing);
      expect(find.text('Remove photo'), findsNothing);
    },
  );

  testWidgets('publishes and cancels a shared cab through My Rides', (
    tester,
  ) async {
    await signIn(tester);
    await openModule(tester, 'Cab Pool');
    await click(tester, 'Organize a shared cab');
    final fields = find.byType(TextFormField);
    await tester.enterText(fields.at(1), 'Railway station');
    await tester.enterText(fields.at(2), 'Friday 10 AM');
    await click(tester, 'Publish ride');
    await click(tester, 'My Rides');
    await click(tester, 'IIITG → Railway station');
    await click(tester, 'Cancel ride');
    await click(tester, 'Cancel ride');
    expect(find.text('Canceled'), findsOneWidget);
  });
}
