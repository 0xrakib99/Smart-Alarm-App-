import 'dart:math' as math;

import 'package:flutter/material.dart';

/// Animated dashboard background scenes, drawn entirely in code so the app
/// needs no image assets. The selected scene id is persisted in settings.
enum DashboardScene {
  moonStars(
    'Moon & Stars',
    Icons.nightlight_round,
    Color(0xFF0B1026),
    Color(0xFF27356B),
    Color(0xFFFFE9A8),
  ),
  sunrise(
    'Sunrise',
    Icons.wb_twilight_rounded,
    Color(0xFF3A4A8C),
    Color(0xFFFF9E64),
    Color(0xFFFFD166),
  ),
  sunset(
    'Sunset',
    Icons.wb_sunny_rounded,
    Color(0xFF40265E),
    Color(0xFFFF6B4A),
    Color(0xFFFFC46B),
  ),
  oceanWaves(
    'Ocean Waves',
    Icons.waves_rounded,
    Color(0xFF0A3D62),
    Color(0xFF1287A8),
    Color(0xFFB8F1FF),
  ),
  rain(
    'Rain',
    Icons.umbrella_rounded,
    Color(0xFF2E3A4E),
    Color(0xFF5B7A99),
    Color(0xFFCFE8FF),
  ),
  snow(
    'Snow',
    Icons.ac_unit_rounded,
    Color(0xFF7FA8C9),
    Color(0xFFDCEFFB),
    Color(0xFFFFFFFF),
  ),
  aurora(
    'Aurora',
    Icons.auto_awesome_rounded,
    Color(0xFF04121F),
    Color(0xFF0B3D3A),
    Color(0xFF5CFFC0),
  ),
  galaxy(
    'Galaxy',
    Icons.blur_circular_rounded,
    Color(0xFF12082E),
    Color(0xFF3D1D78),
    Color(0xFFFF9DE2),
  ),
  fireflies(
    'Fireflies',
    Icons.lightbulb_outline_rounded,
    Color(0xFF0A2417),
    Color(0xFF1D4A2E),
    Color(0xFFFFF59D),
  ),
  clouds(
    'Clouds',
    Icons.cloud_rounded,
    Color(0xFF5FA8D3),
    Color(0xFFBFE6F7),
    Color(0xFFFFFFFF),
  ),
  mountains(
    'Mountains',
    Icons.terrain_rounded,
    Color(0xFF2C4A73),
    Color(0xFF9CC4E4),
    Color(0xFFFFFFFF),
  ),
  desert(
    'Desert',
    Icons.landscape_rounded,
    Color(0xFFF2A65A),
    Color(0xFFF7D08A),
    Color(0xFFFFF3D6),
  ),
  forest(
    'Forest',
    Icons.forest_rounded,
    Color(0xFF0E2E22),
    Color(0xFF2E6B4F),
    Color(0xFFB9F6CA),
  ),
  cityNight(
    'City Night',
    Icons.location_city_rounded,
    Color(0xFF10142B),
    Color(0xFF2A2F55),
    Color(0xFFFFD97A),
  ),
  rainbow(
    'Rainbow',
    Icons.filter_drama_rounded,
    Color(0xFF7EC8E3),
    Color(0xFFDFF6FF),
    Color(0xFFFF8A80),
  );

  const DashboardScene(
    this.label,
    this.icon,
    this.topColor,
    this.bottomColor,
    this.accentColor,
  );

  final String label;
  final IconData icon;
  final Color topColor;
  final Color bottomColor;
  final Color accentColor;

  String get id => name;

  static DashboardScene fromId(String? id) {
    for (final scene in values) {
      if (scene.id == id) {
        return scene;
      }
    }
    return DashboardScene.moonStars;
  }
}

/// Full-screen animated scene. Animation pauses automatically when the route
/// is covered (ticker muting) and honours the platform reduced-motion flag.
class AnimatedDashboardScene extends StatefulWidget {
  const AnimatedDashboardScene({super.key, required this.scene});

  final DashboardScene scene;

  @override
  State<AnimatedDashboardScene> createState() => _AnimatedDashboardSceneState();
}

