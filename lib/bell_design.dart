import 'dart:math' as math;

import 'package:flutter/material.dart';

const _white = Colors.white;
const _heroText = Color(0xffdaf0e2);
const _clockColors = <int, (int, int, int)>{
  0xff103e32: (0xff0b6356, 0xff043c36, 0xffbcf484),
  0xff184a69: (0xff112941, 0xff245078, 0xffa5e9ff),
  0xff513774: (0xff2a2045, 0xff503779, 0xffedcaff),
  0xff734023: (0xff38261d, 0xff6a4228, 0xffffdb97),
  0xff712f48: (0xff391f31, 0xff71405a, 0xffffc9e3),
  0xff165655: (0xff113233, 0xff1c5b5b, 0xffacf1e3),
};

Color bellSignal(Color color) =>
    Color(_clockColors[color.toARGB32()]?.$3 ?? 0xffc7f684);

LinearGradient bellGradient(Color color) {
  final matched = _clockColors[color.toARGB32()];
  final base = color.computeLuminance() > .22
      ? Color.lerp(color, Colors.black, .34)!
      : color;
  return LinearGradient(
    begin: Alignment.topLeft,
    end: Alignment.bottomRight,
    colors: matched == null
        ? [base, Color.lerp(base, const Color(0xff8ebba8), .17)!]
        : [Color(matched.$1), Color(matched.$2)],
  );
}

class BellBadge extends StatelessWidget {
  const BellBadge({
    super.key,
    required this.icon,
    required this.background,
    required this.foreground,
    this.size = 42,
  });

  final IconData icon;
  final Color background, foreground;
  final double size;

  @override
  Widget build(BuildContext context) => Container(
    width: size,
    height: size,
    decoration: BoxDecoration(
      color: background,
      borderRadius: BorderRadius.circular(14),
    ),
    child: Icon(icon, size: 20, color: foreground),
  );
}

class BellHero extends StatelessWidget {
  const BellHero({
    super.key,
    required this.color,
    required this.status,
    required this.clockLabel,
    required this.day,
    required this.title,
    required this.detail,
    required this.value,
    required this.unit,
    required this.dialLabel,
    required this.progress,
    required this.hours,
    required this.nextTitle,
    required this.nextTime,
    required this.onClock,
  });

  final Color color;
  final String status, clockLabel, day, title, detail, value, unit, dialLabel;
  final String hours, nextTitle, nextTime;
  final double progress;
  final VoidCallback onClock;

