import 'dart:math';
import 'package:flutter/material.dart';
import '../models/bottle.dart';
import 'bottle_widget.dart';

class AnimatedPourBottle extends StatefulWidget {
  final Bottle bottle;
  final Offset startOffset;
  final Offset endOffset;
  final int movingBlocks; // Added newly passed parameter
  final int targetFilledBlocks;
  final VoidCallback onPourStart; 
  final VoidCallback onAnimationEnd; 
  final Function(double progress, Color? color)? onProgressUpdate;

  const AnimatedPourBottle({
    super.key,
    required this.bottle,
    required this.startOffset,
    required this.endOffset,
    required this.movingBlocks,
    required this.targetFilledBlocks,
    required this.onPourStart,
    required this.onAnimationEnd,
    this.onProgressUpdate,
  });

  @override
  State<AnimatedPourBottle> createState() => _AnimatedPourBottleState();
}

class _AnimatedPourBottleState extends State<AnimatedPourBottle>
    with SingleTickerProviderStateMixin {
  late AnimationController _controller;
  late Animation<double> _moveAnimation;
  late Animation<double> _tiltAnimation;
  late Animation<double> _returnAnimation;

  bool _hasStartedTransfer = false;
  double? _recordedPourStartTime;

  late Animation<double> _shadowAnimation;

  @override
  void initState() {
    super.initState();
    int durationMs = 1200 + ((widget.movingBlocks - 1) * 200);

    _controller = AnimationController(
        vsync: this, duration: Duration(milliseconds: durationMs));

    _moveAnimation = Tween<double>(begin: 0.0, end: 1.0).animate(
      CurvedAnimation(
        parent: _controller,
        curve: const Interval(0.0, 0.3, curve: Curves.easeInOutCubic),
      ),
    );

    _shadowAnimation = TweenSequence<double>([
      TweenSequenceItem(
        tween: Tween<double>(begin: 1.0, end: 0.0).chain(CurveTween(curve: Curves.easeIn)),
        weight: 10,
      ),
      TweenSequenceItem(
        tween: ConstantTween<double>(0.0),
        weight: 80,
      ),
      TweenSequenceItem(
        tween: Tween<double>(begin: 0.0, end: 1.0).chain(CurveTween(curve: Curves.easeOut)),
        weight: 10,
      ),
    ]).animate(_controller);

    _tiltAnimation = Tween<double>(begin: 0.0, end: 1.0).animate(
      CurvedAnimation(
        parent: _controller,
        curve: const Interval(0.25, 0.5, curve: Curves.easeInOutCubic),
      ),
    );

    _returnAnimation = Tween<double>(begin: 0.0, end: 1.0).animate(
      CurvedAnimation(
        parent: _controller,
        curve: const Interval(0.85, 1.0, curve: Curves.easeInOutCubic),
      ),
    );

    _controller.addListener(() {
      final double tiltDirection = widget.startOffset.dx > widget.endOffset.dx ? -1.0 : 1.0;
      final double maxAngle = (pi / 2.0) * 0.95; 

      double rotation = 0.0;
      if (_controller.value > 0.25 && _controller.value < 0.85) {
        rotation = (_tiltAnimation.value * maxAngle) * tiltDirection; 
      } else if (_controller.value >= 0.85) {
        rotation = (1.0 - _returnAnimation.value) * maxAngle * tiltDirection;
      }

      // Exact synchronized coordinates
      final double pivotX = 23.0; // rimWidth / 2
      final double pivotY = -4.0; // rimHeight / 2 above body-top
      final Rect innerRect = Rect.fromLTWH(6.2, 1.2, 33.6, 177.6);
      
      final double totalVolumeInBottle = widget.bottle.colors.length.toDouble();
      double surfaceGlobalY = _findGlobalSurfaceY(innerRect, pivotX, pivotY, rotation, totalVolumeInBottle / widget.bottle.capacity);
      
      Offset tlMouth = _rotate(const Offset(0.0, -4.0), pivotX, pivotY, rotation);
      Offset trMouth = _rotate(const Offset(46.0, -4.0), pivotX, pivotY, rotation);
      double rimGlobalY = max(tlMouth.dy, trMouth.dy); 
      
      bool isPouring = (rimGlobalY >= surfaceGlobalY) && _controller.value < 0.85 && _controller.value > 0.3;
      
      if (isPouring) {
        _recordedPourStartTime ??= _controller.value;
        
        double pourDuration = 0.85 - _recordedPourStartTime!;
        double flowProgress = pourDuration > 0 
            ? ((_controller.value - _recordedPourStartTime!) / pourDuration).clamp(0.0, 1.0)
            : 1.0;
        
        Color? pouringColor = widget.bottle.colors.isNotEmpty ? widget.bottle.colors.last : null;
        if (pouringColor != null) {
          widget.onProgressUpdate?.call(flowProgress, pouringColor);
        }
      }

      if (_controller.value >= 0.84 && !_hasStartedTransfer && _recordedPourStartTime != null) {
        _hasStartedTransfer = true;
        widget.onPourStart();
      }
    });

    _controller.addStatusListener((status) {
      if (status == AnimationStatus.completed) {
        widget.onAnimationEnd();
      }
    });

    _controller.forward();
  }

  double _findGlobalSurfaceY(Rect rect, double px, double py, double angle, double targetFraction) {
    if (targetFraction <= 0) return 5000.0;
    if (targetFraction >= 1.0) return -5000.0;

    Offset tl = _rotate(rect.topLeft, px, py, angle);
    Offset tr = _rotate(rect.topRight, px, py, angle);
    Offset bl = _rotate(rect.bottomLeft, px, py, angle);
    Offset br = _rotate(rect.bottomRight, px, py, angle);

    double minY = [tl.dy, tr.dy, bl.dy, br.dy].reduce(min);
    double maxY = [tl.dy, tr.dy, bl.dy, br.dy].reduce(max);
    
    double fullArea = rect.width * rect.height;
    double targetArea = fullArea * targetFraction;

    double low = minY;
    double high = maxY;
    for (int i = 0; i < 20; i++) {
      double mid = (low + high) / 2;
      double area = _calculateSubmergedArea(rect, px, py, angle, mid);
      if (area > targetArea) low = mid; else high = mid;
    }
    return (low + high) / 2;
  }

  double _calculateSubmergedArea(Rect rect, double px, double py, double angle, double level) {
    List<Offset> corners = [
      _rotate(rect.topLeft, px, py, angle),
      _rotate(rect.topRight, px, py, angle),
      _rotate(rect.bottomRight, px, py, angle),
      _rotate(rect.bottomLeft, px, py, angle),
    ];
    List<Offset> result = [];
    for (int i = 0; i < 4; i++) {
      Offset p1 = corners[i]; Offset p2 = corners[(i + 1) % 4];
      bool p1In = p1.dy >= level; bool p2In = p2.dy >= level;
      if (p1In) {
        if (p2In) result.add(p2); else result.add(_intersectLine(p1, p2, level));
      } else if (p2In) {
        result.add(_intersectLine(p1, p2, level)); result.add(p2);
      }
    }
    return _polygonArea(result);
  }

  Offset _intersectLine(Offset p1, Offset p2, double level) {
    if ((p2.dy - p1.dy).abs() < 0.0001) return p1;
    double t = (level - p1.dy) / (p2.dy - p1.dy);
    return Offset(p1.dx + t * (p2.dx - p1.dx), level);
  }

  double _polygonArea(List<Offset> points) {
    if (points.length < 3) return 0.0;
    double area = 0.0;
    for (int i = 0; i < points.length; i++) {
      Offset p1 = points[i]; Offset p2 = points[(i + 1) % points.length];
      area += (p1.dx * p2.dy - p2.dx * p1.dy);
    }
    return area.abs() / 2.0;
  }

  Offset _rotate(Offset p, double px, double py, double angle) {
    double s = sin(angle); double c = cos(angle);
    double x = p.dx - px; double y = p.dy - py;
    return Offset(x * c - y * s + px, x * s + y * c + py);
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
        // Calculate Translation
        Offset currentOffset;
        
        double targetXOffset = widget.startOffset.dx > widget.endOffset.dx ? 30.0 : -30.0;
        Offset pourTarget = Offset(widget.endOffset.dx + targetXOffset, widget.endOffset.dy - 80);

        if (_controller.value >= 0.85) {
             currentOffset = Offset.lerp(
              pourTarget,
              widget.startOffset,
              _returnAnimation.value)!;
        } else {
             double t = _moveAnimation.value;
             double x = widget.startOffset.dx + (pourTarget.dx - widget.startOffset.dx) * t;
             double y = widget.startOffset.dy + (pourTarget.dy - widget.startOffset.dy) * t;
             y -= sin(t * pi) * 60.0; 
             currentOffset = Offset(x, y);
        }

        double tiltDirection = widget.startOffset.dx > widget.endOffset.dx ? -1.0 : 1.0;
        double maxAngle = (pi / 2.0) * 0.95; 

        double rotation = 0.0;
        if (_controller.value > 0.25 && _controller.value < 0.85) {
           rotation = (_tiltAnimation.value * maxAngle) * tiltDirection; 
        } else if (_controller.value >= 0.85) {
           rotation = (1.0 - _returnAnimation.value) * maxAngle * tiltDirection;
        }

        // Precise visual pouring logic
        final double pivotX = 23.0;
        final double pivotY = -4.0;
        final Rect innerRect = Rect.fromLTWH(6.2, 1.2, 33.6, 177.6);
        final double totalVolumeInBottle = widget.bottle.colors.length.toDouble();

        double surfaceGlobalY = _findGlobalSurfaceY(innerRect, pivotX, pivotY, rotation, totalVolumeInBottle / widget.bottle.capacity);
        
        Offset tlMouth = _rotate(const Offset(0.0, -4.0), pivotX, pivotY, rotation);
        Offset trMouth = _rotate(const Offset(46.0, -4.0), pivotX, pivotY, rotation);
        double rimGlobalY = max(tlMouth.dy, trMouth.dy); 
        
        bool isPouring = (rimGlobalY >= surfaceGlobalY) && _controller.value < 0.85 && _controller.value > 0.3;
        
        // Calculate the birth point of the jet (intersection of surface and mouth)
        Offset spoutPoint = (trMouth.dy > tlMouth.dy ? trMouth : tlMouth); // Default to the lower corner
        if (rimGlobalY >= surfaceGlobalY && (trMouth.dy - tlMouth.dy).abs() > 0.001) {
           double t = ((surfaceGlobalY - tlMouth.dy) / (trMouth.dy - tlMouth.dy)).clamp(0.0, 1.0);
           spoutPoint = Offset(tlMouth.dx + t * (trMouth.dx - tlMouth.dx), tlMouth.dy + t * (trMouth.dy - tlMouth.dy));
        }

        double flowProgress = 0.0;
        if (isPouring && _recordedPourStartTime != null) {
          double pourDuration = 0.85 - _recordedPourStartTime!;
          flowProgress = pourDuration > 0 
              ? ((_controller.value - _recordedPourStartTime!) / pourDuration).clamp(0.0, 1.0)
              : 1.0;
        }

        final Map<int, double> colorFractions = {};
        for (int i = 0; i < widget.bottle.colors.length; i++) {
          int distanceFromTop = (widget.bottle.colors.length - 1) - i;
          if (distanceFromTop < widget.movingBlocks) {
             double blockFlow = (flowProgress * widget.movingBlocks - (widget.movingBlocks - 1 - distanceFromTop)).clamp(0.0, 1.0);
             colorFractions[i] = 1.0 - blockFlow;
          } else {
             colorFractions[i] = 1.0;
          }
        }

        Color? pouringColor = widget.bottle.colors.isNotEmpty ? widget.bottle.colors.last : null;

        return Stack(
          clipBehavior: Clip.none,
          children: [
            // Cascade Stream (Jet)
            if (isPouring && pouringColor != null)
              CustomPaint(
                painter: CascadePainter(
                  start: currentOffset + spoutPoint, 
                  end: widget.endOffset + Offset(
                    BottleWidget.bottleWidth / 2 + 5.0, // Adjust for body centering
                    BottleWidget.bottleHeight - (widget.targetFilledBlocks + flowProgress * widget.movingBlocks) * (BottleWidget.bottleHeight / widget.bottle.capacity)
                  ),
                  color: pouringColor,
                ),
              ),
            Positioned(
              left: currentOffset.dx,
              top: currentOffset.dy,
              child: Transform(
                alignment: Alignment.topCenter,
                transform: Matrix4.identity()..rotateZ(rotation),
                child: BottleWidget(
                  bottle: widget.bottle,
                  onTap: () {},
                  shadowOpacity: _shadowAnimation.value,
                  colorFractions: colorFractions,
                  rotationAngle: rotation,
                ),
              ),
            ),
          ],
        );
      },
    );
  }
}


class CascadePainter extends CustomPainter {
  final Offset start;
  final Offset end;
  final Color color;

  CascadePainter({
    required this.start,
    required this.end,
    required this.color,
  });

  @override
  void paint(Canvas canvas, Size size) {
    final paint = Paint()
      ..color = color
      ..strokeWidth = 6.0
      ..strokeCap = StrokeCap.round
      ..style = PaintingStyle.stroke;

    final path = Path()
      ..moveTo(start.dx, start.dy);

    // Dynamic curve based on distance
    double controlY = start.dy + (end.dy - start.dy) * 0.2;
    path.quadraticBezierTo(
      start.dx,
      controlY,
      end.dx,
      end.dy,
    );

    canvas.drawPath(path, paint);
    
    // Core of the stream for a glossy look
    final corePaint = Paint()
      ..color = Colors.white.withValues(alpha: 0.3)
      ..strokeWidth = 2.0
      ..strokeCap = StrokeCap.round
      ..style = PaintingStyle.stroke;
      
    canvas.drawPath(path, corePaint);
  }

  @override
  bool shouldRepaint(covariant CascadePainter oldDelegate) => true;
}

