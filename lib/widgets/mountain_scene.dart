import 'package:flutter/material.dart';

/// Paisaje geométrico en capas, con la misma paleta azul de la guía visual.
class MountainScene extends StatelessWidget {
  const MountainScene({super.key, this.height = 110});
  final double height;
  @override
  Widget build(BuildContext context) => SizedBox(
    height: height,
    width: double.infinity,
    child: CustomPaint(painter: _Mountains()),
  );
}

class _Mountains extends CustomPainter {
  @override
  void paint(Canvas canvas, Size size) {
    void layer(List<Offset> points, Color color) {
      final path = Path()..moveTo(0, size.height);
      for (final p in points) {
        path.lineTo(p.dx * size.width, p.dy * size.height);
      }
      path.lineTo(size.width, size.height);
      path.close();
      canvas.drawPath(path, Paint()..color = color);
    }

    layer(const [
      Offset(0, .68),
      Offset(.13, .42),
      Offset(.25, .63),
      Offset(.47, .15),
      Offset(.55, .31),
      Offset(.64, .05),
      Offset(.78, .45),
      Offset(.88, .27),
      Offset(1, .52),
    ], const Color(0xFF0875BF));
    layer(const [
      Offset(.24, .65),
      Offset(.47, .15),
      Offset(.43, .52),
      Offset(.52, .69),
      Offset(.64, .05),
      Offset(.59, .49),
      Offset(.73, .78),
      Offset(1, .65),
    ], const Color(0xFF035185));
    layer(const [
      Offset(.40, .32),
      Offset(.47, .15),
      Offset(.51, .25),
      Offset(.47, .23),
      Offset(.44, .30),
    ], const Color(0xFF79D9FF));
    layer(const [
      Offset(.57, .22),
      Offset(.64, .05),
      Offset(.70, .22),
      Offset(.64, .15),
      Offset(.61, .24),
    ], const Color(0xFFB9ECFF));
    layer(const [
      Offset(0, .58),
      Offset(.16, .75),
      Offset(.27, .51),
      Offset(.39, .80),
      Offset(.55, .52),
      Offset(.74, .83),
      Offset(.90, .55),
      Offset(1, .66),
    ], const Color(0xFF06304D));
    layer(const [
      Offset(0, .78),
      Offset(.19, .90),
      Offset(.33, .72),
      Offset(.52, .91),
      Offset(.70, .73),
      Offset(.84, .89),
      Offset(1, .70),
    ], const Color(0xFF061725));
    // Pequeños pinos en primer plano.
    final paint = Paint()..color = const Color(0xFF030C14);
    for (final x in [.03, .09, .16, .82, .89, .96]) {
      final base = size.height * .96;
      final h = size.height * (x < .2 ? .34 : .27);
      final center = x * size.width;
      final tree = Path()
        ..moveTo(center, base - h)
        ..lineTo(center - h * .2, base - h * .4)
        ..lineTo(center - h * .1, base - h * .4)
        ..lineTo(center - h * .28, base)
        ..lineTo(center + h * .28, base)
        ..lineTo(center + h * .1, base - h * .4)
        ..lineTo(center + h * .2, base - h * .4)
        ..close();
      canvas.drawPath(tree, paint);
    }
  }

  @override
  bool shouldRepaint(covariant CustomPainter oldDelegate) => false;
}
