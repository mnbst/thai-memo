import 'dart:async';
import 'dart:math' as math;

import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../core/theme/app_colors.dart';
import 'mascot.dart';
import '../../l10n/app_localizations.dart';
import '../providers/streak_provider.dart';

/// 炎は金寄り（「伸びている＝金」に合わせる）。エラーの朱は使わない。
const _flame = Color(0xFFB9852E);
const _flameDeep = Color(0xFFA06A1E);

class _Look {
  const _Look(
    this.icon,
    this.iconColor,
    this.bg,
    this.border,
    this.text, {
    this.scale = 1,
    this.ring = false,
  });
  final IconData icon;
  final Color iconColor;
  final Color bg;
  final Color border;
  final Color text;

  /// アイコンの大きさの倍率（2日目の小さい炎）。
  final double scale;

  /// 外側にもう1本、金の輪を足す（100日〜。達成カードと設定のカードだけ）。
  final bool ring;
}

/// 最初の3日は芽から炎へ育ち、その先は節目ごとにチップが温まる。
///   0日      : 白抜きの炎（灰）
///   1日      : 芽（金）
///   2日      : 小さい炎（金）
///   3〜6日   : 炎（金）
///   7〜13日  : ＋淡い金の地
///   14〜29日 : ＋金の縁
///   30〜49日 : 深藍の地に金の炎（例文カードと同じ組み合わせ）
///   50〜99日 : 深藍の地に金の王冠
///   100日〜  : 深藍の地に金のダイヤ＋外側の金の輪
_Look _lookFor(int streak, ColorScheme cs) {
  if (streak == 0) {
    return _Look(Icons.local_fire_department_outlined, cs.onSurfaceVariant,
        cs.surface, cs.outlineVariant, cs.onSurfaceVariant);
  }
  if (streak == 1) {
    return _Look(
        Icons.eco, _flame, cs.surface, cs.outlineVariant, cs.onSurface);
  }
  if (streak == 2) {
    return _Look(Icons.local_fire_department, _flame, cs.surface,
        cs.outlineVariant, cs.onSurface,
        scale: 0.78);
  }
  if (streak < 7) {
    return _Look(Icons.local_fire_department, _flame, cs.surface,
        cs.outlineVariant, cs.onSurface);
  }
  if (streak < 14) {
    return _Look(Icons.local_fire_department, _flameDeep, cs.tertiaryContainer,
        cs.tertiaryContainer, cs.onSurface);
  }
  if (streak < 30) {
    return _Look(Icons.local_fire_department, _flameDeep, cs.tertiaryContainer,
        AppColors.gold, cs.onTertiaryContainer);
  }
  const text = Color(0xFFF4EFE4);
  if (streak < 50) {
    return const _Look(Icons.local_fire_department, AppColors.gold,
        AppColors.indigo, AppColors.gold, text);
  }
  if (streak < 100) {
    return const _Look(Icons.workspace_premium, AppColors.gold,
        AppColors.indigo, AppColors.gold, text);
  }
  return const _Look(
      Icons.diamond, AppColors.gold, AppColors.indigo, AppColors.gold, text,
      scale: 0.9, ring: true);
}

/// 達成カードの添え書きと、タイ語のほめ言葉・その訳（表示言語）。
/// 最初の3日は1日ずつ言い分け、その先は節目が進むほど強くする。
/// [restart] は途切れた後の1日目。
(String, String, String) _burstText(int streak, bool restart, L10n l10n) {
  if (streak <= 1) {
    return (
      restart ? l10n.streakBurstBack : l10n.streakBurstDay1,
      'ดีมาก 👏',
      l10n.streakPraiseWell,
    );
  }
  if (streak == 2) {
    return (l10n.streakBurstDay2, 'เก่งมาก 👍', l10n.streakPraiseGreat);
  }
  if (streak == 3) {
    return (l10n.streakBurstDay3, 'สุดยอด 🎉', l10n.streakPraiseAwesome);
  }
  if (streak < 7) {
    return (l10n.streakBurstKeep, 'สุดยอดไปเลย ✨', l10n.streakPraiseSuper);
  }
  if (streak < 14) {
    return (l10n.streakBurstHabit, 'เก่งสุดๆ 🔥', l10n.streakPraiseAmazing);
  }
  if (streak < 30) {
    return (
      l10n.streakBurstHabitSolid,
      'ยอดเยี่ยมจริงๆ 🏆',
      l10n.streakPraiseExcellent,
    );
  }
  if (streak < 50) {
    return (l10n.streakBurstBuilt, 'ไม่ธรรมดาเลย 💫', l10n.streakPraiseRare);
  }
  if (streak < 100) {
    return (l10n.streakBurstRecord, 'เก่งขั้นเทพ 👑', l10n.streakPraiseGodTier);
  }
  return (l10n.streakBurstLegend, 'เป็นตำนานแล้ว 💎', l10n.streakPraiseLegend);
}

