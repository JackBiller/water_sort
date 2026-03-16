import 'package:flutter/material.dart';
import 'dart:math';

import '../models/bottle.dart';

class BottleWidget extends StatelessWidget {
  static const double bottleWidth = 36.0;
  static const double bottleHeight = 180.0;
  static const double rimWidth = 46.0;
  static const double rimHeight = 8.0;

  final Bottle bottle;
  final bool isSelected;
  final bool isHidden;
  final VoidCallback onTap;
  final double shadowOpacity;
  final Map<int, double>? colorFractions;
  final double rotationAngle;
  final Color? previewColor;
  final double previewFraction;

  const BottleWidget({
    super.key,
    required this.bottle,
    this.isSelected = false,
    this.isHidden = false,
    required this.onTap,
    this.shadowOpacity = 1.0,
    this.colorFractions,
    this.rotationAngle = 0.0,
    this.previewColor,
    this.previewFraction = 0.0,
  });

  @override
  Widget build(BuildContext context) {
    return Visibility(
      visible: !isHidden,
      maintainSize: true,
      maintainAnimation: true,
      maintainState: true,
      child: GestureDetector(
        onTap: onTap,
        child: AnimatedContainer(
          duration: const Duration(milliseconds: 300),
          transform: Matrix4.translationValues(0, isSelected ? -20 : 0, 0),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              Stack(
                alignment: Alignment.topCenter,
                clipBehavior: Clip.none,
                children: [
                  // Drop Shadow (separate object for animation)
                  if (shadowOpacity > 0)
                    Positioned(
                      bottom: -10,
                      child: Opacity(
                        opacity: shadowOpacity,
                        child: Container(
                          width: bottleWidth * 0.8,
                          height: 5,
                          decoration: BoxDecoration(
                            boxShadow: [
                              BoxShadow(
                                color: Colors.black.withValues(alpha: 0.4),
                                blurRadius: 15,
                                spreadRadius: 2,
                              ),
                            ],
                          ),
                        ),
                      ),
                    ),
                  // Bottle Body
                  Container(
                    width: bottleWidth,
                    height: bottleHeight,
                    decoration: BoxDecoration(
                      color: Colors.white.withValues(alpha: 0.05),
                      border: Border.all(
                        color: Colors.white.withValues(alpha: 0.3),
                        width: 1.2,
                      ),
                      borderRadius: const BorderRadius.only(
                        bottomLeft: Radius.circular(18),
                        bottomRight: Radius.circular(18),
                      ),
                    ),
                    child: Padding(
                      padding: const EdgeInsets.all(1.2), // Prevent drawing over the border
                      child: ClipRRect(
                        borderRadius: const BorderRadius.only(
                          bottomLeft: Radius.circular(16.8), // 18 - 1.2
                          bottomRight: Radius.circular(16.8),
                        ),
                        child: CustomPaint(
                          size: Size(bottleWidth - 2.4, bottleHeight - 2.4),
                          painter: LiquidPainter(
                            colors: bottle.colors,
                            capacity: bottle.capacity.toDouble(),
                            rotationAngle: rotationAngle,
                            colorFractions: colorFractions,
                            previewColor: previewColor,
                            previewFraction: previewFraction,
                          ),
                        ),
                      ),
                    ),
                  ),
                  // Top Rim (Bordão) - Glass Lip
                  Positioned(
                    top: -rimHeight / 2,
                    child: Container(
                      width: rimWidth,
                      height: rimHeight,
                      decoration: BoxDecoration(
                        color: Colors.white.withValues(alpha: 0.1),
                        borderRadius: BorderRadius.circular(rimHeight / 2),
                        border: Border.all(
                          color: Colors.white.withValues(alpha: 0.4),
                          width: 1.5,
                        ),
                        boxShadow: [
                          BoxShadow(
                            color: Colors.white.withValues(alpha: 0.05),
                            blurRadius: 1,
                            offset: const Offset(0, 1),
                          ),
                        ],
                      ),
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 15), // Spacing for shadow
            ],
          ),
        ),
      ),
    );
  }
}

class LiquidPainter extends CustomPainter {
  final List<Color> colors;
  final double capacity;
  final double rotationAngle;
  final Map<int, double>? colorFractions;
  final Color? previewColor;
  final double previewFraction;

  LiquidPainter({
    required this.colors,
    required this.capacity,
    required this.rotationAngle,
    this.colorFractions,
    this.previewColor,
    this.previewFraction = 0.0,
  });

