import 'package:flutter/material.dart';
import 'dart:math' as math;
import '../design_system/design_system.dart';

/// Premium Veda Scholars Logo Widget
/// Graduation cap merged with upward arrow
class VedaScholarsLogo extends StatelessWidget {
  final double size;
  final Color? primaryColor;
  final Color? accentColor;

  const VedaScholarsLogo({
    super.key,
    this.size = 120,
    this.primaryColor,
    this.accentColor,
  });

  @override
  Widget build(BuildContext context) {
    return CustomPaint(
      size: Size(size, size),
      painter: _LogoPainter(
        primaryColor: primaryColor ?? AppColors.primaryNavy,
        accentColor: accentColor ?? AppColors.accentGold,
      ),
    );
  }
}

class _LogoPainter extends CustomPainter {
  final Color primaryColor;
  final Color accentColor;

  _LogoPainter({
    required this.primaryColor,
    required this.accentColor,
  });

  @override
  void paint(Canvas canvas, Size size) {
    final center = Offset(size.width / 2, size.height / 2);
    final capPaint = Paint()
      ..color = primaryColor
      ..style = PaintingStyle.fill;
    
    final arrowPaint = Paint()
      ..color = accentColor
      ..style = PaintingStyle.fill;

    // Draw graduation cap base
    final capPath = Path();
    final capWidth = size.width * 0.7;
    final capHeight = size.height * 0.15;
    
    capPath.moveTo(center.dx - capWidth / 2, center.dy);
    capPath.lineTo(center.dx + capWidth / 2, center.dy);
    capPath.lineTo(center.dx + capWidth / 2 - 10, center.dy + capHeight);
    capPath.lineTo(center.dx - capWidth / 2 + 10, center.dy + capHeight);
    capPath.close();
    
    canvas.drawPath(capPath, capPaint);

    // Draw cap top (diamond shape)
    final capTop = Path();
    capTop.moveTo(center.dx, center.dy - size.height * 0.25);
    capTop.lineTo(center.dx + size.width * 0.35, center.dy);
    capTop.lineTo(center.dx, center.dy + size.height * 0.05);
    capTop.lineTo(center.dx - size.width * 0.35, center.dy);
    capTop.close();
    
    canvas.drawPath(capTop, capPaint);

    // Draw upward arrow (integrated as tassel)
    final arrowPath = Path();
    final arrowWidth = size.width * 0.12;
    final arrowHeight = size.height * 0.4;
    
    // Arrow shaft
    arrowPath.addRect(Rect.fromCenter(
      center: Offset(center.dx + size.width * 0.25, center.dy - arrowHeight / 4),
      width: arrowWidth * 0.4,
      height: arrowHeight * 0.6,
    ));
    
    // Arrow head
    final arrowHead = Path();
    arrowHead.moveTo(center.dx + size.width * 0.25, center.dy - arrowHeight / 2);
    arrowHead.lineTo(center.dx + size.width * 0.25 + arrowWidth, center.dy - arrowHeight / 4);
    arrowHead.lineTo(center.dx + size.width * 0.25 - arrowWidth, center.dy - arrowHeight / 4);
    arrowHead.close();
    
    canvas.drawPath(arrowPath, arrowPaint);
    canvas.drawPath(arrowHead, arrowPaint);
  }

  @override
  bool shouldRepaint(covariant CustomPainter oldDelegate) => false;
}

/// Animated Logo with scale and fade
class AnimatedVedaLogo extends StatefulWidget {
  final double size;
  final Duration duration;

  const AnimatedVedaLogo({
    super.key,
    this.size = 120,
    this.duration = const Duration(milliseconds: 1500),
  });

  @override
  State<AnimatedVedaLogo> createState() => _AnimatedVedaLogoState();
}

class _AnimatedVedaLogoState extends State<AnimatedVedaLogo>
    with SingleTickerProviderStateMixin {
  late AnimationController _controller;
  late Animation<double> _scaleAnimation;
  late Animation<double> _fadeAnimation;

  @override
  void initState() {
    super.initState();
    _controller = AnimationController(
      vsync: this,
      duration: widget.duration,
    );

    _scaleAnimation = Tween<double>(begin: 0.0, end: 1.0).animate(
      CurvedAnimation(
        parent: _controller,
        curve: Curves.easeOutCubic,
      ),
    );

    _fadeAnimation = Tween<double>(begin: 0.0, end: 1.0).animate(
      CurvedAnimation(
        parent: _controller,
        curve: const Interval(0.0, 0.6, curve: Curves.easeIn),
      ),
    );

    _controller.forward();
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return AnimatedBuilder(
      animation: _controller,
      builder: (context, child) {
        return Transform.scale(
          scale: _scaleAnimation.value,
          child: Opacity(
            opacity: _fadeAnimation.value,
            child: VedaScholarsLogo(size: widget.size),
          ),
        );
      },
    );
  }
}
