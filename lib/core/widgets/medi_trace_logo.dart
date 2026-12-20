import 'dart:math' as math;

import 'package:flutter/material.dart';

/// ------------------------------------------------------------------
/// MediTrace — Logo widgets (icon + wordmark)
///
/// Reproduces the original artwork pixel-for-pixel, painted entirely
/// with code (no image assets required).
///
/// Project palette:
///   primary   #1FAE9A  → cross gradient start / "Trace" text
///   secondary #128C83  → cross gradient end / ring accent
///   textMedi  #102A3A  → "Medi" text / ring base color
///   symbol    #FFFFFF  → heartbeat (ECG) line inside the icon
/// ------------------------------------------------------------------

class MediTraceColors {
  MediTraceColors._();

  /// اللون الرئيسي
  static const Color primary = Color(0xFF1FAE9A);

  /// اللون الثانوي (تدرج الصليب)
  static const Color secondary = Color(0xFF128C83);

  /// لون نص "Medi" / أساس الحلقة المدارية
  static const Color textMedi = Color(0xFF102A3A);

  /// لون نص "Trace"
  static const Color textTrace = Color(0xFF1FAE9A);

  /// الرمز داخل الأيقونة (خط النبض)
  static const Color symbol = Color(0xFFFFFFFF);
}

/// أيقونة MediTrace وحدها (صليب طبي + خط نبض + حلقة مدارية).
class MediTraceIcon extends StatelessWidget {
  const MediTraceIcon({super.key, this.width = 140});

  /// عرض الأيقونة بالبكسل (الارتفاع يُحسب تلقائياً حسب نسبة الشكل).
  final double width;

  @override
  Widget build(BuildContext context) {
    return SizedBox(
      width: width,
      child: AspectRatio(
        aspectRatio: MediTraceLogoPainter.aspectRatio,
        child: CustomPaint(painter: const MediTraceLogoPainter()),
      ),
    );
  }
}

/// الشعار الكامل: الأيقونة + النص "MediTrace"
/// (Medi باللون الداكن + Trace باللون الرئيسي)
class MediTraceLogo extends StatelessWidget {
  const MediTraceLogo({
    super.key,
    this.iconWidth = 140,
    this.showText = true,
    this.fontFamily,
    this.fontSize,
    this.spacing,
  });

  /// عرض الأيقونة
  final double iconWidth;

  /// إظهار/إخفاء النص
  final bool showText;

  /// الخط (يُفضّل Poppins SemiBold/Bold — يعمل الافتراضي إن لم يوجد)
  final String? fontFamily;

  /// حجم الخط (افتراضياً 17% من عرض الأيقونة)
  final double? fontSize;

  /// المسافة بين الأيقونة والنص (افتراضياً 10% من عرض الأيقونة)
  final double? spacing;

  @override
  Widget build(BuildContext context) {
    final double fs = fontSize ?? iconWidth * 0.17;
    final double gap = spacing ?? iconWidth * 0.10;

    return Column(
      mainAxisSize: MainAxisSize.min,
      children: [
        MediTraceIcon(width: iconWidth),
        if (showText) ...[
          SizedBox(height: gap),
          Text.rich(
            TextSpan(
              style: TextStyle(
                fontSize: fs,
                fontWeight: FontWeight.w700,
                fontFamily: fontFamily,
                height: 1.0,
                letterSpacing: -0.2,
              ),
              children: const <InlineSpan>[
                TextSpan(
                  text: 'Medi',
                  style: TextStyle(color: MediTraceColors.textMedi),
                ),
                TextSpan(
                  text: 'Trace',
                  style: TextStyle(color: MediTraceColors.textTrace),
                ),
              ],
            ),
          ),
        ],
      ],
    );
  }
}

/// ------------------------------------------------------------------
/// الرسام: كل الأشكال محسوبة رياضياً بنفس أبعاد الصورة الأصلية
/// (شبكة إحداثيات الصورة: 0..237 × 0..185).
/// ------------------------------------------------------------------
class MediTraceLogoPainter extends CustomPainter {
  const MediTraceLogoPainter();

  // ===== حدود التصميم (المحتوى + هالة بيضاء 7px) =====
  static const Rect _design = Rect.fromLTRB(6, 16, 222, 186);
  static const double _pad = 6;

  /// نسبة العرض إلى الارتفاع للودجت: (216+12) / (170+12) = 228 / 182
  static const double aspectRatio = 228 / 182;

  // ===== الصليب (Cross) =====
  static const Rect _stemRect = Rect.fromLTWH(88, 16, 66, 162.5);
  static const Rect _armsRect = Rect.fromLTWH(40, 63, 160, 65);
  static const double _stemRadius = 18;
  static const double _armsRadius = 16;
  static const Rect _crossGradientRect = Rect.fromLTWH(40, 16, 160, 162.5);