class _AnimatedDashboardSceneState extends State<AnimatedDashboardScene>
    with SingleTickerProviderStateMixin {
  late final AnimationController _controller;

  @override
  void initState() {
    super.initState();
    _controller = AnimationController(
      vsync: this,
      duration: const Duration(seconds: 14),
    )..repeat();
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final reduceMotion = MediaQuery.disableAnimationsOf(context);
    if (reduceMotion) {
      return CustomPaint(
        painter: DashboardScenePainter(scene: widget.scene, t: 0.35),
        size: Size.infinite,
      );
    }
    return AnimatedBuilder(
      animation: _controller,
      builder: (context, _) => CustomPaint(
        painter: DashboardScenePainter(
          scene: widget.scene,
          t: _controller.value,
        ),
        size: Size.infinite,
      ),
    );
  }
}

/// Horizontal scene picker with a live-drawn preview of every scene.
class DashboardScenePicker extends StatelessWidget {
  const DashboardScenePicker({
    super.key,
    required this.selected,
    required this.onSelected,
  });

  final DashboardScene selected;
  final ValueChanged<DashboardScene> onSelected;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    return SizedBox(
      height: 104,
      child: ListView.separated(
        scrollDirection: Axis.horizontal,
        itemCount: DashboardScene.values.length,
        separatorBuilder: (_, _) => const SizedBox(width: 10),
        itemBuilder: (context, index) {
          final scene = DashboardScene.values[index];
          final isSelected = scene == selected;
          return Semantics(
            button: true,
            selected: isSelected,
            label: '${scene.label} dashboard scene',
            child: InkWell(
              onTap: () => onSelected(scene),
              borderRadius: BorderRadius.circular(16),
              child: SizedBox(
                width: 78,
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: <Widget>[
                    Container(
                      height: 58,
                      decoration: BoxDecoration(
                        borderRadius: BorderRadius.circular(16),
                        border: Border.all(
                          color: isSelected
                              ? theme.colorScheme.primary
                              : theme.colorScheme.outlineVariant,
                          width: isSelected ? 2.5 : 1,
                        ),
                      ),
                      child: ClipRRect(
                        borderRadius: BorderRadius.circular(14),
                        child: Stack(
                          fit: StackFit.expand,
                          children: <Widget>[
                            CustomPaint(
                              painter: DashboardScenePainter(
                                scene: scene,
                                t: 0.35,
                              ),
                            ),
                            if (isSelected)
                              Positioned(
                                top: 4,
                                right: 4,
                                child: Container(
                                  padding: const EdgeInsets.all(2),
                                  decoration: BoxDecoration(
                                    color: theme.colorScheme.primary,
                                    shape: BoxShape.circle,
                                  ),
                                  child: Icon(
                                    Icons.check_rounded,
                                    size: 13,
                                    color: theme.colorScheme.onPrimary,
                                  ),
                                ),
                              ),
                          ],
                        ),
                      ),
                    ),
                    const SizedBox(height: 6),
                    Text(
                      scene.label,
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      textAlign: TextAlign.center,
                      style: theme.textTheme.labelSmall?.copyWith(
                        fontWeight: isSelected
                            ? FontWeight.w700
                            : FontWeight.w500,
                        color: isSelected
                            ? theme.colorScheme.primary
                            : theme.colorScheme.onSurfaceVariant,
                      ),
                    ),
                  ],
                ),
              ),
            ),
          );
        },
      ),
    );
  }
}

class DashboardScenePainter extends CustomPainter {
  const DashboardScenePainter({required this.scene, required this.t});

  final DashboardScene scene;

  /// Animation phase, 0..1 looping.
  final double t;

  double get _phase => t * math.pi * 2;

