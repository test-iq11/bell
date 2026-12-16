import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:teacher_bell/main.dart';
import 'package:teacher_bell/domain.dart';
import 'package:teacher_bell/platform_service.dart';

void main() {
  for (final dark in [true, false]) {
    testWidgets(
      'floating dock respects system gestures and switches tabs, dark $dark',
      (tester) async {
        tester.view.physicalSize = const Size(320, 740);
        tester.view.devicePixelRatio = 1;
        tester.view.padding = const FakeViewPadding(bottom: 26);
        addTearDown(tester.view.resetPhysicalSize);
        addTearDown(tester.view.resetDevicePixelRatio);
        addTearDown(tester.view.resetPadding);
        await tester.pumpWidget(
          TeacherBellApp(
            initialState: PlannerState()
              ..large = true
              ..dark = dark,
            platformEnabled: false,
          ),
        );
        await tester.pumpAndSettle();
        final bar = find.byKey(const ValueKey('floating-navigation'));
        final rect = tester.getRect(bar);
        expect(rect.left, greaterThanOrEqualTo(14));
        expect(rect.right, lessThanOrEqualTo(306));
        expect(rect.bottom, lessThanOrEqualTo(702));
        for (final label in ['الجدول', 'السجل', 'الإعدادات', 'الرئيسية']) {
          final target = find.descendant(of: bar, matching: find.text(label));
          await tester.tap(target);
          await tester.pumpAndSettle();
          expect(tester.getRect(bar), rect);
          expect(tester.takeException(), isNull);
        }
        await tester.pumpWidget(const SizedBox());
      },
    );
  }
  testWidgets(
    'no motor remains visible after the visual preview, and stop cancels the native request',
    (tester) async {
      final platform =
          TestDefaultBinaryMessengerBinding.instance.defaultBinaryMessenger;
      final requests = <String>[];
      platform.setMockMethodCallHandler(DeviceService.channel, (call) async {
        switch (call.method) {
          case 'status':
            return {'vibrator': false};
          case 'logs':
            return <Object>[];
          case 'testVibration':
            requests.add(call.method);
            return false;
          case 'stopVibration':
            requests.add(call.method);
            return null;
          default:
            return null;
        }
      });
      addTearDown(
        () => platform.setMockMethodCallHandler(DeviceService.channel, null),
      );
      await tester.pumpWidget(TeacherBellApp(initialState: PlannerState()));
      await tester.pumpAndSettle();
      await tester.tap(find.byTooltip('إعدادات الهزاز'));
      await tester.pumpAndSettle();
      final test = find.text('تجربة النمط');
      await tester.ensureVisible(test);
      await tester.pumpAndSettle();
      await tester.tap(test);
      await tester.pump(const Duration(seconds: 2));
      await tester.pumpAndSettle();
      expect(find.textContaining('لم يعثر التطبيق على هزاز'), findsOneWidget);
      await tester.tap(test);
      await tester.pump();
      await tester.tap(find.text('إيقاف').first);
      await tester.pump(const Duration(seconds: 2));
      await tester.pumpAndSettle();
      expect(requests, ['testVibration', 'testVibration', 'stopVibration']);
      expect(find.text('أُوقف اختبار الهزاز.'), findsOneWidget);
      await tester.pumpWidget(const SizedBox());
    },
  );
}
