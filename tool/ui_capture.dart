import 'dart:io';
import 'dart:ui' as ui;
import 'package:flutter/material.dart';
import 'package:flutter/rendering.dart';
import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:teacher_bell/main.dart';
import 'package:teacher_bell/domain.dart';

void main() {
  testWidgets('Check the Arabic phone screen using the bundled typeface', (
    tester,
  ) async {
    const size = Size(390, 864);
    tester.view.devicePixelRatio = 3;
    tester.view.physicalSize = size * 3;
    final key = GlobalKey();
    final time = DateTime(2026, 12, 15, 9, 7, 25);
    final state = PlannerState()..enabled = true;
    final day = dayIndex(time);
    final names = [
      'اللغة العربية',
      'الرياضيات',
      'العلوم',
      'اللغة الإنكليزية',
      'الاجتماعيات',
      'التربية الفنية',
    ];
    for (var i = 0; i < names.length; i++) {
      state.week[day][i] = state.week[day][i].copyWith(
        subject: names[i],
        enabled: true,
        grade: 'الصف ${['الرابع', 'الخامس', 'السادس'][i % 3]}',
        section: i.isEven ? 'أ' : 'ب',
        place: 'قاعة ${i + 6}',
      );
    }
    await tester.runAsync(() async {
      await (FontLoader(
        'Alexandria',
      )..addFont(rootBundle.load('assets/Alexandria.ttf'))).load();
      await (FontLoader(
        'MaterialIcons',
      )..addFont(rootBundle.load('fonts/MaterialIcons-Regular.otf'))).load();
    });
    final old = debugDisableShadows;
    debugDisableShadows = false;
    await tester.pumpWidget(
      RepaintBoundary(
        key: key,
        child: TeacherBellApp(
          initialState: state,
          readTime: () => time,
          platformEnabled: false,
        ),
      ),
    );
    await tester.pumpAndSettle();
    await tester.runAsync(() async {
      final el = tester.element(find.byType(Scaffold).first);
      await precacheImage(const AssetImage('assets/campus.png'), el);
    });
    await tester.pumpAndSettle();
    Future<void> capture(String file, double ratio) async {
      final boundary =
          key.currentContext!.findRenderObject()! as RenderRepaintBoundary;
      await tester.runAsync(() async {
        final frame = await boundary.toImage(pixelRatio: ratio);
        final data = await frame.toByteData(format: ui.ImageByteFormat.png);
        File('build/$file.png').writeAsBytesSync(data!.buffer.asUint8List());
        frame.dispose();
      });
    }

    await capture('bell-home', 3);
    await capture('bell-check', 1.25);
    for (final e in [
      ('الجدول', 'week'),
      ('السجل', 'history'),
      ('الإعدادات', 'settings'),
    ]) {
      await tester.tap(find.text(e.$1));
      await tester.pumpAndSettle();
      await capture('bell-${e.$2}', 1.25);
    }
    final picker = find.byKey(const ValueKey('bell-tone'));
    await Scrollable.ensureVisible(tester.element(picker), alignment: 0.33);
    await tester.pumpAndSettle();
    await tester.tap(picker);
    await tester.pumpAndSettle();
    expect(find.text('من نغمات الهاتف').last, findsOneWidget);
    await capture('bell-ringtones', 2);
    expect(tester.takeException(), isNull);
    await tester.pumpWidget(const SizedBox());
    debugDisableShadows = old;
  });
}