/// 紙吹雪と光で派手に祝う節目。7・14・30・50・100日、その先は100日ごと。
bool isStreakMilestone(int streak) =>
    const {7, 14, 30, 50, 100}.contains(streak) ||
    (streak > 100 && streak % 100 == 0);

/// 節目を大きく出す言い方。7・14日は週、30日は1か月、ほかは日数。
String _milestoneLabel(int streak, L10n l10n) {
  if (streak == 7 || streak == 14) return l10n.streakBurstWeeks(streak ~/ 7);
  if (streak == 30) return l10n.streakBurstMonth;
  return l10n.streakBurstDays(streak);
}

/// 連続が伸びたら、画面中央に炎を出す。学習画面全体（例文・クイズの回答画面）を包む。
/// クイズの回答画面で記録されるので、チップが見えていなくてもその場で祝う。
class StreakCelebrator extends ConsumerStatefulWidget {
  const StreakCelebrator({super.key, required this.child});

  final Widget child;

  @override
  ConsumerState<StreakCelebrator> createState() => _StreakCelebratorState();
}

class _StreakCelebratorState extends ConsumerState<StreakCelebrator> {
  OverlayEntry? _burst;

  @override
  void dispose() {
    _removeBurst();
    super.dispose();
  }

  void _removeBurst() {
    _burst?.remove();
    _burst = null;
  }

  void _maybeCelebrate() {
    if (!mounted || !TickerMode.valuesOf(context).enabled) return;
    final signal = ref.read(streakCelebrationProvider);
    if (signal == ref.read(streakCelebrationSeenProvider)) return;
    ref.read(streakCelebrationSeenProvider.notifier).state = signal;
    _celebrate(ref.read(streakProvider));
  }

  void _celebrate(StreakSummary summary) {
    if (MediaQuery.of(context).disableAnimations) return;
    final overlay = Overlay.maybeOf(context);
    if (overlay == null) return;
    _removeBurst();
    final streak = summary.current;
    final l10n = L10n.of(context);
    // 初めて記録した日が今日でない1日目は、途切れた後の再開。
    final restart =
        summary.firstDate != null && summary.firstDate != summary.today;
    final (done, praise, praiseMeaning) = _burstText(streak, restart, l10n);
    final entry = OverlayEntry(
      builder: (_) => _StreakBurst(
        milestone: _milestoneLabel(streak, l10n),
        done: done,
        praise: praise,
        praiseMeaning: praiseMeaning,
        look: _lookFor(streak, Theme.of(context).colorScheme),
        festive: isStreakMilestone(streak),
        onDone: _removeBurst,
      ),
    );
    _burst = entry;
    overlay.insert(entry);
  }

  @override
  Widget build(BuildContext context) {
    // 見えている（表示中のタブ）ときだけ祝う。隠れている間の合図は、
    // 学習タブへ戻ったときに祝う。
    ref.watch(streakCelebrationProvider);
    TickerMode.valuesOf(context);
    WidgetsBinding.instance.addPostFrameCallback((_) => _maybeCelebrate());
    return widget.child;
  }
}

/// 学習画面ヘッダー、語彙スコアの隣に置く連続日数。
/// 日数が伸びたら弾む。中央の炎は [StreakCelebrator] が出す。
class StreakChip extends ConsumerStatefulWidget {
  const StreakChip({super.key});

  @override
  ConsumerState<StreakChip> createState() => _StreakChipState();
}