  // ===== خط النبض (ECG) =====
  static const double _ecgWidth = 5;
  static const List<Offset> _ecgPoints = <Offset>[
    Offset(61.5, 101), // بداية الخط الأيسر
    Offset(91, 101), // خط مستقيم
    Offset(96.5, 96.5), // درجة صغيرة لأعلى
    Offset(100.5, 96.5),
    Offset(104.5, 111.5), // هبوط صغيرة
    Offset(119.5, 54.5), // النبضة الطويلة لأعلى
    Offset(133.5, 122.5), // النبضة العميقة للأسفل
    Offset(145, 91.5), // نتوء صغير
    Offset(149.5, 96),
    Offset(187, 96), // نهاية الخط الأيمن
  ];

  // ===== الحلقة المدارية (إهليلج مائل ملائم للصورة الأصلية) =====
  static const double _ecx = 113.59;
  static const double _ecy = 112.34;
  static const double _ea = 104.86; // المحور الأكبر
  static const double _eb = 42.02; // المحور الأصغر
  static const double _ephi = 154.03 * math.pi / 180; // زاوية الميل
  static const double _t0 = 154.3; // بداية القوس (طرف علوي أيمن)
  static const double _t1 = 405.1; // نهاية القوس (طرف أيسر)

  static const int _samples = 240;
  static const double _halo = 7; // سماكة الهالة البيضاء لكل جانب
  static const double _fadeFrac = 0.11; // منطقة تدريج الطرف (من طول القوس)
  static const double _tipExtDeg = 5; // مقدار امتداد الهالة بعد الطرفين

  /// سماكة النواة (الحلقة الداكنة) حسب موضع القوس 0..1
  /// — رقيقة عند الطرف العلوي وتسمك نحو الأسفل كما في الأصل.
  static const List<double> _widthAnchors = <double>[
    0.00,
    10.0,
    0.10,
    10.2,
    0.19,
    10.6,
    0.28,
    12.5,
    0.36,
    13.6,
    0.46,
    16.0,
    0.58,
    15.7,
    0.70,
    15.0,
    0.84,
    13.5,
    0.875,
    9.5,
    0.92,
    7.8,
    1.00,
    7.0,
  ];

  // -----------------------------------------------------------------

  Offset _ellipseAt(double tDeg) {
    final double t = tDeg * math.pi / 180;
    final double xr = _ea * math.cos(t);
    final double yr = _eb * math.sin(t);
    return Offset(
      _ecx + xr * math.cos(_ephi) - yr * math.sin(_ephi),
      _ecy + xr * math.sin(_ephi) + yr * math.cos(_ephi),
    );
  }

  static double _clamp01(double v) => v < 0 ? 0.0 : (v > 1 ? 1.0 : v);

  static double _baseWidth(double s) {
    for (int i = 0; i + 3 < _widthAnchors.length; i += 2) {
      final double s0 = _widthAnchors[i];
      final double w0 = _widthAnchors[i + 1];
      final double s1 = _widthAnchors[i + 2];
      final double w1 = _widthAnchors[i + 3];
      if (s <= s1) {
        if (s <= s0) return w0;
        final double k = (s - s0) / (s1 - s0);
        return w0 + (w1 - w0) * k;
      }
    }
    return _widthAnchors.last;
  }

  /// تدريج نصف-جيب يعطي طرفاً مدبباً أنيقاً
  static double _ramp(double x, double zone) {
    if (x <= 0) return 0.0;
    if (x >= zone) return 1.0;
    return math.sin(math.pi / 2 * x / zone);
  }

  /// طول القوس بين زاويتين (تقريب بالوحدات)
  double _arcLength(double t0, double t1) {
    const int n = 400;
    double len = 0;
    Offset prev = _ellipseAt(t0);
    for (int i = 1; i <= n; i++) {
      final Offset p = _ellipseAt(t0 + (t1 - t0) * i / n);
      len += (p - prev).distance;
      prev = p;
    }
    return len;
  }

