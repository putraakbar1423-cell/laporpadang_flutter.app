import 'package:flutter/material.dart';
import '../theme/app_colors.dart';

class MinangPattern extends StatelessWidget {
  final double opacity;
  final Color color;
  
  const MinangPattern({
    super.key,
    this.opacity = 0.05,
    this.color = AppColors.primaryGreen,
  });

  @override
  Widget build(BuildContext context) {
    return Opacity(
      opacity: opacity,
      child: CustomPaint(
        painter: MinangPatternPainter(color: color),
        child: Container(),
      ),
    );
  }
}

class MinangPatternPainter extends CustomPainter {
  final Color color;
  
  MinangPatternPainter({required this.color});
  
  @override
  void paint(Canvas canvas, Size size) {
    final paint = Paint()
      ..color = color
      ..style = PaintingStyle.stroke
      ..strokeWidth = 2.0;

    // Pattern berulang dengan motif Minangkabau yang lebih detail
    for (double x = 0; x < size.width; x += 80) {
      for (double y = 0; y < size.height; y += 80) {
        // Motif diamond/belah ketupat
        _drawDiamond(canvas, paint, x + 40, y + 40, 30);
        
        // Motif segitiga di sudut
        _drawTriangles(canvas, paint, x + 40, y + 40, 25);
        
        // Garis dekoratif
        _drawDecorativeLines(canvas, paint, x + 40, y + 40, 35);
      }
    }
  }

  void _drawDiamond(Canvas canvas, Paint paint, double cx, double cy, double size) {
    final path = Path();
    path.moveTo(cx, cy - size);
    path.lineTo(cx + size, cy);
    path.lineTo(cx, cy + size);
    path.lineTo(cx - size, cy);
    path.close();
    canvas.drawPath(path, paint);
    
    // Inner diamond
    final innerSize = size * 0.6;
    final innerPath = Path();
    innerPath.moveTo(cx, cy - innerSize);
    innerPath.lineTo(cx + innerSize, cy);
    innerPath.lineTo(cx, cy + innerSize);
    innerPath.lineTo(cx - innerSize, cy);
    innerPath.close();
    canvas.drawPath(innerPath, paint);
  }

  void _drawTriangles(Canvas canvas, Paint paint, double cx, double cy, double size) {
    // Triangle atas
    final path1 = Path();
    path1.moveTo(cx, cy - size - 5);
    path1.lineTo(cx - 5, cy - size + 5);
    path1.lineTo(cx + 5, cy - size + 5);
    path1.close();
    canvas.drawPath(path1, paint);
    
    // Triangle bawah
    final path2 = Path();
    path2.moveTo(cx, cy + size + 5);
    path2.lineTo(cx - 5, cy + size - 5);
    path2.lineTo(cx + 5, cy + size - 5);
    path2.close();
    canvas.drawPath(path2, paint);
    
    // Triangle kiri
    final path3 = Path();
    path3.moveTo(cx - size - 5, cy);
    path3.lineTo(cx - size + 5, cy - 5);
    path3.lineTo(cx - size + 5, cy + 5);
    path3.close();
    canvas.drawPath(path3, paint);
    
    // Triangle kanan
    final path4 = Path();
    path4.moveTo(cx + size + 5, cy);
    path4.lineTo(cx + size - 5, cy - 5);
    path4.lineTo(cx + size - 5, cy + 5);
    path4.close();
    canvas.drawPath(path4, paint);
  }

  void _drawDecorativeLines(Canvas canvas, Paint paint, double cx, double cy, double size) {
    // Garis horizontal
    canvas.drawLine(
      Offset(cx - size, cy),
      Offset(cx + size, cy),
      paint,
    );
    
    // Garis vertikal
    canvas.drawLine(
      Offset(cx, cy - size),
      Offset(cx, cy + size),
      paint,
    );
  }

  @override
  bool shouldRepaint(covariant CustomPainter oldDelegate) => false;
}

// Widget untuk ornamen header dengan bentuk gonjong
class GonjongHeader extends StatelessWidget {
  final Widget child;
  final Gradient? gradient;
  
