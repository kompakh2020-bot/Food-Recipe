import 'dart:math' as math;
import 'package:flutter/material.dart';
import 'package:untitled/core/themes/heritage_theme.dart';

/// A divider styled like a traditional Songket metallic weave (diamond pattern)
class SongketDivider extends StatelessWidget {
  final double height;
  final Color? color;

  const SongketDivider({super.key, this.height = 16.0, this.color});

  @override
  Widget build(BuildContext context) {
    final patternColor = color ?? Theme.of(context).colorScheme.tertiary;
    return CustomPaint(
      size: Size(double.infinity, height),
      painter: _SongketPainter(color: patternColor),
    );
  }
}

class _SongketPainter extends CustomPainter {
  final Color color;

  _SongketPainter({required this.color});

  @override
  void paint(Canvas canvas, Size size) {
    final paint = Paint()
      ..color = color.withOpacity(0.8)
      ..strokeWidth = 1.5
      ..style = PaintingStyle.stroke;

    final double midY = size.height / 2;
    const double step = 20.0; // Pattern width

    // Draw horizontal boundary lines
    canvas.drawLine(Offset(0, midY - 6), Offset(size.width, midY - 6), paint);
    canvas.drawLine(Offset(0, midY + 6), Offset(size.width, midY + 6), paint);

    // Draw repeating diamonds
    for (double x = 0; x < size.width; x += step) {
      final path = Path()
        ..moveTo(x, midY)
        ..lineTo(x + step / 2, midY - 5)
        ..lineTo(x + step, midY)
        ..lineTo(x + step / 2, midY + 5)
        ..close();
      canvas.drawPath(path, paint);

      // Draw inner dot
      canvas.drawCircle(Offset(x + step / 2, midY), 1.0, Paint()..color = color);
    }
  }

  @override
  bool shouldRepaint(covariant CustomPainter oldDelegate) => false;
}

/// A background container with a subtle Batik-inspired floral pattern
class BatikContainer extends StatelessWidget {
  final Widget child;
  final double opacity;

  const BatikContainer({
    super.key,
    required this.child,
    this.opacity = 0.04,
  });

  @override
  Widget build(BuildContext context) {
    final patternColor = Theme.of(context).colorScheme.primary;
    return CustomPaint(
      painter: _BatikPainter(color: patternColor, opacity: opacity),
      child: child,
    );
  }
}

class _BatikPainter extends CustomPainter {
  final Color color;
  final double opacity;

  _BatikPainter({required this.color, required this.opacity});

  @override
  void paint(Canvas canvas, Size size) {
    final paint = Paint()
      ..color = color.withOpacity(opacity)
      ..strokeWidth = 1.0
      ..style = PaintingStyle.stroke;

    // Draw repeating floral batik pattern
    const double sizeGrid = 100.0;
    for (double x = 0; x < size.width; x += sizeGrid) {
      for (double y = 0; y < size.height; y += sizeGrid) {
        _drawBatikFlower(canvas, paint, Offset(x + sizeGrid / 2, y + sizeGrid / 2), sizeGrid * 0.4);
      }
    }
  }

  void _drawBatikFlower(Canvas canvas, Paint paint, Offset center, double radius) {
    // Center circle
    canvas.drawCircle(center, radius * 0.15, paint);

    // 8 Petals
    for (int i = 0; i < 8; i++) {
      final angle = i * math.pi / 4;
      final petalOffset = Offset(math.cos(angle) * radius * 0.5, math.sin(angle) * radius * 0.5);
      
      final path = Path()
        ..moveTo(center.dx, center.dy)
        ..quadraticBezierTo(
          center.dx + petalOffset.dx - math.sin(angle) * radius * 0.2,
          center.dy + petalOffset.dy + math.cos(angle) * radius * 0.2,
          center.dx + petalOffset.dx,
          center.dy + petalOffset.dy,
        )
        ..quadraticBezierTo(
          center.dx + petalOffset.dx + math.sin(angle) * radius * 0.2,
          center.dy + petalOffset.dy - math.cos(angle) * radius * 0.2,
          center.dx,
          center.dy,
        );
      canvas.drawPath(path, paint);

      // Curly leaves outside
      if (i % 2 == 0) {
        final leafAngle = angle + math.pi / 8;
        final leafPath = Path()
          ..moveTo(center.dx + math.cos(leafAngle) * radius * 0.5, center.dy + math.sin(leafAngle) * radius * 0.5)
          ..quadraticBezierTo(
            center.dx + math.cos(leafAngle) * radius * 0.85,
            center.dy + math.sin(leafAngle) * radius * 0.85,
            center.dx + math.cos(leafAngle + 0.1) * radius * 0.9,
            center.dy + math.sin(leafAngle + 0.1) * radius * 0.9,
          );
        canvas.drawPath(leafPath, paint);
      }
    }
  }

