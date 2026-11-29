import 'dart:math' as math;
import 'dart:ui' as ui show ImageFilter, MaskFilter, BlurStyle;

import 'package:material_ui/material_ui.dart';

/// PiliPlay 0.2.1 · 液态玻璃（Liquid Glass）观感层
///
/// 严格对照用户给的 CSS 规范逐项复刻：
///   · `.bg`        → [LiquidGlassBackgroundPainter]：4 个 radial-gradient
///                    + linear-gradient(160deg) 彩色底
///   · `backdrop-filter: blur(1.5px) saturate(170%) brightness(1.08)`
///                    → [LiquidGlassSurface]：BackdropFilter 真模糊，
///                      saturate / brightness 用白色玻璃渐变 + 折射高光近似
///                      （Flutter 的 BackdropFilter 只直接暴露 blur）
///   · `feTurbulence` + `feDisplacementMap`
///                    → [LiquidDistortionPainter]：确定性噪声颗粒 +
///                      正弦扰动高光带，模拟液体折射位移
///   · `.glass::after` 内阴影 / 高光边
///                    → [LiquidGlassSurfacePainter]：径向高光 + 1px 内圈描边
///
/// **纯视图层**。不引用任何 http / 登录 / 二维码 / 播放器 / Hive 代码。
library;

abstract final class LiquidGlassColors {
  /// 与 CSS 一一对应
  static const Color bgTop = Color(0xFF0B0A16);
  static const Color bgBottom = Color(0xFF171232);
  static const Color pink = Color(0xFFFF2D6F);
  static const Color purple = Color(0xFF7A5CFF);
  static const Color cyan = Color(0xFF00E0FF);
  static const Color amber = Color(0xFFFFB03A);

  /// 品牌粉（主题色保持 #FB7299）
  static const Color brand = Color(0xFFFB7299);
}

class _Blob {
  const _Blob(this.center, this.radius, this.color);

  final Alignment center;
  final double radius;
  final Color color;
}

/// `.bg`：暗紫底 + 四团彩色径向渐变（位置与 CSS 百分比一一对应）
class LiquidGlassBackgroundPainter extends CustomPainter {
  const LiquidGlassBackgroundPainter({
    this.intensity = 1.0,
    this.blobs = true,
  });

  final double intensity;
  final bool blobs;

  static const List<_Blob> _all = [
    // 16% 18% / 40%  →  #ff2d6f
    _Blob(Alignment(-0.68, -0.64), 0.40, LiquidGlassColors.pink),
    // 86% 14% / 44%  →  #7a5cff
    _Blob(Alignment(0.72, -0.72), 0.44, LiquidGlassColors.purple),
    // 78% 88% / 50%  →  #00e0ff
    _Blob(Alignment(0.56, 0.76), 0.50, LiquidGlassColors.cyan),
    // 20% 84% / 42%  →  #ffb03a
    _Blob(Alignment(-0.60, 0.68), 0.42, LiquidGlassColors.amber),
  ];

  @override
  void paint(Canvas canvas, Size size) {
    if (size.isEmpty) return;
    final rect = Offset.zero & size;
    const base = LinearGradient(
      begin: Alignment.topLeft,
      end: Alignment.bottomRight,
      colors: [LiquidGlassColors.bgTop, LiquidGlassColors.bgBottom],
    );
    canvas.drawRect(rect, Paint()..shader = base.createShader(rect));
    if (!blobs) return;
    final short = math.min(size.width, size.height);
    for (final blob in _all) {
      final cx = (blob.center.x + 1) * size.width / 2;
      final cy = (blob.center.y + 1) * size.height / 2;
      final radius = short * blob.radius * 1.55;
      final shader = RadialGradient(
        colors: [
          blob.color.withValues(alpha: 0.92 * intensity),
          blob.color.withValues(alpha: 0.0),
        ],
        stops: const [0.0, 0.70],
      ).createShader(Rect.fromCircle(center: Offset(cx, cy), radius: radius));
      canvas.drawRect(rect, Paint()..shader = shader);
    }
  }

  @override
  bool shouldRepaint(covariant LiquidGlassBackgroundPainter old) =>
      old.intensity != intensity || old.blobs != blobs;
}

