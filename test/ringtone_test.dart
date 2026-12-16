import 'dart:convert';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:teacher_bell/domain.dart';
import 'package:teacher_bell/main.dart';
import 'package:teacher_bell/platform_service.dart';

void main() {
  const uri = 'content://media/internal/audio/media/28';
  const file = 'content://com.school.teacherbell.files/tones/chime.wav';
  final previous = <Object?>[];
  Map<String, dynamic>? played;
  Map<String, dynamic>? synced;
  bool cancel = false;
  bool stopped = false;

  Future<void> tap(WidgetTester tester, Finder finder) async {
    await tester.ensureVisible(finder);
    await tester.pumpAndSettle();
    await tester.tap(finder);
    await tester.pumpAndSettle();
  }

  Future<void> choose(WidgetTester tester, String key, String label) async {
    await tap(tester, find.byKey(ValueKey(key)));
    await tap(tester, find.text(label).last);
  }

  Future<void> open(WidgetTester tester, PlannerState state) async {
    previous.clear();
    synced = played = null;
    cancel = stopped = false;
    tester.view.physicalSize = const Size(360, 850);
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.resetPhysicalSize);
    addTearDown(tester.view.resetDevicePixelRatio);
    SharedPreferences.setMockInitialValues({
      DeviceService.stateKey: state.encode(),
    });
    final channel =
        TestDefaultBinaryMessengerBinding.instance.defaultBinaryMessenger;
    channel.setMockMethodCallHandler(DeviceService.channel, (call) async {
      switch (call.method) {
        case 'status':
          return <String, Object>{};
        case 'logs':
          return <Object>[];
        case 'pickRingtone':
          previous.add(call.arguments);
          return cancel ? null : {'uri': uri, 'name': 'جرس المدرسة'};
        case 'pickTone':
          return cancel ? null : {'uri': file, 'name': 'chime.wav'};
        case 'sync':
          synced = jsonDecode(call.arguments as String) as Map<String, dynamic>;
        case 'testTone':
          played = jsonDecode(call.arguments as String) as Map<String, dynamic>;
        case 'stopSound':
          stopped = true;
      }
      return null;
    });
    addTearDown(
      () => channel.setMockMethodCallHandler(DeviceService.channel, null),
    );
    await tester.pumpWidget(TeacherBellApp(initialState: state));
    await tester.pumpAndSettle();
  }

  testWidgets(
    'system picker keeps previous value on cancel, syncs and plays the selected tone',
    (tester) async {
      await open(tester, PlannerState()..tone = 'soft');
      await tap(tester, find.text('الإعدادات'));
      cancel = true;
      await choose(tester, 'bell-tone', 'من نغمات الهاتف');
      expect((await DeviceService.load()).tone, 'soft');
      expect(
        tester
            .widget<DropdownButton<String>>(
              find.byKey(const ValueKey('bell-tone')),
            )
            .value,
        'soft',
      );
      cancel = false;
      await choose(tester, 'bell-tone', 'من نغمات الهاتف');
      final restored = await DeviceService.load();
      expect(restored.tone, 'ringtone');
      expect(restored.toneUri, uri);
      expect(restored.toneName, 'جرس المدرسة');
      expect(synced?['toneUri'], uri);
      expect(find.text('جرس المدرسة'), findsOneWidget);
      cancel = true;
      await tap(tester, find.text('تغيير نغمة الهاتف'));
      expect(previous, [null, null, uri]);
      expect((await DeviceService.load()).toneUri, uri);
      await tap(tester, find.text('تجربة النغمة'));
      expect(played?['tone'], 'ringtone');
      expect(played?['toneUri'], uri);
      await tap(tester, find.text('إيقاف الصوت'));
      expect(stopped, isTrue);
      cancel = false;
      await choose(tester, 'bell-tone', 'ملف صوتي من الهاتف');
      expect((await DeviceService.load()).tone, 'device');
      expect((await DeviceService.load()).toneUri, file);
      expect(tester.takeException(), isNull);
      await tester.pumpWidget(const SizedBox());
    },
  );

  testWidgets(
    'lesson ringtone has a separate preview and is saved only for this lesson',
    (tester) async {
      final state = PlannerState()..tone = 'soft';
      final day = dayIndex(DateTime.now());
      state.work[day] = true;
      state.week[day][0] = state.week[day][0].copyWith(
        subject: 'الرياضيات',
        grade: grades[0],
        enabled: true,
      );
      await open(tester, state);
      await tap(tester, find.text('الجدول'));
      final lesson = find.text('الرياضيات').first;
      await tester.ensureVisible(lesson);
      await tester.pumpAndSettle();
      await tester.longPress(lesson);
      await tester.pumpAndSettle();
      await tap(tester, find.text('نغمة وتذكير هذه الحصة'));
      await choose(tester, 'lesson-tone', 'من نغمات الهاتف');
      await tap(tester, find.text('تجربة نغمة الحصة'));
      expect(played?['toneUri'], uri);
      expect((await DeviceService.load()).week[day][0].tone, 'global');
      await tap(tester, find.text('حفظ الاختيارات'));
      final restored = await DeviceService.load();
      expect(restored.tone, 'soft');
      expect(restored.toneUri, isEmpty);
      expect(restored.week[day][0].tone, 'ringtone');
      expect(restored.week[day][0].toneUri, uri);
      expect(restored.week[day][0].toneName, 'جرس المدرسة');
      expect(restored.week[day][1].tone, 'global');
      expect(tester.takeException(), isNull);
      await tester.pumpWidget(const SizedBox());
    },
  );
}