  @override
  bool shouldRepaint(covariant CustomPainter oldDelegate) => false;
}

/// Wau Bulan (Moon Kite) Painter for ornamental illustration headers
class WauBulanPainter extends CustomPainter {
  final Color color;
  final bool filled;

  WauBulanPainter({required this.color, this.filled = false});

  @override
  void paint(Canvas canvas, Size size) {
    final paint = Paint()
      ..color = color
      ..strokeWidth = 2.0
      ..style = filled ? PaintingStyle.fill : PaintingStyle.stroke;

    final double w = size.width;
    final double h = size.height;

    // Draw main frame of Wau Bulan
    final path = Path();
    
    // Top wing (arch)
    path.moveTo(w * 0.5, h * 0.1);
    path.quadraticBezierTo(w * 0.9, h * 0.05, w * 0.95, h * 0.45);
    path.quadraticBezierTo(w * 0.5, h * 0.6, w * 0.05, h * 0.45);
    path.quadraticBezierTo(w * 0.1, h * 0.05, w * 0.5, h * 0.1);

    // Moon tail (Bulan part at the bottom)
    path.moveTo(w * 0.5, h * 0.55);
    path.quadraticBezierTo(w * 0.9, h * 0.65, w * 0.8, h * 0.9);
    path.quadraticBezierTo(w * 0.5, h * 0.75, w * 0.2, h * 0.9);
    path.quadraticBezierTo(w * 0.1, h * 0.65, w * 0.5, h * 0.55);

    // Spine (central rib)
    path.moveTo(w * 0.5, h * 0.05);
    path.lineTo(w * 0.5, h * 0.95);

    // Tail tassels (Rumbai)
    if (!filled) {
      canvas.drawLine(Offset(w * 0.8, h * 0.9), Offset(w * 0.85, h * 0.96), paint);
      canvas.drawLine(Offset(w * 0.2, h * 0.9), Offset(w * 0.15, h * 0.96), paint);
      canvas.drawCircle(Offset(w * 0.5, h * 0.05), 3, paint); // Head decoration (jambu)
    }

    canvas.drawPath(path, paint);

    // Draw internal floral carvings if not filled
    if (!filled) {
      final innerPaint = Paint()
        ..color = color.withOpacity(0.5)
        ..strokeWidth = 1.0
        ..style = PaintingStyle.stroke;
      
      // Top wing filigrees
      canvas.drawArc(Rect.fromLTWH(w * 0.25, h * 0.2, w * 0.5, h * 0.25), 0, math.pi, false, innerPaint);
      canvas.drawArc(Rect.fromLTWH(w * 0.35, h * 0.25, w * 0.3, h * 0.15), 0, math.pi, false, innerPaint);
    }
  }

  @override
  bool shouldRepaint(covariant CustomPainter oldDelegate) => false;
}

/// Bunga Raya (Hibiscus - National Flower) Custom Painter
class BungaRayaPainter extends CustomPainter {
  final Color color;

  BungaRayaPainter({required this.color});