  /// بناء مسار الحلقة كمضلّع مملوء:
  /// [white] = الهالة البيضاء (سماكة النواة + 2×7) أو النواة الداكنة.
  Path _buildBand({required bool white}) {
    final double t0 = white ? _t0 - _tipExtDeg : _t0;
    final double t1 = white ? _t1 + _tipExtDeg : _t1;
    final int n = _samples;

    final List<Offset> pts = List<Offset>.generate(
      n + 1,
      (int i) => _ellipseAt(t0 + (t1 - t0) * i / n),
      growable: false,
    );

    final List<double> cum = List<double>.filled(n + 1, 0.0);
    for (int i = 1; i <= n; i++) {
      cum[i] = cum[i - 1] + (pts[i] - pts[i - 1]).distance;
    }

    final double total = cum[n];
    final double L = white ? _arcLength(_t0, _t1) : total;
    final double ext = white ? (total - L) / 2 : 0;
    final double zone = _fadeFrac * L;

    final List<Offset> outer = List<Offset>.filled(n + 1, Offset.zero);
    final List<Offset> inner = List<Offset>.filled(n + 1, Offset.zero);

    for (int i = 0; i <= n; i++) {
      // الموضع المطلق على القوس الأصلي (قد يكون سالباً عند الامتداد)
      final double x = cum[i] - ext;
      final double s = _clamp01(x / L);

      double w;
      if (white) {
        double f;
        if (x < zone) {
          f = math.sin(math.pi / 2 * (x + ext) / (zone + ext));
        } else if (x > L - zone) {
          f = math.sin(math.pi / 2 * (L + ext - x) / (zone + ext));
        } else {
          f = 1.0;
        }
        w = (_baseWidth(s) + 2 * _halo) * f;
      } else {
        w =
            _baseWidth(s) *
            (x < zone
                ? _ramp(x, zone)
                : (x > L - zone ? _ramp(L - x, zone) : 1.0));
      }

      // المماس والعمودي
      final int ia = i > 0 ? i - 1 : 0;
      final int ib = i < n ? i + 1 : n;
      final Offset d = pts[ib] - pts[ia];
      final double dl = d.distance == 0 ? 1.0 : d.distance;
      final Offset normal = Offset(-d.dy / dl, d.dx / dl);

      outer[i] = pts[i] + normal * (w / 2);
      inner[i] = pts[i] - normal * (w / 2);
    }

    final Path path = Path()..moveTo(outer[0].dx, outer[0].dy);
    for (int i = 1; i <= n; i++) {
      path.lineTo(outer[i].dx, outer[i].dy);
    }
    for (int i = n; i >= 0; i--) {
      path.lineTo(inner[i].dx, inner[i].dy);
    }
    return path..close();
  }

  // -----------------------------------------------------------------

  @override
  void paint(Canvas canvas, Size size) {
    final double scale = size.width / (_design.width + 2 * _pad);
    canvas.save();
    canvas.scale(scale);
    canvas.translate(-_design.left + _pad, -_design.top + _pad);

    // 1) الصليب بتدرج رئيسي → ثانوي (أعلى-يسار → أسفل-يمين)
    final Paint crossPaint = Paint()
      ..style = PaintingStyle.fill
      ..shader = const LinearGradient(
        begin: Alignment.topLeft,
        end: Alignment.bottomRight,
        colors: <Color>[MediTraceColors.primary, MediTraceColors.secondary],
      ).createShader(_crossGradientRect);

    canvas.drawRRect(
      RRect.fromRectAndRadius(_stemRect, const Radius.circular(_stemRadius)),
      crossPaint,
    );
    canvas.drawRRect(
      RRect.fromRectAndRadius(_armsRect, const Radius.circular(_armsRadius)),
      crossPaint,
    );

    // 2) خط النبض الأبيض داخل الصليب
    final Path ecg = Path()..moveTo(_ecgPoints[0].dx, _ecgPoints[0].dy);
    for (int i = 1; i < _ecgPoints.length; i++) {
      ecg.lineTo(_ecgPoints[i].dx, _ecgPoints[i].dy);
    }
    canvas.drawPath(
      ecg,
      Paint()
        ..color = MediTraceColors.symbol
        ..style = PaintingStyle.stroke
        ..strokeWidth = _ecgWidth
        ..strokeCap = StrokeCap.round
        ..strokeJoin = StrokeJoin.round,
    );

    // 3) الحلقة المدارية: هالة بيضاء ثم النواة الداكنة فوقها
    final Paint ringPaint = Paint()
      ..style = PaintingStyle.fill
      ..shader = const LinearGradient(
        begin: Alignment.centerRight,
        end: Alignment.bottomLeft,
        colors: <Color>[
          MediTraceColors.textMedi,
          MediTraceColors.textMedi,
          MediTraceColors.secondary,
        ],
        stops: <double>[0.0, 0.55, 1.0],
      ).createShader(_design);

    canvas.drawPath(
      _buildBand(white: true),
      Paint()..color = MediTraceColors.symbol,
    );
    canvas.drawPath(_buildBand(white: false), ringPaint);

    canvas.restore();
  }

  @override
  bool shouldRepaint(covariant MediTraceLogoPainter oldDelegate) => false;
}

class MediTraceBrand extends StatelessWidget {
  final double markSize;
  final double wordmarkSize;
  final String? subtitle;
  final double spacing;

  const MediTraceBrand({
    super.key,
    this.markSize = 42,
    this.wordmarkSize = 22,
    this.subtitle,
    this.spacing = 10,
  });

  @override
  Widget build(BuildContext context) {
    return Row(
      mainAxisSize: MainAxisSize.min,
      children: [
        MediTraceIcon(width: markSize),
        SizedBox(width: spacing),
        Text.rich(
          TextSpan(
            children: [
              TextSpan(
                text: 'Medi',
                style: TextStyle(
                  color: MediTraceColors.textMedi,
                  fontSize: wordmarkSize,
                  fontWeight: FontWeight.w700,
                ),
              ),
              TextSpan(
                text: 'Trace',
                style: TextStyle(
                  color: MediTraceColors.textTrace,
                  fontSize: wordmarkSize,
                  fontWeight: FontWeight.w700,
                ),
              ),
            ],
          ),
        ),
      ],
    );
  }
}