  @override
  void paint(Canvas canvas, Size size) {
    final rect = Offset.zero & size;
    canvas.drawRect(
      rect,
      Paint()
        ..shader = LinearGradient(
          begin: Alignment.topCenter,
          end: Alignment.bottomCenter,
          colors: <Color>[scene.topColor, scene.bottomColor],
        ).createShader(rect),
    );
    switch (scene) {
      case DashboardScene.moonStars:
        _stars(canvas, size, 70);
        _moon(canvas, size, 0.78, 0.16, 0.085);
        _hills(canvas, size, const Color(0xFF16224A), 0.86);
      case DashboardScene.sunrise:
        _sun(canvas, size, 0.5, 0.62 - 0.05 * math.sin(_phase), 0.13, true);
        _hills(canvas, size, const Color(0xFF2E4A5E), 0.78);
        _hills(canvas, size, const Color(0xFF1D3444), 0.9);
      case DashboardScene.sunset:
        _sun(canvas, size, 0.5, 0.66 + 0.03 * math.sin(_phase), 0.15, false);
        _birds(canvas, size);
        _hills(canvas, size, const Color(0xFF33203F), 0.84);
      case DashboardScene.oceanWaves:
        _moon(canvas, size, 0.82, 0.14, 0.055);
        for (var i = 0; i < 4; i++) {
          _wave(
            canvas,
            size,
            0.52 + i * 0.13,
            0.02 + i * 0.006,
            Color.lerp(
              const Color(0xFF1B9AAA),
              const Color(0xFF064663),
              i / 3,
            )!.withValues(alpha: 0.85),
            _phase + i * 1.3,
          );
        }
      case DashboardScene.rain:
        _cloud(canvas, size, 0.3, 0.14, 0.3, const Color(0xFF46586E));
        _cloud(canvas, size, 0.72, 0.1, 0.36, const Color(0xFF3A4B61));
        _rain(canvas, size);
        _hills(canvas, size, const Color(0xFF243447), 0.92);
      case DashboardScene.snow:
        _snow(canvas, size);
        _hills(canvas, size, Colors.white, 0.86);
        _hills(canvas, size, const Color(0xFFEAF6FF), 0.94);
      case DashboardScene.aurora:
        _stars(canvas, size, 60);
        _aurora(canvas, size);
        _hills(canvas, size, const Color(0xFF06231F), 0.88);
      case DashboardScene.galaxy:
        _stars(canvas, size, 90);
        _galaxy(canvas, size);
      case DashboardScene.fireflies:
        _moon(canvas, size, 0.16, 0.14, 0.05);
        _fireflies(canvas, size);
        _hills(canvas, size, const Color(0xFF071A0F), 0.9);
      case DashboardScene.clouds:
        _sun(canvas, size, 0.84, 0.15, 0.07, true);
        for (var i = 0; i < 5; i++) {
          final drift = ((t * (0.25 + i * 0.07) + i * 0.23) % 1.3) - 0.15;
          _cloud(
            canvas,
            size,
            drift,
            0.12 + (i % 3) * 0.16,
            0.24 + (i % 2) * 0.1,
            Colors.white.withValues(alpha: 0.92),
          );
        }
      case DashboardScene.mountains:
        _sun(canvas, size, 0.8, 0.16, 0.06, false);
        _mountains(canvas, size);
      case DashboardScene.desert:
        _sun(canvas, size, 0.76, 0.2, 0.09, true);
        _dune(canvas, size, 0.72, const Color(0xFFE8934C));
        _dune(canvas, size, 0.86, const Color(0xFFD67F35));
        _cactus(canvas, size, 0.18, 0.84);
      case DashboardScene.forest:
        _moon(canvas, size, 0.8, 0.15, 0.06);
        _forest(canvas, size);
      case DashboardScene.cityNight:
        _stars(canvas, size, 45);
        _moon(canvas, size, 0.84, 0.14, 0.055);
        _city(canvas, size);
      case DashboardScene.rainbow:
        _sun(canvas, size, 0.14, 0.15, 0.065, true);
        _rainbow(canvas, size);
        _cloud(canvas, size, 0.2, 0.78, 0.3, Colors.white);
        _cloud(canvas, size, 0.82, 0.78, 0.3, Colors.white);
    }
  }

  // Deterministic pseudo-random in 0..1 from an integer seed.
  double _rand(int seed) {
    final value = math.sin(seed * 127.1 + 311.7) * 43758.5453;
    return value - value.floorToDouble();
  }

