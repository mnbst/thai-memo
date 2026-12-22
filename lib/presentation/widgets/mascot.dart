import 'dart:async';
import 'dart:math' as math;

import 'package:flutter/material.dart';

import '../../core/constants/mascot_lines.dart';
import '../../core/theme/app_colors.dart';

/// マスコット「スースー」（タイの闘魚ベタ）の表情。
enum MascotMood {
  normal('betta_normal'),
  happy('betta_happy'),
  surprised('betta_surprised'),
  sad('betta_sad'),
  cheer('betta_cheer');

  const MascotMood(this._file);
  final String _file;

  String get asset => 'assets/mascot/$_file.png';
}

/// スースーの絵。
///
/// 表情は静止画で、出てきたときの動き（喜ぶと跳ねて泡が浮かぶ、がっかりは
/// 沈んで波紋が広がる）は Flutter 側で重ねる。Rive で動かすときもここだけ替える。
class Mascot extends StatefulWidget {
  const Mascot({
    super.key,
    required this.mood,
    this.size = 64,
    this.react = true,
    this.delay = Duration.zero,
  });

  final MascotMood mood;
  final double size;

  /// 反応の動きを流すまでの間（フェードインで出てくる画面に置くとき用）。
  final Duration delay;

  /// 出したとき（と表情が変わったとき）に反応の動きを1回流すか。
  final bool react;

  @override
  State<Mascot> createState() => _MascotState();
}

class _MascotState extends State<Mascot> with SingleTickerProviderStateMixin {
  late final AnimationController _controller = AnimationController(
    vsync: this,
    duration: const Duration(milliseconds: 1100),
    // 動かさないときは終わった姿で置く。
    value: 1,
  );

  @override
  void initState() {
    super.initState();
    _scheduleReaction();
  }

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    // 表示中に「視差効果を減らす」が入ったら、待ちも動きも止めて終わった姿にする。
    if (MediaQuery.maybeDisableAnimationsOf(context) ?? false) {
      _delayTimer?.cancel();
      _controller.value = 1;
    }
  }

  @override
  void didUpdateWidget(Mascot oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (oldWidget.mood != widget.mood) _scheduleReaction();
  }

  Timer? _delayTimer;

  void _scheduleReaction() {
    if (!widget.react) return;
    _delayTimer?.cancel();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (!mounted || MediaQuery.of(context).disableAnimations) return;
      _delayTimer = Timer(widget.delay, () {
        if (!mounted || MediaQuery.of(context).disableAnimations) return;
        _controller.forward(from: 0);
      });
    });
  }

  @override
  void dispose() {
    _delayTimer?.cancel();
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final size = widget.size;
    return ExcludeSemantics(
      child: SizedBox.square(
        dimension: size,
        child: AnimatedBuilder(
          animation: _controller,
          builder: (context, child) {
            final t = _controller.value;
            final motion = _motion(widget.mood, t, size);
            return CustomPaint(
              painter: _MascotEffectPainter(mood: widget.mood, t: t),
              foregroundPainter: _MascotBubblePainter(mood: widget.mood, t: t),
              child: Transform.translate(
                offset: Offset(motion.dx, motion.dy),
                child: Transform.rotate(angle: motion.angle, child: child),
              ),
            );
          },
          child: Image.asset(
            widget.mood.asset,
            width: size,
            height: size,
            filterQuality: FilterQuality.medium,
            gaplessPlayback: true,
          ),
        ),
      ),
    );
  }
}

/// スースーと吹き出しのセリフ。
///
/// セリフは表示中のロケール（＝アプリの言語）で出す。
class MascotSpeech extends StatelessWidget {
  const MascotSpeech({
    super.key,
    required this.mood,
    required this.line,
    this.size = 88,
    this.delay = Duration.zero,
  });

  final MascotMood mood;
  final MascotLine line;
  final double size;
  final Duration delay;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    return Row(
      children: [
        Mascot(mood: mood, size: size, delay: delay),
        const SizedBox(width: 12),
        Flexible(
          child: Container(
            padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 10),
            decoration: BoxDecoration(
              color: theme.colorScheme.surfaceContainerHigh,
              borderRadius: BorderRadius.circular(16),
            ),
            child: Text(
              line.of(Localizations.localeOf(context)),
              style: theme.textTheme.bodyMedium?.copyWith(
                color: theme.colorScheme.onSurface,
                fontWeight: FontWeight.w600,
                height: 1.5,
              ),
            ),
          ),
        ),
      ],
    );
  }
}