class _StreakChipState extends ConsumerState<StreakChip>
    with SingleTickerProviderStateMixin {
  late final AnimationController _bounce = AnimationController(
    vsync: this,
    duration: const Duration(milliseconds: 600),
  );
  late final Animation<double> _scale = TweenSequence([
    TweenSequenceItem(tween: Tween(begin: 1.0, end: 1.3), weight: 35),
    TweenSequenceItem(
      tween: Tween(begin: 1.3, end: 1.0)
          .chain(CurveTween(curve: Curves.elasticOut)),
      weight: 65,
    ),
  ]).animate(_bounce);

  @override
  void dispose() {
    _bounce.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    ref.listen<StreakSummary>(streakProvider, (prev, next) {
      if (prev != null &&
          next.current > prev.current &&
          !MediaQuery.of(context).disableAnimations) {
        _bounce.forward(from: 0);
      }
    });
    final streak = ref.watch(streakProvider).current;
    final l10n = L10n.of(context);
    final theme = Theme.of(context);
    final cs = theme.colorScheme;
    final look = _lookFor(streak, cs);
    const duration = Duration(milliseconds: 400);
    final label = l10n.streakChipDays(streak);
    return ScaleTransition(
      scale: _scale,
      child: AnimatedContainer(
        duration: duration,
        height: 34,
        padding: const EdgeInsets.symmetric(horizontal: 12),
        decoration: BoxDecoration(
          color: look.bg,
          borderRadius: BorderRadius.circular(17),
          border: Border.all(color: look.border, width: 1.2),
        ),
        child: Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            // 白抜き→塗りの炎は、ぽんと膨らんで入れ替える。
            AnimatedSwitcher(
              duration: duration,
              transitionBuilder: (child, anim) => ScaleTransition(
                scale: CurvedAnimation(parent: anim, curve: Curves.easeOutBack),
                child: child,
              ),
              child: Icon(look.icon,
                  key: ValueKey((look.icon, look.scale)),
                  size: 16 * look.scale,
                  color: look.iconColor),
            ),
            const SizedBox(width: 5),
            // 日数は下からせり上がって入れ替える。
            ClipRect(
              child: AnimatedSwitcher(
                duration: duration,
                transitionBuilder: (child, anim) {
                  final incoming = child.key == ValueKey(label);
                  return SlideTransition(
                    position: Tween(
                      begin: Offset(0, incoming ? 1 : -1),
                      end: Offset.zero,
                    ).animate(anim),
                    child: FadeTransition(opacity: anim, child: child),
                  );
                },
                child: Text(
                  label,
                  key: ValueKey(label),
                  style: theme.textTheme.labelLarge?.copyWith(
                    fontWeight: FontWeight.w700,
                    color: look.text,
                  ),
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}

/// 画面中央に弾んで出て、少し浮きながら消える炎。見た目はチップと同じ節目で変わる。
/// タップするとすぐ閉じる。
class _StreakBurst extends StatefulWidget {
  const _StreakBurst({
    required this.milestone,
    required this.done,
    required this.praise,
    required this.praiseMeaning,
    required this.look,
    required this.festive,
    required this.onDone,
  });

  static Duration durationFor(bool festive) =>
      Duration(milliseconds: festive ? 3600 : 2600);

  /// 大きく出す達成（「1週間」「100日」）。
  final String milestone;

  /// 達成の添え書き（「続きました！」）。
  final String done;

  /// タイ語のほめ言葉と、その訳。
  final String praise;
  final String praiseMeaning;
  final _Look look;

  /// 節目の日。後ろに光の筋を回し、紙吹雪を散らし、端末を震わせる。
  final bool festive;
  final VoidCallback onDone;

  @override
  State<_StreakBurst> createState() => _StreakBurstState();
}

class _StreakBurstState extends State<_StreakBurst>
    with SingleTickerProviderStateMixin {
  late final AnimationController _c = AnimationController(
    vsync: this,
    duration: _StreakBurst.durationFor(widget.festive),
  )..forward().whenComplete(widget.onDone);

  @override
  void initState() {
    super.initState();
    if (widget.festive) {
      HapticFeedback.heavyImpact();
      Future.delayed(const Duration(milliseconds: 180), () {
        if (mounted) HapticFeedback.mediumImpact();
      });
    }
  }

  late final Animation<double> _scale = CurvedAnimation(
    parent: _c,
    curve: const Interval(0, 0.25, curve: Curves.elasticOut),
  );
  late final Animation<double> _opacity = TweenSequence([
    TweenSequenceItem(tween: Tween(begin: 0.0, end: 1.0), weight: 10),
    TweenSequenceItem(tween: ConstantTween(1.0), weight: 75),
    TweenSequenceItem(tween: Tween(begin: 1.0, end: 0.0), weight: 15),
  ]).animate(_c);
  late final Animation<Offset> _rise = Tween(
    begin: Offset.zero,
    end: const Offset(0, -0.15),
  ).animate(CurvedAnimation(
    parent: _c,
    curve: const Interval(0.6, 1, curve: Curves.easeIn),
  ));

  @override
  void dispose() {
    _c.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final look = widget.look;
    final cs = theme.colorScheme;
    // 出ている間はタップを受け止め、どこを押してもすぐ閉じる。
    return GestureDetector(
      behavior: HitTestBehavior.opaque,
      onTap: widget.onDone,
      child: Stack(
        children: [
          // 後ろの例文と重ならないよう、画面を少し暗くしてカードを浮かせる。
          Positioned.fill(
            child: FadeTransition(
              opacity: _opacity,
              child: ColoredBox(color: Colors.black.withValues(alpha: 0.3)),
            ),
          ),
          if (widget.festive)
            Positioned.fill(
              child: FadeTransition(
                opacity: _opacity,
                child: ScaleTransition(
                  scale: _scale,
                  child: CustomPaint(painter: _RaysPainter(_c)),
                ),
              ),
            ),
          Center(
            child: SlideTransition(
              position: _rise,
              child: FadeTransition(
                opacity: _opacity,
                child: ScaleTransition(
                  scale: _scale,
                  // 右下にはみ出すスースーが小さい画面・文字拡大でも画面内に収まるよう、
                  // 周りに余白を取る（カードが小さいうちは中央寄せのまま変わらない）。
                  child: Padding(
                    padding: const EdgeInsets.fromLTRB(24, 24, 56, 56),
                    child: Stack(
                      clipBehavior: Clip.none,
                      children: [
                        Container(
                          padding: const EdgeInsets.fromLTRB(40, 32, 40, 28),
                          decoration: BoxDecoration(
                            color: cs.surface,
                            borderRadius: BorderRadius.circular(24),
                            boxShadow: const [
                              BoxShadow(color: Colors.black26, blurRadius: 24),
                            ],
                          ),
                          child: Column(
                            mainAxisSize: MainAxisSize.min,
                            children: [
                              Container(
                                width: 88,
                                height: 88,
                                decoration: BoxDecoration(
                                  color: look.bg,
                                  shape: BoxShape.circle,
                                  border:
                                      Border.all(color: look.border, width: 2),
                                  boxShadow: [
                                    if (look.ring) ...[
                                      const BoxShadow(
                                          color: AppColors.gold,
                                          spreadRadius: 7),
                                      BoxShadow(
                                          color: cs.surface, spreadRadius: 4.5),
                                    ],
                                    BoxShadow(
                                      color: look.iconColor
                                          .withValues(alpha: 0.35),
                                      blurRadius: 24,
                                    ),
                                  ],
                                ),
                                child: Icon(look.icon,
                                    size: 52 * look.scale,
                                    color: look.iconColor),
                              ),
                              const SizedBox(height: 8),
                              Material(
                                color: Colors.transparent,
                                child: Column(
                                  children: [
                                    // 主役は達成（「1週間 続きました！」）。ほめ言葉は添えるだけ。
                                    // 数字だけ大きく、単位（日・週間・か月）は小さく軽くして重さを抜く。
                                    // 数字は金のグラデーション（上が明るく下が深い）で、黒字の重さを抜く。
                                    ShaderMask(
                                      blendMode: BlendMode.srcIn,
                                      shaderCallback: (r) =>
                                          const LinearGradient(
                                        begin: Alignment.topCenter,
                                        end: Alignment.bottomCenter,
                                        colors: [Color(0xFFD8B46A), _flameDeep],
                                      ).createShader(r),
                                      child: Text.rich(
                                        TextSpan(children: [
                                          for (final m in RegExp(r'\d+|\D+')
                                              .allMatches(widget.milestone))
                                            TextSpan(
                                              text: m[0],
                                              style:
                                                  RegExp(r'^\d').hasMatch(m[0]!)
                                                      ? const TextStyle(
                                                          fontSize: 52,
                                                          fontWeight:
                                                              FontWeight.w600,
                                                          letterSpacing: -1,
                                                        )
                                                      : const TextStyle(
                                                          fontSize: 22,
                                                          fontWeight:
                                                              FontWeight.w500,
                                                        ),
                                            ),
                                        ]),
                                        style: theme.textTheme.displaySmall
                                            ?.copyWith(height: 1.15),
                                      ),
                                    ),
                                    Text(
                                      widget.done,
                                      style:
                                          theme.textTheme.titleMedium?.copyWith(
                                        fontSize: 18,
                                        fontWeight: FontWeight.w600,
                                        color: cs.onSurface,
                                      ),
                                    ),
                                    const SizedBox(height: 12),
                                    Text(
                                      widget.praise,
                                      style:
                                          theme.textTheme.titleLarge?.copyWith(
                                        fontSize: 22,
                                        fontWeight: FontWeight.w600,
                                        color: cs.onSurface,
                                      ),
                                    ),
                                    Text(
                                      widget.praiseMeaning,
                                      style:
                                          theme.textTheme.bodySmall?.copyWith(
                                        fontSize: 13,
                                        color: cs.onSurfaceVariant,
                                      ),
                                    ),
                                  ],
                                ),
                              ),
                            ],
                          ),
                        ),
                        // スースーがカードの右下から顔を出して一緒に祝う。節目は応援の顔。
                        Positioned(
                          right: -28,
                          bottom: -34,
                          child: Mascot(
                            mood: widget.festive
                                ? MascotMood.cheer
                                : MascotMood.happy,
                            size: 80,
                            // カードが弾んで出てきてから跳ねる。
                            delay: const Duration(milliseconds: 350),
                          ),
                        ),
                      ],
                    ),
                  ),
                ),
              ),
            ),
          ),
          if (widget.festive)
            Positioned.fill(
              child: CustomPaint(
                painter: _ConfettiPainter(_c, _StreakBurst.durationFor(true)),
              ),
            ),
        ],
      ),
    );
  }
}

/// 節目のカードの後ろで、ゆっくり回る金の光の筋。
class _RaysPainter extends CustomPainter {
  _RaysPainter(this.t) : super(repaint: t);
  final Animation<double> t;

  @override
  void paint(Canvas canvas, Size size) {
    final c = size.center(Offset.zero);
    final r = size.shortestSide * 0.75;
    canvas.save();
    canvas.translate(c.dx, c.dy);
    canvas.rotate(t.value * math.pi / 3);
    final paint = Paint()
      ..shader = RadialGradient(colors: [
        AppColors.gold.withValues(alpha: 0.55),
        AppColors.gold.withValues(alpha: 0),
      ]).createShader(Rect.fromCircle(center: Offset.zero, radius: r));
    const n = 12;
    for (var i = 0; i < n; i++) {
      final a = i * 2 * math.pi / n;
      final path = Path()
        ..moveTo(0, 0)
        ..lineTo(r * math.cos(a - 0.09), r * math.sin(a - 0.09))
        ..lineTo(r * math.cos(a + 0.09), r * math.sin(a + 0.09))
        ..close();
      canvas.drawPath(path, paint);
    }
    canvas.restore();
  }

  @override
  bool shouldRepaint(_RaysPainter old) => false;
}

/// 節目に画面中央から打ち上がって落ちる紙吹雪。
class _ConfettiPainter extends CustomPainter {
  _ConfettiPainter(this.t, this.duration) : super(repaint: t);
  final Animation<double> t;
  final Duration duration;

  static const _colors = [
    AppColors.gold,
    Color(0xFFE8CF95),
    _flameDeep,
    AppColors.indigo,
    Color(0xFFFFFFFF),
  ];
  static final _pieces = () {
    final rnd = math.Random(7);
    return [
      for (var i = 0; i < 110; i++)
        (
          // 上向きに広がる角度（真上 ±75°）と初速。
          angle: -math.pi / 2 + (rnd.nextDouble() - 0.5) * math.pi * 0.85,
          speed: 650 + rnd.nextDouble() * 750,
          spin: (rnd.nextDouble() - 0.5) * 14,
          sway: rnd.nextDouble() * math.pi * 2,
          w: 6 + rnd.nextDouble() * 5,
          h: 9 + rnd.nextDouble() * 7,
          color: _colors[i % _colors.length],
          delay: rnd.nextDouble() * 0.12,
        ),
    ];
  }();

  @override
  void paint(Canvas canvas, Size size) {
    final total = duration.inMilliseconds / 1000;
    final origin = size.center(Offset.zero);
    const gravity = 1400.0;
    final paint = Paint();
    for (final p in _pieces) {
      final s = t.value * total - p.delay;
      if (s <= 0) continue;
      // 空気抵抗で横の勢いを落とし、ひらひら揺らす。
      final drag = math.exp(-1.8 * s);
      final vx = p.speed * math.cos(p.angle);
      final vy = p.speed * math.sin(p.angle);
      final x =
          origin.dx + vx * (1 - drag) / 1.8 + math.sin(s * 6 + p.sway) * 14;
      final y =
          origin.dy + vy * (1 - drag) / 1.8 + 0.5 * gravity * s * s * 0.35;
      final fade = (1 - (t.value - 0.8) / 0.2).clamp(0.0, 1.0);
      paint.color = p.color.withValues(alpha: fade);
      canvas.save();
      canvas.translate(x, y);
      canvas.rotate(p.spin * s);
      // 裏返るように縦幅を伸び縮みさせる。
      final flip = math.cos(s * 9 + p.sway).abs();
      canvas.drawRect(
        Rect.fromCenter(center: Offset.zero, width: p.w, height: p.h * flip),
        paint,
      );
      canvas.restore();
    }
  }

  @override
  bool shouldRepaint(_ConfettiPainter old) => false;
}

/// 設定画面、語彙スコアの下に置く連続日数のカード。直近7日の帯と次の節目。
class StreakCard extends ConsumerWidget {
  const StreakCard({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final summary = ref.watch(streakProvider);
    final l10n = L10n.of(context);
    final theme = Theme.of(context);
    final cs = theme.colorScheme;
    final look = _lookFor(summary.current, cs);
    final next = summary.nextMilestone;
    final title = summary.current > 0
        ? l10n.streakTitle(summary.current)
        : summary.hasHistory
            ? l10n.streakRestart
            : l10n.streakStart;
    final weekdays = l10n.streakWeekdayLetters.characters.toList();

    return Card(
      child: Padding(
        padding: const EdgeInsets.fromLTRB(18, 16, 18, 16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              children: [
                Container(
                  width: 30,
                  height: 30,
                  decoration: BoxDecoration(
                    color: look.bg,
                    shape: BoxShape.circle,
                    border: Border.all(color: look.border, width: 1.2),
                    boxShadow: [
                      if (look.ring) ...[
                        const BoxShadow(
                            color: AppColors.gold, spreadRadius: 3.5),
                        BoxShadow(color: cs.surface, spreadRadius: 2.2),
                      ],
                    ],
                  ),
                  child: Icon(look.icon,
                      size: 18 * look.scale, color: look.iconColor),
                ),
                const SizedBox(width: 8),
                Expanded(
                  child: Text(
                    title,
                    style: theme.textTheme.titleMedium
                        ?.copyWith(fontWeight: FontWeight.w700),
                  ),
                ),
                if (summary.best > 0)
                  Text(
                    l10n.streakBest(summary.best),
                    style: theme.textTheme.bodySmall
                        ?.copyWith(color: cs.onSurfaceVariant),
                  ),
              ],
            ),
            const SizedBox(height: 14),
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                for (var offset = 6; offset >= 0; offset--)
                  _DayMark(
                    summary: summary,
                    day: summary.today.subtract(Duration(days: offset)),
                    label: offset == 0
                        ? l10n.streakToday
                        : weekdays[summary.today
                                .subtract(Duration(days: offset))
                                .weekday -
                            1],
                  ),
              ],
            ),
            if (summary.current > 0 && next != null) ...[
              const SizedBox(height: 12),
              Text(
                l10n.streakNextMilestone(next - summary.current, next),
                style: theme.textTheme.bodySmall
                    ?.copyWith(color: AppColors.goldInk),
              ),
            ],
          ],
        ),
      ),
    );
  }
}

class _DayMark extends StatelessWidget {
  const _DayMark({
    required this.summary,
    required this.day,
    required this.label,
  });

  final StreakSummary summary;
  final DateTime day;
  final String label;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final cs = theme.colorScheme;
    final isToday = day == summary.today;
    final done = summary.isDone(day);
    final first = summary.firstDate;
    // 記録を始める前の日は丸を描かない（最初から欠けて見せない）。
    final beforeStart = !isToday && (first == null || day.isBefore(first));

    return Column(
      children: [
        SizedBox(
          width: 30,
          height: 30,
          child: beforeStart
              ? Center(
                  child: Text('―',
                      style: TextStyle(color: cs.outlineVariant, fontSize: 14)),
                )
              : Container(
                  decoration: BoxDecoration(
                    shape: BoxShape.circle,
                    color: done ? AppColors.gold : null,
                    border: Border.all(
                      color:
                          done || isToday ? AppColors.gold : cs.outlineVariant,
                      width: 1.5,
                    ),
                  ),
                  child: done
                      ? const Icon(Icons.check, size: 16, color: Colors.white)
                      : null,
                ),
        ),
        const SizedBox(height: 5),
        Text(
          label,
          style: theme.textTheme.labelSmall?.copyWith(
            color: isToday ? cs.onSurface : cs.onSurfaceVariant,
            fontWeight: isToday ? FontWeight.w700 : null,
          ),
        ),
      ],
    );
  }
}