  void _stars(Canvas canvas, Size size, int count) {
    final paint = Paint()..color = Colors.white;
    for (var i = 0; i < count; i++) {
      final twinkle = 0.35 + 0.65 * (0.5 + 0.5 * math.sin(_phase * 2 + i));
      paint.color = Colors.white.withValues(alpha: twinkle);
      canvas.drawCircle(
        Offset(_rand(i) * size.width, _rand(i + 500) * size.height * 0.75),
        0.8 + _rand(i + 900) * 1.6,
        paint,
      );
    }
  }

  void _moon(Canvas canvas, Size size, double x, double y, double r) {
    final center = Offset(
      size.width * x,
      size.height * y + math.sin(_phase) * size.height * 0.008,
    );
    final radius = size.shortestSide * r;
    canvas.drawCircle(
      center,
      radius * 1.9,
      Paint()..color = scene.accentColor.withValues(alpha: 0.18),
    );
    canvas.drawCircle(center, radius, Paint()..color = scene.accentColor);
    canvas.drawCircle(
      center + Offset(radius * 0.45, -radius * 0.25),
      radius * 0.85,
      Paint()..color = scene.topColor,
    );
  }

  void _sun(Canvas canvas, Size size, double x, double y, double r, bool rays) {
    final center = Offset(size.width * x, size.height * y);
    final radius = size.shortestSide * r;
    canvas.drawCircle(
      center,
      radius * 1.8,
      Paint()..color = scene.accentColor.withValues(alpha: 0.25),
    );
    if (rays) {
      final rayPaint = Paint()
        ..color = scene.accentColor.withValues(alpha: 0.75)
        ..strokeWidth = math.max(2, radius * 0.09)
        ..strokeCap = StrokeCap.round;
      for (var i = 0; i < 8; i++) {
        final angle = _phase * 0.25 + i * math.pi / 4;
        final from =
            center + Offset(math.cos(angle), math.sin(angle)) * radius * 1.25;
        final to =
            center + Offset(math.cos(angle), math.sin(angle)) * radius * 1.55;
        canvas.drawLine(from, to, rayPaint);
      }
    }
    canvas.drawCircle(center, radius, Paint()..color = scene.accentColor);
  }

  void _hills(Canvas canvas, Size size, Color color, double baseY) {
    final path = Path()..moveTo(0, size.height);
    for (var i = 0; i <= 4; i++) {
      final x = size.width * i / 4;
      final y = size.height * (baseY - 0.04 * math.sin(i * 1.7 + baseY * 9));
      if (i == 0) {
        path.lineTo(x, y);
      } else {
        path.quadraticBezierTo(
          size.width * (i - 0.5) / 4,
          y - size.height * 0.05,
          x,
          y,
        );
      }
    }
    path
      ..lineTo(size.width, size.height)
      ..close();
    canvas.drawPath(path, Paint()..color = color);
  }

  void _birds(Canvas canvas, Size size) {
    final paint = Paint()
      ..color = const Color(0xFF2A1A33).withValues(alpha: 0.8)
      ..style = PaintingStyle.stroke
      ..strokeWidth = 2
      ..strokeCap = StrokeCap.round;
    for (var i = 0; i < 5; i++) {
      final x = ((t * 0.35 + i * 0.19) % 1.2 - 0.1) * size.width;
      final y = size.height * (0.2 + 0.05 * math.sin(_phase * 3 + i * 2));
      final flap = math.sin(_phase * 6 + i) * 4;
      final wing = size.shortestSide * 0.03;
      canvas.drawPath(
        Path()
          ..moveTo(x - wing, y + flap)
          ..quadraticBezierTo(x, y - wing * 0.6, x, y)
          ..quadraticBezierTo(x, y - wing * 0.6, x + wing, y + flap),
        paint,
      );
    }
  }