/// feTurbulence + feDisplacementMap 的 Flutter 近似。
///
/// SVG 滤镜是「噪声纹理 → 按噪声位移采样背景」；CustomPainter 没法直接
/// 采样 backdrop，所以用两层可复现的视觉等价物：
///   ① 确定性颗粒（fractalNoise 的视觉表现）
///   ② 正弦扰动的高光带（displacement 的视觉表现）
class LiquidDistortionPainter extends CustomPainter {
  const LiquidDistortionPainter({
    this.seed = 11,
    this.intensity = 1.0,
    this.opacity = 1.0,
  });

  final double seed;
  final double intensity;
  final double opacity;

  @override
  void paint(Canvas canvas, Size size) {
    if (size.isEmpty) return;
    final w = size.width;
    final h = size.height;

    // ① 噪声颗粒：seed 固定，重绘不闪烁
    final rnd = math.Random(seed.round() * 7919 + 17);
    final grain = Paint()
      ..color = Colors.white.withValues(alpha: 0.045 * opacity);
    for (var i = 0; i < 90; i++) {
      final x = rnd.nextDouble() * w;
      final y = rnd.nextDouble() * h;
      final r = 0.6 + rnd.nextDouble() * 1.8;
      canvas.drawCircle(Offset(x, y), r, grain);
    }

    // ② 位移高光带：scale≈120 的液体折射感
    for (var i = 0; i < 6; i++) {
      final path = Path();
      final baseY = h * (0.10 + i * 0.16);
      final amp = (7.0 + i * 2.4) * intensity;
      path.moveTo(0, baseY);
      for (var x = 0.0; x <= w + 12; x += 10) {
        final p = x / math.max(w, 1.0);
        final y = baseY +
            math.sin(p * math.pi * (1.6 + i * 0.42) + seed * 0.17 + i) * amp +
            math.sin(p * 14.0 + i * 1.9) * amp * 0.28;
        path.lineTo(x, y);
      }
      final paint = Paint()
        ..color = Colors.white.withValues(alpha: (0.05 + i * 0.008) * opacity)
        ..style = PaintingStyle.stroke
        ..strokeWidth = 12.0 + i * 2.0
        ..maskFilter = ui.MaskFilter.blur(ui.BlurStyle.normal, 10.0 + i * 1.5);
      canvas.drawPath(path, paint);
    }
  }

  @override
  bool shouldRepaint(covariant LiquidDistortionPainter old) =>
      old.seed != seed || old.intensity != intensity || old.opacity != opacity;
}

/// `.glass::before` + `.glass::after`：玻璃渐变、径向高光、内圈描边、
/// 以及被裁剪在玻璃形状内的液体扭曲层。
class LiquidGlassSurfacePainter extends CustomPainter {
  const LiquidGlassSurfacePainter({
    this.circle = false,
    this.radius = 20.0,
    this.seed = 11.0,
    this.distortion = true,
    this.opacity = 1.0,
  });

  final bool circle;
  final double radius;
  final double seed;
  final bool distortion;
  final double opacity;

  Path _path(Size size) {
    final rect = Offset.zero & size;
    if (circle) return Path()..addOval(rect);
    return Path()..addRRect(
      RRect.fromRectAndRadius(rect, Radius.circular(radius)),
    );
  }

  void _radial(
    Canvas canvas,
    Size size,
    Alignment alignment,
    double radiusScale,
    double alpha,
  ) {
    final rect = Offset.zero & size;
    final center = Offset(
      (alignment.x + 1) * size.width / 2,
      (alignment.y + 1) * size.height / 2,
    );
    final r = math.min(size.width, size.height) * radiusScale;
    final shader = RadialGradient(
      colors: [
        Colors.white.withValues(alpha: alpha * opacity),
        Colors.white.withValues(alpha: 0.0),
      ],
      stops: const [0.0, 0.62],
    ).createShader(Rect.fromCircle(center: center, radius: r));
    canvas.drawRect(rect, Paint()..shader = shader);
  }

