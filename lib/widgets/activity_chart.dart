import 'dart:math' as math;

import 'package:flutter/material.dart';
import 'package:intl/intl.dart';

import '../core/constants/app_colors.dart';
import '../models/task.dart';

class ActivityChart extends StatelessWidget {
  const ActivityChart({super.key, required this.tasks});
  final List<Task> tasks;
  @override
  Widget build(BuildContext context) {
    final now = DateTime.now();
    final today = DateTime(now.year, now.month, now.day);
    final days = List.generate(7, (i) => today.subtract(Duration(days: 6 - i)));
    final values = days
        .map(
          (d) => tasks
              .where(
                (t) =>
                    t.createdAt.year == d.year &&
                    t.createdAt.month == d.month &&
                    t.createdAt.day == d.day,
              )
              .length,
        )
        .toList();
    return Card(
      child: Padding(
        padding: const EdgeInsets.all(20),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              'Actividad por día',
              style: Theme.of(context).textTheme.titleLarge,
            ),
            const SizedBox(height: 6),
            const Text(
              'Últimos 7 días · tareas creadas',
              style: TextStyle(color: AppColors.muted, fontSize: 12),
            ),
            const SizedBox(height: 22),
            Semantics(
              label:
                  '${values.fold<int>(0, (a, b) => a + b)} tareas creadas en los últimos siete días',
              child: SizedBox(
                height: 125,
                width: double.infinity,
                child: CustomPaint(painter: _Line(values)),
              ),
            ),
            const SizedBox(height: 14),
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: days.indexed
                  .map(
                    (entry) => Column(
                      children: [
                        Text(
                          DateFormat('E', 'es').format(entry.$2),
                          style: const TextStyle(
                            fontSize: 11,
                            color: AppColors.muted,
                          ),
                        ),
                        Text(
                          '${values[entry.$1]}',
                          style: const TextStyle(
                            fontSize: 11,
                            color: AppColors.blue,
                          ),
                        ),
                      ],
                    ),
                  )
                  .toList(),
            ),
          ],
        ),
      ),
    );
  }
}

class _Line extends CustomPainter {
  _Line(this.values);
  final List<int> values;
  @override
  void paint(Canvas canvas, Size size) {
    final grid = Paint()
      ..color = AppColors.border
      ..strokeWidth = .7;
    for (var i = 0; i < 4; i++) {
      final y = size.height * i / 3;
      canvas.drawLine(Offset(0, y), Offset(size.width, y), grid);
    }
    final maxValue = math.max(1, values.reduce(math.max));
    final points = values.indexed
        .map(
          (entry) => Offset(
            5 + (size.width - 10) * entry.$1 / 6,
            size.height - 5 - (size.height - 15) * entry.$2 / maxValue,
          ),
        )
        .toList();
    final path = Path()..moveTo(points.first.dx, points.first.dy);
    for (final point in points.skip(1)) {
      path.lineTo(point.dx, point.dy);
    }
    final area = Path.from(path)
      ..lineTo(size.width - 5, size.height)
      ..lineTo(5, size.height)
      ..close();
    canvas.drawPath(
      area,
      Paint()
        ..shader = const LinearGradient(
          begin: Alignment.topCenter,
          end: Alignment.bottomCenter,
          colors: [Color(0x550099FF), Color(0x000099FF)],
        ).createShader(Offset.zero & size),
    );
    canvas.drawPath(
      path,
      Paint()
        ..color = AppColors.blue
        ..strokeWidth = 2
        ..style = PaintingStyle.stroke,
    );
    for (final point in points) {
      canvas.drawCircle(point, 3.5, Paint()..color = const Color(0xFF80DAFF));
    }
  }

  @override
  bool shouldRepaint(covariant _Line oldDelegate) =>
      oldDelegate.values.toString() != values.toString();
}