  void _wave(
    Canvas canvas,
    Size size,
    double baseY,
    double amp,
    Color color,
    double phase,
  ) {
    final path = Path()..moveTo(0, size.height);
    for (var x = 0.0; x <= size.width; x += 8) {
      final y =
          size.height * baseY +
          math.sin(x / size.width * math.pi * 4 + phase) * size.height * amp;
      path.lineTo(x, y);
    }
    path
      ..lineTo(size.width, size.height)
      ..close();
    canvas.drawPath(path, Paint()..color = color);
  }

  void _cloud(
    Canvas canvas,
    Size size,
    double x,
    double y,
    double scale,
    Color color,
  ) {
    final paint = Paint()..color = color;
    final w = size.width * scale;
    final center = Offset(size.width * x, size.height * y);
    canvas.drawCircle(center, w * 0.22, paint);
    canvas.drawCircle(center + Offset(-w * 0.24, w * 0.05), w * 0.16, paint);
    canvas.drawCircle(center + Offset(w * 0.24, w * 0.05), w * 0.18, paint);
    canvas.drawRRect(
      RRect.fromRectAndRadius(
        Rect.fromCenter(
          center: center + Offset(0, w * 0.1),
          width: w,
          height: w * 0.24,
        ),
        Radius.circular(w * 0.12),
      ),
      paint,
    );
  }

  void _rain(Canvas canvas, Size size) {
    final paint = Paint()
      ..color = scene.accentColor.withValues(alpha: 0.65)
      ..strokeWidth = 1.6
      ..strokeCap = StrokeCap.round;
    for (var i = 0; i < 70; i++) {
      final x = _rand(i + 40) * size.width;
      final y = ((t * 2.2 + _rand(i + 80)) % 1) * size.height;
      canvas.drawLine(Offset(x, y), Offset(x - 4, y + 14), paint);
    }
  }

  void _snow(Canvas canvas, Size size) {
    final paint = Paint()..color = Colors.white.withValues(alpha: 0.9);
    for (var i = 0; i < 80; i++) {
      final fall = (t * 0.45 + _rand(i + 120)) % 1;
      final x =
          _rand(i + 160) * size.width +
          math.sin(_phase + i) * size.width * 0.015;
      canvas.drawCircle(
        Offset(x, fall * size.height),
        1.2 + _rand(i + 200) * 2.4,
        paint,
      );
    }
  }

  void _aurora(Canvas canvas, Size size) {
    const colors = <Color>[
      Color(0xFF5CFFC0),
      Color(0xFF4DD8FF),
      Color(0xFFB388FF),
    ];
    for (var band = 0; band < 3; band++) {
      final path = Path();
      for (var x = 0.0; x <= size.width; x += 8) {
        final y =
            size.height * (0.16 + band * 0.1) +
            math.sin(x / size.width * math.pi * 2.4 + _phase + band) *
                size.height *
                0.05;
        if (x == 0) {
          path.moveTo(x, y);
        } else {
          path.lineTo(x, y);
        }
      }
      for (var x = size.width; x >= 0; x -= 8) {
        final y =
            size.height * (0.34 + band * 0.1) +
            math.sin(x / size.width * math.pi * 2.4 + _phase + band) *
                size.height *
                0.05;
        path.lineTo(x, y);
      }
      path.close();
      canvas.drawPath(
        path,
        Paint()..color = colors[band].withValues(alpha: 0.28),
      );
    }
  }

  void _galaxy(Canvas canvas, Size size) {
    final center = Offset(size.width * 0.5, size.height * 0.42);
    canvas.drawCircle(
      center,
      size.shortestSide * 0.3,
      Paint()..color = const Color(0xFF7B4DFF).withValues(alpha: 0.22),
    );
    for (var i = 0; i < 130; i++) {
      final arm = i % 3;
      final distance = _rand(i + 300) * size.shortestSide * 0.42;
      final angle = arm * math.pi * 2 / 3 + distance * 0.012 + _phase * 0.15;
      final pos =
          center +
          Offset(math.cos(angle) * distance, math.sin(angle) * distance * 0.62);
      canvas.drawCircle(
        pos,
        0.8 + _rand(i + 400) * 1.8,
        Paint()
          ..color = (i.isEven ? Colors.white : scene.accentColor).withValues(
            alpha: 0.55 + 0.45 * _rand(i + 450),
          ),
      );
    }
    canvas.drawCircle(
      center,
      size.shortestSide * 0.045,
      Paint()..color = Colors.white,
    );
  }