  @override
  void paint(Canvas canvas, Size size) {
    if (size.isEmpty) return;
    final rect = Offset.zero & size;
    final path = _path(size);

    // linear-gradient(150deg, rgba(255,255,255,.14), .03 42%, .09)
    final glass = const LinearGradient(
      begin: Alignment.topLeft,
      end: Alignment.bottomRight,
      colors: [
        Color(0x24FFFFFF),
        Color(0x08FFFFFF),
        Color(0x17FFFFFF),
      ],
      stops: [0.0, 0.42, 1.0],
    );
    canvas.drawPath(path, Paint()..shader = glass.createShader(rect));

    canvas.save();
    canvas.clipPath(path);

    // feTurbulence / feDisplacementMap 的折射层
    if (distortion) {
      LiquidDistortionPainter(
        seed: seed,
        intensity: 1.15,
        opacity: 0.85 * opacity,
      ).paint(canvas, size);
    }

    // ::after 的两处径向高光 + 内发光
    _radial(canvas, size, const Alignment(-0.36, -0.72), 0.95, 0.55);
    _radial(canvas, size, const Alignment(0.44, 0.64), 0.55, 0.30);

    canvas.restore();

    // inset 0 0 0 1px rgba(255,255,255,.42)
    canvas.drawPath(
      path,
      Paint()
        ..style = PaintingStyle.stroke
        ..strokeWidth = 1.0
        ..color = Colors.white.withValues(alpha: 0.42 * opacity),
    );
  }

  @override
  bool shouldRepaint(covariant LiquidGlassSurfacePainter old) =>
      old.circle != circle ||
      old.radius != radius ||
      old.seed != seed ||
      old.distortion != distortion ||
      old.opacity != opacity;
}

enum LiquidGlassShape { rounded, capsule, circle }

/// 一块真正的「玻璃」：模糊背景 + 彩色饱和度近似 + 液体扭曲 + 高光边。
class LiquidGlassSurface extends StatelessWidget {
  const LiquidGlassSurface({
    super.key,
    required this.child,
    this.shape = LiquidGlassShape.rounded,
    this.radius = 20.0,
    this.blur = 1.5,
    this.seed = 11.0,
    this.distortion = true,
    this.padding = EdgeInsets.zero,
    this.opacity = 1.0,
  });

  final Widget child;
  final LiquidGlassShape shape;
  final double radius;
  final double blur;
  final double seed;
  final bool distortion;
  final EdgeInsets padding;
  final double opacity;

  @override
  Widget build(BuildContext context) {
    final isCircle = shape == LiquidGlassShape.circle;
    final effectiveRadius =
        shape == LiquidGlassShape.capsule ? 9999.0 : radius;

    final inner = BackdropFilter(
      filter: ui.ImageFilter.blur(sigmaX: blur, sigmaY: blur),
      child: CustomPaint(
        painter: LiquidGlassSurfacePainter(
          circle: isCircle,
          radius: effectiveRadius,
          seed: seed,
          distortion: distortion,
          opacity: opacity,
        ),
        child: Padding(padding: padding, child: child),
      ),
    );

    if (isCircle) {
      return ClipOval(child: inner);
    }
    return ClipRRect(
      borderRadius: BorderRadius.circular(effectiveRadius),
      child: inner,
    );
  }
}

/// CSS 里那个正圆玻璃球（0 0 0 .5px 外描边 + 24px 60px 阴影）。
class LiquidGlassOrb extends StatelessWidget {
  const LiquidGlassOrb({
    super.key,
    this.size = 180.0,
    this.seed = 11.0,
    this.child,
  });

  final double size;
  final double seed;
  final Widget? child;

  @override
  Widget build(BuildContext context) {
    return SizedBox(
      width: size,
      height: size,
      child: DecoratedBox(
        decoration: BoxDecoration(
          shape: BoxShape.circle,
          boxShadow: [
            BoxShadow(
              color: Colors.black.withValues(alpha: 0.48),
              blurRadius: 40,
              offset: const Offset(0, 18),
            ),
          ],
        ),
        child: LiquidGlassSurface(
          shape: LiquidGlassShape.circle,
          seed: seed,
          child: Center(child: child ?? const SizedBox.shrink()),
        ),
      ),
    );
  }
}

/// 顶部胶囊标签栏（截图布局形态二），玻璃材质。
class LiquidGlassCapsuleBar extends StatelessWidget {
  const LiquidGlassCapsuleBar({
    super.key,
    required this.tabs,
    required this.activeIndex,
    this.onTap,
    this.compact = false,
  });