  @override
  Widget build(BuildContext context) {
    final signal = bellSignal(color);
    return LayoutBuilder(
      builder: (context, constraints) {
        final w = constraints.maxWidth;
        final small = w < 345;
        final dial = (w * .355).clamp(102.0, 190.0);
        final wide = w > 620;
        final pad = wide
            ? 28.0
            : small
            ? 12.0
            : 16.0;
        return Container(
          decoration: BoxDecoration(
            gradient: bellGradient(color),
            borderRadius: BorderRadius.circular(23),
            boxShadow: const [
              BoxShadow(
                color: Color(0x17103531),
                blurRadius: 20,
                offset: Offset(0, 8),
              ),
            ],
          ),
          clipBehavior: Clip.antiAlias,
          child: Stack(
            alignment: Alignment.bottomCenter,
            children: [
              Positioned(
                bottom: 44,
                child: Opacity(
                  opacity: wide ? 0.58 : .19,
                  child: Image.asset(
                    'assets/campus.png',
                    width: (w * .75).clamp(210.0, 530.0),
                    excludeFromSemantics: true,
                  ),
                ),
              ),
              Padding(
                padding: EdgeInsets.fromLTRB(pad, pad, pad, 0),
                child: Column(
                  children: [
                    Row(
                      children: [
                        Expanded(
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Container(
                                padding: const EdgeInsets.symmetric(
                                  horizontal: 10,
                                  vertical: 5,
                                ),
                                decoration: BoxDecoration(
                                  color: signal.withValues(alpha: .12),
                                  borderRadius: BorderRadius.circular(30),
                                  border: Border.all(
                                    color: signal.withValues(alpha: .30),
                                  ),
                                ),
                                child: Row(
                                  mainAxisSize: MainAxisSize.min,
                                  children: [
                                    Icon(Icons.circle, size: 7, color: signal),
                                    const SizedBox(width: 6),
                                    Flexible(
                                      child: Text(
                                        status,
                                        style: TextStyle(
                                          color: signal,
                                          fontWeight: FontWeight.w600,
                                          fontSize: 12,
                                        ),
                                      ),
                                    ),
                                  ],
                                ),
                              ),
                              const SizedBox(height: 8),
                              Text(
                                title,
                                maxLines: 2,
                                overflow: TextOverflow.ellipsis,
                                style: TextStyle(
                                  color: Colors.white,
                                  fontSize: wide
                                      ? 32
                                      : small
                                      ? 20
                                      : 24,
                                  height: 1.4,
                                  fontWeight: FontWeight.w700,
                                ),
                              ),
                              const SizedBox(height: 5),
                              Text(
                                detail,
                                style: const TextStyle(
                                  color: _heroText,
                                  height: 1.55,
                                  fontSize: 12,
                                ),
                              ),
                              const SizedBox(height: 7),
                              Row(
                                children: [
                                  Icon(
                                    Icons.schedule_rounded,
                                    color: signal,
                                    size: 16,
                                  ),
                                  const SizedBox(width: 6),
                                  Flexible(
                                    child: Text(
                                      hours.isEmpty ? day : hours,
                                      textDirection: hours.isEmpty
                                          ? null
                                          : TextDirection.ltr,
                                      style: const TextStyle(
                                        color: Colors.white,
                                        fontSize: 12,
                                        fontWeight: FontWeight.w600,
                                      ),
                                    ),
                                  ),
                                ],
                              ),
                            ],
                          ),
                        ),
                        const SizedBox(width: 8),
                        Semantics(
                          button: true,
                          label: 'تجربة ساعة الدوام، $clockLabel',
                          child: InkWell(
                            key: const ValueKey('clock-simulation'),
                            onTap: onClock,
                            borderRadius: BorderRadius.circular(120),
                            child: SizedBox.square(
                              dimension: dial,
                              child: CustomPaint(
                                painter: _ClockDial(progress, signal),
                                child: Center(
                                  child: Padding(
                                    padding: EdgeInsets.symmetric(
                                      horizontal: dial * .11,
                                    ),
                                    child: FittedBox(
                                      fit: BoxFit.scaleDown,
                                      child: Column(
                                        mainAxisSize: MainAxisSize.min,
                                        children: [
                                          if (dialLabel.isNotEmpty)
                                            Text(
                                              dialLabel,
                                              style: const TextStyle(
                                                fontSize: 10,
                                                color: _heroText,
                                              ),
                                            ),
                                          if (value == '—')
                                            Icon(
                                              Icons.notifications_none_rounded,
                                              color: signal,
                                              size: 36,
                                            ),
                                          Text(
                                            value == '—'
                                                ? 'جرّب الساعة'
                                                : value,
                                            key: const ValueKey(
                                              'clock-countdown',
                                            ),
                                            textDirection: TextDirection.ltr,
                                            style: TextStyle(
                                              fontSize: value == '—'
                                                  ? 12
                                                  : dial * .19,
                                              fontWeight: FontWeight.w700,
                                              color: Colors.white,
                                              fontFeatures: const [
                                                FontFeature.tabularFigures(),
                                              ],
                                            ),
                                          ),
                                          if (unit.isNotEmpty)
                                            Text(
                                              unit,
                                              style: TextStyle(
                                                color: signal,
                                                fontSize: 10,
                                              ),
                                            ),
                                        ],
                                      ),
                                    ),
                                  ),
                                ),
                              ),
                            ),
                          ),
                        ),
                      ],
                    ),
                    const SizedBox(height: 14),
                    const Divider(color: Color(0x41ffffff), height: 1),
                    Padding(
                      padding: const EdgeInsets.symmetric(vertical: 14),
                      child: Row(
                        children: [
                          Text(
                            'التالية',
                            style: TextStyle(
                              color: signal,
                              fontSize: 12,
                              fontWeight: FontWeight.w700,
                            ),
                          ),
                          const SizedBox(width: 9),
                          Expanded(
                            child: Text(
                              nextTitle,
                              maxLines: 2,
                              overflow: TextOverflow.ellipsis,
                              style: const TextStyle(
                                color: Colors.white,
                                fontSize: 12,
                                fontWeight: FontWeight.w500,
                              ),
                            ),
                          ),
                          const SizedBox(width: 6),
                          Text(
                            nextTime,
                            textDirection: TextDirection.ltr,
                            style: const TextStyle(
                              color: Colors.white,
                              fontSize: 13,
                              fontWeight: FontWeight.w600,
                            ),
                          ),
                        ],
                      ),
                    ),
                  ],
                ),
              ),
            ],
          ),
        );
      },
    );
  }
}

