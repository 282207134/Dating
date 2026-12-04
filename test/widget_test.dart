import 'package:dating/app.dart';
import 'package:dating/core/state.dart';
import 'package:dating/screens/profile.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  void phone(WidgetTester tester) {
    tester.view.physicalSize = const Size(360, 760);
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.resetPhysicalSize);
    addTearDown(tester.view.resetDevicePixelRatio);
  }

  testWidgets('all design routes render in both themes on a phone', (
    tester,
  ) async {
    phone(tester);
    final state = DatingState();
    final navigation = GlobalKey<NavigatorState>();
    await tester.pumpWidget(
      DatingApp(state: state, navigatorKey: navigation, holdSplash: true),
    );

    for (final theme in [ThemeMode.light, ThemeMode.dark]) {
      state.change(() => state.theme = theme);
      for (final screen in Screen.values) {
        navigation.currentState!.pushNamedAndRemoveUntil(
          screen.name,
          (_) => false,
        );
        await tester.pumpAndSettle();
        expect(tester.takeException(), isNull, reason: '$screen in $theme');
        if (screen == Screen.photos || screen == Screen.editProfile) {
          final colors = tester
              .widgetList<Material>(
                find.descendant(
                  of: find.byType(PhotoGrid),
                  matching: find.byType(Material),
                ),
              )
              .map((cell) => cell.color);
          const dark = Color(0xff282828);
          const light = Color(0xffeeeeee);
          expect(colors, contains(theme == ThemeMode.dark ? dark : light));
          expect(
            colors,
            isNot(contains(theme == ThemeMode.dark ? light : dark)),
          );
        }
      }
    }
    await tester.pumpWidget(const SizedBox.shrink());
    state.dispose();
  });

  testWidgets(
    'validates login, matches a person, sends and reopens a message',
    (tester) async {
      phone(tester);
      final state = DatingState();
      await tester.pumpWidget(DatingApp(state: state));
      await tester.pump(const Duration(milliseconds: 1200));
      await tester.pumpAndSettle();

      await tester.tap(find.text('Login'));
      await tester.pumpAndSettle();
      await tester.tap(find.widgetWithText(TextButton, 'Login'));
      await tester.pumpAndSettle();
      expect(find.text('Enter a valid email address'), findsOneWidget);

      await tester.enterText(
        find.byType(TextFormField).first,
        'dating@example.com',
      );
      await tester.enterText(find.byType(TextFormField).last, 'test123');
      await tester.tap(find.widgetWithText(TextButton, 'Login'));
      await tester.pumpAndSettle();
      expect(find.text('Kyara Moana, 21'), findsOneWidget);

      await tester.tap(find.byIcon(Icons.favorite));
      await tester.pumpAndSettle();
      expect(find.text('Congrats it’s a Match'), findsOneWidget);

      await tester.tap(find.text('Send Message'));
      await tester.pumpAndSettle();
      await tester.enterText(find.byType(TextField), 'See you this weekend!');
      await tester.tap(find.byTooltip('Send'));
      await tester.pumpAndSettle();
      expect(state.messages[kyara.name], ['See you this weekend!']);

      await tester.tap(find.byTooltip('Back'));
      await tester.pumpAndSettle();
      await tester.tap(find.byTooltip('Chat'));
      await tester.pumpAndSettle();
      expect(find.text('See you this weekend!'), findsOneWidget);
      await tester.tap(find.text('Kyara Moana'));
      await tester.pumpAndSettle();
      expect(find.text('Kyara Moana'), findsOneWidget);
      await tester.pumpWidget(const SizedBox.shrink());
      state.dispose();
    },
  );
}