/// 表情ごとの体の動き。t=1 で必ず元の位置に戻る。
({double dx, double dy, double angle}) _motion(
    MascotMood mood, double t, double size) {
  double arc(double from, double to) {
    if (t <= from || t >= to) return 0;
    return math.sin(math.pi * (t - from) / (to - from));
  }

  switch (mood) {
    case MascotMood.happy:
    case MascotMood.cheer:
      // 大きく1回、小さく1回跳ねる。
      return (
        dx: 0.0,
        dy: -size * (0.20 * arc(0, 0.42) + 0.07 * arc(0.42, 0.66)),
        angle: -0.10 * arc(0, 0.42),
      );
    case MascotMood.surprised:
      return (dx: 0.0, dy: -size * 0.10 * arc(0, 0.22), angle: 0.0);
    case MascotMood.sad:
      // 少し沈んで、ゆらゆらしながら戻る。
      final sway = math.sin(t * math.pi * 4) * (1 - t);
      return (dx: 0.0, dy: size * 0.10 * arc(0, 1), angle: 0.06 * sway);
    case MascotMood.normal:
      // 泳ぐ。向いている方（右）へ少し進んで戻るあいだに、浮き沈みを1回半。
      // 浮くときは頭が上、沈むときは下を向く。始まりと終わりは静止に揃える。
      final env = arc(0, 1);
      final phase = t * math.pi * 3;
      return (
        dx: size * 0.06 * env,
        dy: size * 0.05 * math.sin(phase) * env,
        angle: -0.08 * math.cos(phase) * env,
      );
  }
}

/// がっかりのときの波紋。絵の後ろ、足元に広がる。
class _MascotEffectPainter extends CustomPainter {
  _MascotEffectPainter({required this.mood, required this.t});

  final MascotMood mood;
  final double t;

  @override
  void paint(Canvas canvas, Size size) {
    if (mood != MascotMood.sad || t >= 1) return;
    final p = Curves.easeOut.transform((t / 0.8).clamp(0.0, 1.0));
    final rx = size.width * (0.18 + 0.32 * p);
    final paint = Paint()
      ..style = PaintingStyle.stroke
      ..strokeWidth = 1.5
      ..color = AppColors.indigo.withValues(alpha: 0.45 * (1 - p));
    canvas.drawOval(
      Rect.fromCenter(
        center: Offset(size.width * 0.5, size.height * 0.94),
        width: rx * 2,
        height: rx * 0.6,
      ),
      paint,
    );
  }

  @override
  bool shouldRepaint(_MascotEffectPainter old) =>
      old.t != t || old.mood != mood;
}

/// 喜ぶ・応援・驚くのときの泡。口元から浮かんで消える。
class _MascotBubblePainter extends CustomPainter {
  _MascotBubblePainter({required this.mood, required this.t});

  final MascotMood mood;
  final double t;

  // (出だしの遅れ, 大きさ, 横揺れの位相)
  static const _bubbles = [
    (0.00, 0.050, 0.0),
    (0.08, 0.034, 1.7),
    (0.16, 0.060, 3.1),
    (0.26, 0.030, 4.4),
    (0.34, 0.044, 5.6),
  ];

  @override
  void paint(Canvas canvas, Size size) {
    final count = switch (mood) {
      MascotMood.happy || MascotMood.cheer => _bubbles.length,
      MascotMood.surprised => 2,
      _ => 0,
    };
    if (count == 0 || t >= 1) return;
    final fill = Paint()..color = Colors.white.withValues(alpha: 0.55);
    final stroke = Paint()
      ..style = PaintingStyle.stroke
      ..strokeWidth = 1.4;
    final shine = Paint();
    for (var i = 0; i < count; i++) {
      final (delay, radius, phase) = _bubbles[i];
      final p = ((t - delay) / 0.62).clamp(0.0, 1.0);
      if (p <= 0 || p >= 1) continue;
      final opacity = p < 0.15 ? p / 0.15 : 1 - (p - 0.15) / 0.85;
      final r = size.width * radius * (0.7 + 0.3 * p);
      final center = Offset(
        size.width * (0.86 + 0.05 * math.sin(p * math.pi * 2 + phase)),
        size.height * (0.50 - 0.75 * p),
      );
      stroke.color = const Color(0xFF3D63AB).withValues(alpha: opacity);
      fill.color = Colors.white.withValues(alpha: 0.55 * opacity);
      shine.color = Colors.white.withValues(alpha: 0.9 * opacity);
      canvas
        ..drawCircle(center, r, fill)
        ..drawCircle(center, r, stroke)
        ..drawCircle(center + Offset(-r * 0.35, -r * 0.35), r * 0.25, shine);
    }
  }

  @override
  bool shouldRepaint(_MascotBubblePainter old) =>
      old.t != t || old.mood != mood;
}