  @override
  void paint(Canvas canvas, Size size) {
    final paint = Paint()
      ..color = color
      ..strokeWidth = 2.0
      ..style = PaintingStyle.fill;

    final double cx = size.width / 2;
    final double cy = size.height / 2;
    final double radius = size.width * 0.25;

    // Draw 5 overlapping petals
    for (int i = 0; i < 5; i++) {
      final angle = i * 2 * math.pi / 5 - math.pi / 2;
      final path = Path();
      
      // Control points for organic heart-shaped petals
      final p1 = Offset(cx + math.cos(angle - 0.5) * radius * 1.5, cy + math.sin(angle - 0.5) * radius * 1.5);
      final p2 = Offset(cx + math.cos(angle) * radius * 2.2, cy + math.sin(angle) * radius * 2.2);
      final p3 = Offset(cx + math.cos(angle + 0.5) * radius * 1.5, cy + math.sin(angle + 0.5) * radius * 1.5);

      path.moveTo(cx, cy);
      path.quadraticBezierTo(p1.dx, p1.dy, p2.dx, p2.dy);
      path.quadraticBezierTo(p3.dx, p3.dy, cx, cy);
      
      // Draw shadow
      canvas.drawPath(path, paint);
      
      // Highlight lines inside petals
      final strokePaint = Paint()
        ..color = Colors.white.withOpacity(0.3)
        ..strokeWidth = 1.5
        ..style = PaintingStyle.stroke;
      canvas.drawLine(Offset(cx, cy), p2, strokePaint);
    }

    // Yellow stamen (Pendari) in the center extending outwards
    final stamenPaint = Paint()
      ..color = HeritageTheme.royalGold
      ..strokeWidth = 3.0
      ..strokeCap = StrokeCap.round
      ..style = PaintingStyle.stroke;

    final stamenAngle = -math.pi / 4;
    final endPoint = Offset(cx + math.cos(stamenAngle) * radius * 2.3, cy + math.sin(stamenAngle) * radius * 2.3);
    canvas.drawLine(Offset(cx, cy), endPoint, stamenPaint);

    // Stamen dots (Anther)
    final dotPaint = Paint()..color = HeritageTheme.royalGold;
    canvas.drawCircle(endPoint, 4, dotPaint);
    canvas.drawCircle(Offset(endPoint.dx - 3, endPoint.dy - 3), 3, dotPaint);
    canvas.drawCircle(Offset(endPoint.dx + 3, endPoint.dy - 3), 3, dotPaint);
    canvas.drawCircle(Offset(endPoint.dx - 4, endPoint.dy + 2), 2.5, dotPaint);
    canvas.drawCircle(Offset(endPoint.dx + 4, endPoint.dy + 2), 2.5, dotPaint);
  }

  @override
  bool shouldRepaint(covariant CustomPainter oldDelegate) => false;
}

/// Traditional Border Container with Golden Songket Corner Borders
class TraditionalBorderContainer extends StatelessWidget {
  final Widget child;
  final double padding;
  final double borderRadius;

  const TraditionalBorderContainer({
    super.key,
    required this.child,
    this.padding = 16.0,
    this.borderRadius = 20.0,
  });

  @override
  Widget build(BuildContext context) {
    final goldColor = Theme.of(context).colorScheme.tertiary;

    return Container(
      decoration: BoxDecoration(
        color: Theme.of(context).cardTheme.color,
        borderRadius: BorderRadius.circular(borderRadius),
        border: Border.all(color: goldColor.withOpacity(0.3), width: 1.5),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withOpacity(0.05),
            blurRadius: 10,
            offset: const Offset(0, 4),
          )
        ],
      ),
      child: Stack(
        children: [
          // Corner Ornaments (Top-Left)
          Positioned(
            left: 6,
            top: 6,
            child: Icon(Icons.blur_on, color: goldColor.withOpacity(0.4), size: 16),
          ),
          // Corner Ornaments (Top-Right)
          Positioned(
            right: 6,
            top: 6,
            child: Icon(Icons.blur_on, color: goldColor.withOpacity(0.4), size: 16),
          ),
          // Corner Ornaments (Bottom-Left)
          Positioned(
            left: 6,
            bottom: 6,
            child: Icon(Icons.blur_on, color: goldColor.withOpacity(0.4), size: 16),
          ),
          // Corner Ornaments (Bottom-Right)
          Positioned(
            right: 6,
            bottom: 6,
            child: Icon(Icons.blur_on, color: goldColor.withOpacity(0.4), size: 16),
          ),
          Padding(
            padding: EdgeInsets.all(padding),
            child: child,
          ),
        ],
      ),
    );
  }
}