class _ClockDial extends CustomPainter {
  const _ClockDial(this.progress, this.signal);
  final double progress;
  final Color signal;
  @override
  void paint(Canvas canvas, Size size) {
    final scale = size.width / 120;
    final center = size.center(Offset.zero);
    final paint = Paint()
      ..strokeWidth = 1.45 * scale
      ..color = const Color(0x57ffffff);
    for (var tick = 0; tick < 60; tick++) {
      final angle = tick * math.pi / 30;
      final direction = Offset(math.cos(angle), math.sin(angle));
      canvas.drawLine(
        center + direction * (56 * scale),
        center + direction * (57.5 * scale),
        paint,
      );
    }
    final radius = 49 * scale;
    canvas.drawCircle(center, radius, Paint()..color = const Color(0x2b071b16));
    paint
      ..style = PaintingStyle.stroke
      ..color = const Color(0x2affffff)
      ..strokeWidth = 4.8 * scale;
    canvas.drawCircle(center, radius, paint);
    if (progress > 0) {
      paint
        ..color = signal
        ..strokeCap = StrokeCap.round
        ..strokeWidth = 4.8 * scale;
      canvas.drawArc(
        Rect.fromCircle(center: center, radius: radius),
        -math.pi / 2,
        progress.clamp(0.0, 1.0) * math.pi * 2,
        false,
        paint,
      );
      final angle = progress.clamp(0.0, 1.0) * math.pi * 2 - math.pi / 2;
      final point = center + Offset(math.cos(angle), math.sin(angle)) * radius;
      canvas.drawCircle(point, 3.7 * scale, Paint()..color = Colors.white);
      canvas.drawCircle(point, 2.8 * scale, Paint()..color = signal);
    }
  }

  @override
  bool shouldRepaint(covariant _ClockDial oldDelegate) =>
      progress != oldDelegate.progress || signal != oldDelegate.signal;
}

class HeroColorTile extends StatelessWidget {
  const HeroColorTile({
    super.key,
    required this.color,
    required this.name,
    required this.selected,
    required this.accent,
    required this.onTap,
  });
  final Color color, accent;
  final String name;
  final bool selected;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) => Semantics(
    selected: selected,
    button: true,
    label: 'لون البطاقة الرئيسية $name',
    child: InkWell(
      borderRadius: BorderRadius.circular(12),
      onTap: onTap,
      child: Container(
        width: 68,
        padding: const EdgeInsets.all(4),
        decoration: BoxDecoration(
          borderRadius: BorderRadius.circular(12),
          border: Border.all(
            color: selected ? accent : accent.withValues(alpha: .2),
            width: selected ? 2 : 1,
          ),
        ),
        child: Column(
          children: [
            Container(
              width: double.infinity,
              height: 33,
              padding: const EdgeInsets.symmetric(horizontal: 5),
              decoration: BoxDecoration(
                borderRadius: BorderRadius.circular(8),
                gradient: bellGradient(color),
              ),
              child: Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  Icon(
                    selected
                        ? Icons.check_rounded
                        : Icons.horizontal_rule_rounded,
                    color: _white,
                    size: 14,
                  ),
                  const Icon(
                    Icons.circle_outlined,
                    color: Color(0xb3ffffff),
                    size: 12,
                  ),
                ],
              ),
            ),
            const SizedBox(height: 4),
            FittedBox(
              fit: BoxFit.scaleDown,
              child: Text(name, style: const TextStyle(fontSize: 10)),
            ),
          ],
        ),
      ),
    ),
  );
}