  @override
  void paint(Canvas canvas, Size size) {
    if (colors.isEmpty && (previewColor == null || previewFraction <= 0)) return;

    final double w = size.width;
    final double h = size.height;
    
    // Internal walls with insulation
    // We match the size provided by CustomPaint (w, h)
    final Path internalBottlePath = Path()
      ..addRRect(RRect.fromRectAndCorners(
        Rect.fromLTWH(0, 0, w, h),
        bottomLeft: const Radius.circular(15.0),
        bottomRight: const Radius.circular(15.0),
      ));

    canvas.save();
    canvas.clipPath(internalBottlePath);

    // Calculate cumulative volume fractions
    List<double> volumes = [];
    double totalVolume = 0;
    for (int i = 0; i < colors.length; i++) {
      double fraction = colorFractions?[i] ?? 1.0;
      totalVolume += fraction;
      volumes.add(totalVolume);
    }

    double previewEndVolume = totalVolume;
    if (previewColor != null && previewFraction > 0) {
      previewEndVolume += previewFraction;
    }

    // Pivot for rotation is top-center OF THE BOTTLE WIDGET
    // Relative to CustomPaint: 
    // body-top is at 1.2px (due to Padding), rim-top is 4px above body-top.
    // So pivotY = -1.2 - 4.0 = -5.2.
    final double pivotX = w / 2;
    final double pivotY = -5.2; 

    // Internal rectangle for geometry calculations (matches painter size)
    final Rect innerRect = Rect.fromLTWH(0, 0, w, h);

    void drawLiquidLayer(double volumeAtTop, double volumeAtBottom, Color color) {
      if (volumeAtTop <= volumeAtBottom) return;

      // Find the surface Y in GLOBAL space for a target volume
      double ySurfaceTop = _findGlobalYForVolume(innerRect, pivotX, pivotY, rotationAngle, volumeAtTop / capacity);
      double ySurfaceBottom = _findGlobalYForVolume(innerRect, pivotX, pivotY, rotationAngle, volumeAtBottom / capacity);

      canvas.save();
      // Anti-rotate: The painter's canvas is already rotated by 'rotationAngle' by the parent Transform.
      // To draw a horizontal line in world space, we must rotate the canvas relative to its current tilted frame.
      canvas.translate(pivotX, pivotY);
      canvas.rotate(-rotationAngle); 
      
      // Global vertical is now aligned with Canvas Y axis. 
      // Draw the layer slice.
      canvas.drawRect(
        Rect.fromLTRB(-h * 5, ySurfaceTop, h * 5, ySurfaceBottom),
        Paint()..color = color,
      );
      
      canvas.restore();
    }

    // Draw layers from bottom to top (volume 0 to capacity)
    double lastVolume = 0;
    for (int i = 0; i < colors.length; i++) {
      drawLiquidLayer(volumes[i], lastVolume, colors[i]);
      lastVolume = volumes[i];
    }

    if (previewColor != null && previewFraction > 0) {
      drawLiquidLayer(previewEndVolume, totalVolume, previewColor!);
    }

    canvas.restore();
  }

  /// Finds the global Y level of a horizontal surface that yields the target volume fraction.
  double _findGlobalYForVolume(Rect rect, double px, double py, double angle, double targetFraction) {
    if (targetFraction <= 0) return 5000.0; // Deep global bottom
    if (targetFraction >= 1.0) return -5000.0; // High global top

    // Corners in global space
    Offset tl = _rotate(rect.topLeft, px, py, angle);
    Offset tr = _rotate(rect.topRight, px, py, angle);
    Offset bl = _rotate(rect.bottomLeft, px, py, angle);
    Offset br = _rotate(rect.bottomRight, px, py, angle);

    double minY = [tl.dy, tr.dy, bl.dy, br.dy].reduce(min);
    double maxY = [tl.dy, tr.dy, bl.dy, br.dy].reduce(max);
    
    double fullArea = rect.width * rect.height;
    double targetArea = fullArea * targetFraction;

    // Binary search for the global Y level
    double low = minY;
    double high = maxY;
    for (int i = 0; i < 20; i++) {
      double mid = (low + high) / 2;
      double area = _calculateSubmergedArea(rect, px, py, angle, mid);
      if (area > targetArea) {
        low = mid;
      } else {
        high = mid;
      }
    }
    return (low + high) / 2;
  }

  /// Calculates the area within the rectangle that is BELOW a horizontal line y = level in global space.
  double _calculateSubmergedArea(Rect rect, double px, double py, double angle, double level) {
    // 1. Get rotated corners
    List<Offset> corners = [
      _rotate(rect.topLeft, px, py, angle),
      _rotate(rect.topRight, px, py, angle),
      _rotate(rect.bottomRight, px, py, angle),
      _rotate(rect.bottomLeft, px, py, angle),
    ];

    // 2. Clip the polygon by the horizontal line y = level
    // We want the part where point.dy >= level (global Y is down)
    List<Offset> result = [];
    for (int i = 0; i < 4; i++) {
      Offset p1 = corners[i];
      Offset p2 = corners[(i + 1) % 4];

      bool p1In = p1.dy >= level;
      bool p2In = p2.dy >= level;

      if (p1In) {
        if (p2In) {
          result.add(p2);
        } else {
          result.add(_intersectLine(p1, p2, level));
        }
      } else if (p2In) {
        result.add(_intersectLine(p1, p2, level));
        result.add(p2);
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
      Offset p1 = points[i];
      Offset p2 = points[(i + 1) % points.length];
      area += (p1.dx * p2.dy - p2.dx * p1.dy);
    }
    return area.abs() / 2.0;
  }

  Offset _rotate(Offset p, double px, double py, double angle) {
    double s = sin(angle);
    double c = cos(angle);
    double x = p.dx - px;
    double y = p.dy - py;
    return Offset(
      x * c - y * s + px,
      x * s + y * c + py,
    );
  }

  @override
  bool shouldRepaint(covariant LiquidPainter oldDelegate) {
    return oldDelegate.rotationAngle != rotationAngle ||
        oldDelegate.colors != colors ||
        oldDelegate.colorFractions != colorFractions ||
        oldDelegate.previewColor != previewColor ||
        oldDelegate.previewFraction != previewFraction;
  }
}


