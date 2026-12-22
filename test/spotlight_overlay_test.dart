import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:todolist/onboarding/widgets/spotlight_overlay.dart';

void main() {
  testWidgets('spotlight tooltip stays within narrow and landscape screens', (
    tester,
  ) async {
    tester.view.devicePixelRatio = 1;
    tester.view.physicalSize = const Size(320, 640);
    addTearDown(tester.view.resetPhysicalSize);
    addTearDown(tester.view.resetDevicePixelRatio);

    final targetKey = GlobalKey();
    await tester.pumpWidget(
      MaterialApp(
        home: Scaffold(
          body: Stack(
            children: [
              Align(
                alignment: Alignment.bottomCenter,
                child: Container(
                  key: targetKey,
                  width: 100,
                  height: 54,
                  color: Colors.amber,
                  child: const Center(child: Text('Target control')),
                ),
              ),
              SpotlightOverlay(
                targetKey: targetKey,
                targetIdentity: '/test',
                title: 'Spotlight feature',
                description: 'This short explanation points to the feature.',
                progressStep: 2,
                progressTotal: 5,
                isFinalMessage: false,
                canGoBack: true,
                onNext: () async {},
                onBack: () async {},
                onSkip: () async {},
              ),
            ],
          ),
        ),
      ),
    );
    await tester.pumpAndSettle();

    expect(find.text('Spotlight feature'), findsOneWidget);
    expect(find.text('2 of 5'), findsOneWidget);
    _expectInsideViewport(
      tester,
      find.text('This short explanation points to the feature.'),
    );

    tester.view.physicalSize = const Size(800, 480);
    await tester.pump();
    await tester.pumpAndSettle();

    _expectInsideViewport(
      tester,
      find.text('This short explanation points to the feature.'),
    );
  });
}

void _expectInsideViewport(WidgetTester tester, Finder finder) {
  final rect = tester.getRect(finder);
  expect(rect.left, greaterThanOrEqualTo(0));
  expect(rect.top, greaterThanOrEqualTo(0));
  expect(rect.right, lessThanOrEqualTo(tester.view.physicalSize.width));
  expect(rect.bottom, lessThanOrEqualTo(tester.view.physicalSize.height));
}