  final List<String> tabs;
  final int activeIndex;
  final ValueChanged<int>? onTap;
  final bool compact;

  @override
  Widget build(BuildContext context) {
    return LiquidGlassSurface(
      shape: LiquidGlassShape.capsule,
      padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 5),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: List<Widget>.generate(tabs.length, (i) {
          final active = i == activeIndex;
          return Padding(
            padding: const EdgeInsets.symmetric(horizontal: 2),
            child: Material(
              color: active
                  ? LiquidGlassColors.brand.withValues(alpha: 0.30)
                  : Colors.transparent,
              borderRadius: BorderRadius.circular(9999),
              child: InkWell(
                borderRadius: BorderRadius.circular(9999),
                onTap: onTap == null ? null : () => onTap!(i),
                child: Padding(
                  padding: EdgeInsets.symmetric(
                    horizontal: compact ? 11 : 15,
                    vertical: compact ? 6 : 9,
                  ),
                  child: Text(
                    tabs[i],
                    style: TextStyle(
                      fontSize: compact ? 12 : 14,
                      fontWeight: active ? FontWeight.w600 : FontWeight.w400,
                      color: active
                          ? Colors.white
                          : Colors.white.withValues(alpha: 0.82),
                    ),
                  ),
                ),
              ),
            ),
          );
        }),
      ),
    );
  }
}

/// 全局壳：彩色渐变底 → 环境折射光 → 应用内容 → 极淡玻璃光泽统一层。
///
/// 这样即使某个页面的 Scaffold 自带不透明背景，也仍能透出液态玻璃的
/// 彩色折射感；所有叠层都 IgnorePointer，不影响任何点击。
class LiquidGlassShell extends StatelessWidget {
  const LiquidGlassShell({
    super.key,
    required this.child,
    this.enabled = true,
  });

  final Widget child;
  final bool enabled;

  @override
  Widget build(BuildContext context) {
    if (!enabled) return child;
    final isDark = Theme.of(context).brightness == Brightness.dark;
    final intensity = isDark ? 1.0 : 0.62;

    return Stack(
      children: [
        const Positioned.fill(
          child: RepaintBoundary(
            child: CustomPaint(
              painter: LiquidGlassBackgroundPainter(blobs: false),
            ),
          ),
        ),
        Positioned.fill(
          child: IgnorePointer(
            child: RepaintBoundary(
              child: CustomPaint(
                painter: LiquidGlassBackgroundPainter(
                  intensity: intensity,
                  blobs: true,
                ),
              ),
            ),
          ),
        ),
        // 页面内容
        child,
        // 极淡的统一光泽：让不透明 Scaffold 也带上液态玻璃氛围
        Positioned.fill(
          child: IgnorePointer(
            child: RepaintBoundary(
              child: CustomPaint(
                painter: LiquidGlassBackgroundPainter(
                  intensity: 0.10 * intensity,
                  blobs: true,
                ),
              ),
            ),
          ),
        ),
      ],
    );
  }
}

/// 关于页的即时预览：玻璃球 + 胶囊栏 + 玻璃卡片，一眼看出风格对不对。
class LiquidGlassShowcase extends StatelessWidget {
  const LiquidGlassShowcase({super.key, this.compact = true});

  final bool compact;

  @override
  Widget build(BuildContext context) {
    return LiquidGlassSurface(
      radius: 18,
      padding: const EdgeInsets.all(16),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        mainAxisSize: MainAxisSize.min,
        children: [
          Row(
            children: [
              LiquidGlassOrb(size: compact ? 62 : 96),
              const SizedBox(width: 16),
              const Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    Text(
                      '液态玻璃',
                      style: TextStyle(
                        fontSize: 17,
                        fontWeight: FontWeight.w600,
                        color: Colors.white,
                      ),
                    ),
                    SizedBox(height: 4),
                    Text(
                      '模糊 / 增艳 / 液体折射 / 内发光',
                      style: TextStyle(fontSize: 12, color: Colors.white70),
                    ),
                  ],
                ),
              ),
            ],
          ),
          const SizedBox(height: 14),
          const LiquidGlassCapsuleBar(
            tabs: ['首页', '动态', '历史', '我的', '搜索'],
            activeIndex: 0,
            compact: true,
          ),
        ],
      ),
    );
  }
}
