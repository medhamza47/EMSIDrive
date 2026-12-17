import 'package:emsidrive_mobile/shared/widgets/in_app_banner.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';

import '../../helpers/pump_app.dart';

void main() {
  Future<void> showBanner(WidgetTester tester, {VoidCallback? onTap}) async {
    await pumpWidgetWithApp(
      tester,
      Builder(
        builder: (context) => Scaffold(
          body: Center(
            child: TextButton(
              onPressed: () => InAppBanner.show(
                context,
                leading: const Icon(Icons.chat),
                title: 'Nouveau message de Test Student',
                subtitle: 'Je pars de Targa dans 5 minutes !',
                onTap: onTap,
              ),
              child: const Text('show'),
            ),
          ),
        ),
      ),
    );
    await tester.tap(find.text('show'));
    // The banner stays 4 s, so wait for its slide-in only, not for it to settle.
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 400));
  }

  final banner = find.byKey(const ValueKey('in-app-banner'));

  testWidgets('shows the sender and a preview, then hides by itself', (tester) async {
    await showBanner(tester);

    expect(find.text('Nouveau message de Test Student'), findsOneWidget);
    expect(find.text('Je pars de Targa dans 5 minutes !'), findsOneWidget);

    await tester.pump(const Duration(seconds: 4));
    await tester.pumpAndSettle();
    expect(banner, findsNothing);
  });

  testWidgets('tapping opens the target and closes the banner', (tester) async {
    var opened = 0;
    await showBanner(tester, onTap: () => opened++);

    await tester.tap(banner);
    await tester.pumpAndSettle();

    expect(opened, 1);
    expect(banner, findsNothing);
  });

  testWidgets('swiping up dismisses it', (tester) async {
    await showBanner(tester);

    await tester.fling(banner, const Offset(0, -200), 1000);
    await tester.pumpAndSettle();

    expect(banner, findsNothing);
  });

  testWidgets('a new banner replaces the previous one', (tester) async {
    await showBanner(tester);
    await tester.tap(find.text('show'));
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 400));

    expect(banner, findsOneWidget);
  });
}