  const GonjongHeader({
    super.key,
    required this.child,
    this.gradient,
  });

  @override
  Widget build(BuildContext context) {
    return Stack(
      children: [
        ClipPath(
          clipper: GonjongClipper(),
          child: Container(
            decoration: BoxDecoration(
              gradient: gradient ?? AppColors.primaryGradient,
            ),
          ),
        ),
        child,
      ],
    );
  }
}

class GonjongClipper extends CustomClipper<Path> {
  @override
  Path getClip(Size size) {
    final path = Path();
    path.lineTo(0, size.height - 40);
    
    // Kurva gonjong di tengah
    path.quadraticBezierTo(
      size.width * 0.25, size.height - 20,
      size.width * 0.5, size.height - 40,
    );
    path.quadraticBezierTo(
      size.width * 0.75, size.height - 60,
      size.width, size.height - 40,
    );
    
    path.lineTo(size.width, 0);
    path.close();
    
    return path;
  }

  @override
  bool shouldReclip(covariant CustomClipper<Path> oldClipper) => false;
}

// Widget untuk ornamen Rumah Gadang
class RumahGadangOrnament extends StatelessWidget {
  final double size;
  final Color color;
  final double opacity;
  
  const RumahGadangOrnament({
    super.key,
    this.size = 100,
    this.color = AppColors.white,
    this.opacity = 0.1,
  });

  @override
  Widget build(BuildContext context) {
    return Opacity(
      opacity: opacity,
      child: CustomPaint(
        size: Size(size, size * 0.6),
        painter: RumahGadangPainter(color: color),
      ),
    );
  }
}

class RumahGadangPainter extends CustomPainter {
  final Color color;
  
  RumahGadangPainter({required this.color});
  
  @override
  void paint(Canvas canvas, Size size) {
    final paint = Paint()
      ..color = color
      ..style = PaintingStyle.stroke
      ..strokeWidth = 2.0;
    
    final fillPaint = Paint()
      ..color = color.withOpacity(0.3)
      ..style = PaintingStyle.fill;
    
    final width = size.width;
    final height = size.height;
    
    // Atap gonjong kiri
    final leftRoof = Path();
    leftRoof.moveTo(width * 0.1, height * 0.5);
    leftRoof.lineTo(width * 0.25, height * 0.2);
    leftRoof.lineTo(width * 0.3, height * 0.5);
    canvas.drawPath(leftRoof, fillPaint);
    canvas.drawPath(leftRoof, paint);
    
    // Atap gonjong tengah (lebih tinggi)
    final centerRoof = Path();
    centerRoof.moveTo(width * 0.35, height * 0.4);
    centerRoof.lineTo(width * 0.5, height * 0.05);
    centerRoof.lineTo(width * 0.65, height * 0.4);
    canvas.drawPath(centerRoof, fillPaint);
    canvas.drawPath(centerRoof, paint);
    
    // Atap gonjong kanan
    final rightRoof = Path();
    rightRoof.moveTo(width * 0.7, height * 0.5);
    rightRoof.lineTo(width * 0.75, height * 0.2);
    rightRoof.lineTo(width * 0.9, height * 0.5);
    canvas.drawPath(rightRoof, fillPaint);
    canvas.drawPath(rightRoof, paint);
    
    // Badan rumah
    final body = Path();
    body.moveTo(width * 0.15, height * 0.5);
    body.lineTo(width * 0.15, height * 0.9);
    body.lineTo(width * 0.85, height * 0.9);
    body.lineTo(width * 0.85, height * 0.5);
    canvas.drawPath(body, fillPaint);
    canvas.drawPath(body, paint);
    
    // Pintu
    canvas.drawRect(
      Rect.fromLTWH(width * 0.45, height * 0.65, width * 0.1, height * 0.25),
      paint,
    );
    
    // Ornamen ukiran di atap
    for (double i = 0.2; i < 0.8; i += 0.1) {
      canvas.drawLine(
        Offset(width * i, height * 0.5),
        Offset(width * i, height * 0.55),
        paint,
      );
    }
  }

  @override
  bool shouldRepaint(covariant CustomPainter oldDelegate) => false;
}