  void _fireflies(Canvas canvas, Size size) {
    for (var i = 0; i < 42; i++) {
      final x =
          (_rand(i + 600) + 0.03 * math.sin(_phase * (1 + _rand(i)) + i * 2)) *
          size.width;
      final y =
          (0.25 + _rand(i + 700) * 0.6 + 0.03 * math.cos(_phase * 1.3 + i)) *
          size.height;
      final glow = 0.4 + 0.6 * (0.5 + 0.5 * math.sin(_phase * 3 + i * 1.7));
      canvas.drawCircle(
        Offset(x, y),
        5,
        Paint()..color = scene.accentColor.withValues(alpha: 0.22 * glow),
      );
      canvas.drawCircle(
        Offset(x, y),
        1.8,
        Paint()..color = scene.accentColor.withValues(alpha: glow),
      );
    }
  }

  void _mountains(Canvas canvas, Size size) {
    const peaks = <(double, double, Color)>[
      (0.22, 0.38, Color(0xFF4A6FA5)),
      (0.55, 0.28, Color(0xFF3A5A87)),
      (0.86, 0.42, Color(0xFF2E4A73)),
    ];
    for (final (cx, top, color) in peaks) {
      final peak = Offset(size.width * cx, size.height * top);
      final half = size.width * 0.34;
      canvas.drawPath(
        Path()
          ..moveTo(peak.dx - half, size.height)
          ..lineTo(peak.dx, peak.dy)
          ..lineTo(peak.dx + half, size.height)
          ..close(),
        Paint()..color = color,
      );
      final cap = size.height * 0.07;
      canvas.drawPath(
        Path()
          ..moveTo(peak.dx - cap * 0.7, peak.dy + cap)
          ..lineTo(peak.dx, peak.dy)
          ..lineTo(peak.dx + cap * 0.7, peak.dy + cap)
          ..lineTo(peak.dx + cap * 0.25, peak.dy + cap * 0.72)
          ..lineTo(peak.dx, peak.dy + cap * 1.05)
          ..lineTo(peak.dx - cap * 0.25, peak.dy + cap * 0.72)
          ..close(),
        Paint()..color = Colors.white,
      );
    }
    final mistX = ((t * 0.2) % 1.4 - 0.2) * size.width;
    _cloud(
      canvas,
      size,
      mistX / size.width,
      0.68,
      0.42,
      Colors.white.withValues(alpha: 0.35),
    );
  }

  void _dune(Canvas canvas, Size size, double baseY, Color color) {
    final path = Path()
      ..moveTo(0, size.height * baseY)
      ..quadraticBezierTo(
        size.width * 0.35,
        size.height * (baseY - 0.13),
        size.width * 0.68,
        size.height * baseY,
      )
      ..quadraticBezierTo(
        size.width * 0.88,
        size.height * (baseY + 0.06),
        size.width,
        size.height * (baseY - 0.02),
      )
      ..lineTo(size.width, size.height)
      ..lineTo(0, size.height)
      ..close();
    canvas.drawPath(path, Paint()..color = color);
  }

  void _cactus(Canvas canvas, Size size, double x, double baseY) {
    final paint = Paint()
      ..color = const Color(0xFF2E7D52)
      ..strokeWidth = size.shortestSide * 0.035
      ..strokeCap = StrokeCap.round;
    final bx = size.width * x;
    final by = size.height * baseY;
    final h = size.height * 0.17;
    canvas.drawLine(Offset(bx, by), Offset(bx, by - h), paint);
    canvas.drawLine(
      Offset(bx, by - h * 0.55),
      Offset(bx - h * 0.32, by - h * 0.55),
      paint,
    );
    canvas.drawLine(
      Offset(bx - h * 0.32, by - h * 0.55),
      Offset(bx - h * 0.32, by - h * 0.8),
      paint,
    );
    canvas.drawLine(
      Offset(bx, by - h * 0.7),
      Offset(bx + h * 0.3, by - h * 0.7),
      paint,
    );
    canvas.drawLine(
      Offset(bx + h * 0.3, by - h * 0.7),
      Offset(bx + h * 0.3, by - h * 0.95),
      paint,
    );
  }

