import 'package:flutter/material.dart';
import 'domain.dart';

class LessonTile extends StatelessWidget {
  const LessonTile({
    super.key,
    required this.lesson,
    required this.index,
    required this.color,
    required this.date,
    required this.now,
    required this.onTap,
    required this.onActions,
    this.dark = false,
    this.exception = false,
    this.vibrationCount = 3,
    this.compact = false,
    this.showTime = true,
    this.accent = const Color(0xff087451),
  });

  final Lesson lesson;
  final int index, vibrationCount;
  final Color color;
  final DateTime date, now;
  final VoidCallback onTap, onActions;
  final bool dark, exception, compact, showTime;
  final Color accent;

  bool currentLabel(DateTime date, DateTime now) =>
      lesson.enabled &&
      lesson.configured &&
      dayDate(date) == dayDate(now) &&
      !atMinute(date, lesson.start).isAfter(now) &&
      atMinute(date, lesson.end).isAfter(now);

  @override
  Widget build(BuildContext context) {
    final ink = dark ? const Color(0xffe6f5f0) : const Color(0xff102e2d);
    final muted = dark ? const Color(0xffabc0bc) : const Color(0xff586f70);
    final current = currentLabel(date, now);
    final done =
        lesson.enabled &&
        lesson.configured &&
        dayDate(date) == dayDate(now) &&
        !atMinute(date, lesson.end).isAfter(now);
    final named = lesson.subject.isNotEmpty;
    final title = named ? lesson.subject : 'إعداد الحصة ${index + 1}';
    final details = [
      if (lesson.grade.isNotEmpty) lesson.grade,
      if (lesson.section.isNotEmpty) 'شعبة ${lesson.section}',
      if (lesson.place.isNotEmpty && !compact) lesson.place,
      if (exception) 'استثناء يومي',
    ].join(' · ');
    const icons = [
      Icons.menu_book_outlined,
      Icons.auto_stories_outlined,
      Icons.translate,
      Icons.calculate_outlined,
      Icons.science_outlined,
      Icons.public_rounded,
      Icons.palette_outlined,
      Icons.sports_soccer,
      Icons.computer,
    ];
    final k = subjects.indexOf(lesson.subject);
    final symbol = k < 0
        ? named
              ? Icons.import_contacts_outlined
              : Icons.add_rounded
        : icons[k];
    final status = !lesson.enabled || !lesson.configured
        ? 'متوقفة'
        : current
        ? 'الآن'
        : done
        ? 'انتهت'
        : lesson.vibrates
        ? vibrationCountLabel(vibrationCount)
        : lesson.mode == 'sound'
        ? 'نغمة'
        : 'قادمة';
    final statusIcon = !lesson.enabled
        ? Icons.notifications_off_outlined
        : current
        ? Icons.graphic_eq
        : done
        ? Icons.check_circle_outline
        : lesson.vibrates
        ? Icons.vibration
        : lesson.mode == 'sound'
        ? Icons.volume_up_outlined
        : Icons.schedule;
    final tileColor = Color.alphaBlend(
      color.withValues(alpha: dark ? 0.28 : .13),
      dark ? const Color(0xff112527) : Colors.white,
    );
    return Semantics(
      button: true,
      label:
          'الحصة ${index + 1}، $title، $details، ${clock(lesson.start)} إلى ${clock(lesson.end)}، $status',
      child: Material(
        color: current
            ? accent.withValues(alpha: dark ? 0.13 : .065)
            : Colors.transparent,
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(14),
          side: current
              ? BorderSide(color: accent.withValues(alpha: .34))
              : BorderSide.none,
        ),
        clipBehavior: Clip.antiAlias,
        child: InkWell(
          onTap: onTap,
          onLongPress: onActions,
          child: LayoutBuilder(
            builder: (context, box) {
              final tight = box.maxWidth < 310;
              final big = MediaQuery.textScalerOf(context).scale(1) > 1.18;
              return Padding(
                padding: EdgeInsetsDirectional.fromSTEB(tight ? 4 : 8, 8, 0, 8),
                child: Row(
                  children: [
                    if (box.maxWidth >= 220) ...[
                      Container(
                        width: tight ? 34 : 42,
                        height: tight ? 36 : 42,
                        decoration: BoxDecoration(
                          color: tileColor,
                          borderRadius: BorderRadius.circular(12),
                        ),
                        child: Icon(
                          symbol,
                          color: Color.lerp(
                            color,
                            dark ? Colors.white : Colors.black,
                            dark ? 0.4 : .21,
                          ),
                          size: tight ? 19 : 23,
                        ),
                      ),
                      SizedBox(width: tight ? 6 : 10),
                    ],
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          Text(
                            title,
                            maxLines: big ? 2 : 1,
                            overflow: TextOverflow.ellipsis,
                            style: TextStyle(
                              color: ink,
                              fontSize: tight ? 13 : 14,
                              fontWeight: FontWeight.w600,
                            ),
                          ),
                          const SizedBox(height: 3),
                          Text(
                            details.isEmpty ? 'اختر المادة والصف' : details,
                            maxLines: 2,
                            overflow: TextOverflow.ellipsis,
                            style: TextStyle(
                              color: muted,
                              fontSize: 11,
                              height: 1.45,
                            ),
                          ),
                        ],
                      ),
                    ),
                    const SizedBox(width: 5),
                    if (showTime || !tight)
                      SizedBox(
                        width: showTime ? (tight ? 77 : 94) : 65,
                        child: Column(
                          mainAxisSize: MainAxisSize.min,
                          crossAxisAlignment: CrossAxisAlignment.end,
                          children: [
                            if (showTime)
                              FittedBox(
                                fit: BoxFit.scaleDown,
                                child: Text(
                                  '${clock(lesson.start)} – ${clock(lesson.end)}',
                                  textDirection: TextDirection.ltr,
                                  style: TextStyle(
                                    color: ink,
                                    fontSize: 11,
                                    fontWeight: FontWeight.w600,
                                  ),
                                ),
                              ),
                            const SizedBox(height: 3),
                            Container(
                              padding: current
                                  ? const EdgeInsets.symmetric(
                                      horizontal: 7,
                                      vertical: 2,
                                    )
                                  : EdgeInsets.zero,
                              decoration: BoxDecoration(
                                color: current
                                    ? accent.withValues(alpha: .12)
                                    : null,
                                borderRadius: BorderRadius.circular(20),
                              ),
                              child: FittedBox(
                                fit: BoxFit.scaleDown,
                                child: Row(
                                  mainAxisSize: MainAxisSize.min,
                                  children: [
                                    Icon(
                                      statusIcon,
                                      color: current ? accent : muted,
                                      size: 14,
                                    ),
                                    const SizedBox(width: 4),
                                    Text(
                                      status,
                                      style: TextStyle(
                                        color: current ? accent : muted,
                                        fontSize: 11,
                                        fontWeight: current
                                            ? FontWeight.bold
                                            : FontWeight.normal,
                                      ),
                                    ),
                                  ],
                                ),
                              ),
                            ),
                          ],
                        ),
                      ),
                    if (!compact || showTime)
                      IconButton(
                        tooltip: 'إجراءات الحصة ${index + 1}',
                        onPressed: onActions,
                        padding: EdgeInsets.zero,
                        constraints: BoxConstraints(
                          minWidth: tight ? 40 : 48,
                          minHeight: 48,
                        ),
                        icon: Icon(Icons.more_vert, size: 18, color: muted),
                      ),
                  ],
                ),
              );
            },
          ),
        ),
      ),
    );
  }
}