  void _forest(Canvas canvas, Size size) {
    for (var layer = 0; layer < 3; layer++) {
      final baseY = size.height * (0.78 + layer * 0.08);
      final color = Color.lerp(
        const Color(0xFF2E6B4F),
        const Color(0xFF071F14),
        layer / 2,
      )!;
      final paint = Paint()..color = color;
      final count = 7 + layer * 2;
      for (var i = 0; i < count; i++) {
        final x =
            size.width * (i + 0.5) / count + math.sin(_phase + i + layer) * 1.5;
        final h =
            size.height *
            (0.2 - layer * 0.03) *
            (0.85 + _rand(i * 7 + layer) * 0.3);
        final w = size.width / count * 0.62;
        for (var tier = 0; tier < 3; tier++) {
          final tierY = baseY - h * tier / 3;
          final tierW = w * (1 - tier * 0.24);
          canvas.drawPath(
            Path()
              ..moveTo(x - tierW / 2, tierY)
              ..lineTo(x, tierY - h * 0.42)
              ..lineTo(x + tierW / 2, tierY)
              ..close(),
            paint,
          );
        }
      }
      canvas.drawRect(Rect.fromLTRB(0, baseY, size.width, size.height), paint);
    }
  }

  void _city(Canvas canvas, Size size) {
    final ground = size.height * 0.94;
    var x = -size.width * 0.02;
    var i = 0;
    while (x < size.width) {
      final w = size.width * (0.09 + _rand(i + 800) * 0.08);
      final h = size.height * (0.3 + _rand(i + 850) * 0.42);
      final top = ground - h;
      canvas.drawRect(
        Rect.fromLTWH(x, top, w, h),
        Paint()..color = const Color(0xFF171B33),
      );
      final cols = math.max(2, (w / 14).floor());
      final rows = math.max(3, (h / 22).floor());
      for (var c = 0; c < cols; c++) {
        for (var r = 0; r < rows; r++) {
          final seed = i * 131 + c * 17 + r * 7;
          if (_rand(seed) < 0.45) {
            continue;
          }
          final flicker =
              0.55 + 0.45 * (0.5 + 0.5 * math.sin(_phase * 2 + seed));
          canvas.drawRect(
            Rect.fromLTWH(
              x + 5 + c * (w - 10) / cols,
              top + 8 + r * (h - 16) / rows,
              5,
              7,
            ),
            Paint()..color = scene.accentColor.withValues(alpha: flicker),
          );
        }
      }
      x += w + size.width * 0.012;
      i++;
    }
    canvas.drawRect(
      Rect.fromLTRB(0, ground, size.width, size.height),
      Paint()..color = const Color(0xFF0C0F22),
    );
  }

  void _rainbow(Canvas canvas, Size size) {
    const colors = <Color>[
      Color(0xFFFF5252),
      Color(0xFFFF9800),
      Color(0xFFFFEB3B),
      Color(0xFF4CAF50),
      Color(0xFF2196F3),
      Color(0xFF9C27B0),
    ];
    final center = Offset(size.width * 0.5, size.height * 0.82);
    final baseRadius = size.width * 0.46;
    final band = size.width * 0.045;
    for (var i = 0; i < colors.length; i++) {
      final radius = baseRadius - i * band;
      canvas.drawArc(
        Rect.fromCircle(center: center, radius: radius),
        math.pi,
        math.pi,
        false,
        Paint()
          ..color = colors[i].withValues(
            alpha: 0.75 + 0.25 * math.sin(_phase + i * 0.6),
          )
          ..style = PaintingStyle.stroke
          ..strokeWidth = band,
      );
    }
  }

  @override
  bool shouldRepaint(DashboardScenePainter oldDelegate) {
    return oldDelegate.scene != scene || oldDelegate.t != t;
  }
}
