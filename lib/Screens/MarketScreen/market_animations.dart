import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';

/// Fades and slides its child up once. Pass [animate] = false for items that
/// have already appeared, so scrolling back doesn't replay the effect.
class FadeSlideIn extends StatefulWidget {
  final Widget child;
  final Duration delay;
  final bool animate;

  const FadeSlideIn({
    super.key,
    required this.child,
    this.delay = Duration.zero,
    this.animate = true,
  });

  @override
  State<FadeSlideIn> createState() => _FadeSlideInState();
}

class _FadeSlideInState extends State<FadeSlideIn>
    with SingleTickerProviderStateMixin {
  late final AnimationController _c = AnimationController(
    vsync: this,
    duration: const Duration(milliseconds: 420),
    value: widget.animate ? 0 : 1,
  );
  late final Animation<double> _t = CurvedAnimation(
    parent: _c,
    curve: Curves.easeOutCubic,
  );

  @override
  void initState() {
    super.initState();
    if (widget.animate) {
      Future.delayed(widget.delay, () {
        if (mounted) _c.forward();
      });
    }
  }

  @override
  void dispose() {
    _c.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) => FadeTransition(
    opacity: _t,
    child: SlideTransition(
      position: Tween(
        begin: const Offset(0, 0.12),
        end: Offset.zero,
      ).animate(_t),
      child: widget.child,
    ),
  );
}

/// Shrinks slightly while pressed. Uses a [Listener], so taps still reach the
/// child's own gesture detectors.
class PressableScale extends StatefulWidget {
  final Widget child;
  const PressableScale({super.key, required this.child});

  @override
  State<PressableScale> createState() => _PressableScaleState();
}

class _PressableScaleState extends State<PressableScale> {
  bool _down = false;

  void _set(bool v) {
    if (mounted && _down != v) setState(() => _down = v);
  }

  @override
  Widget build(BuildContext context) => Listener(
    onPointerDown: (_) => _set(true),
    onPointerUp: (_) => _set(false),
    onPointerCancel: (_) => _set(false),
    child: AnimatedScale(
      scale: _down ? 0.96 : 1,
      duration: const Duration(milliseconds: 120),
      curve: Curves.easeOut,
      child: widget.child,
    ),
  );
}

/// Heart button with a small "pop" when toggled.
class PopHeart extends StatelessWidget {
  final bool liked;
  final VoidCallback onTap;
  final Color color;

  /// Just the icon, without the white circle behind it.
  final bool bare;

  const PopHeart({
    super.key,
    required this.liked,
    required this.onTap,
    required this.color,
    this.bare = false,
  });

  @override
  Widget build(BuildContext context) => GestureDetector(
    onTap: onTap,
    child: Container(
      width: bare ? 24.w : 28.w,
      height: bare ? 24.w : 28.w,
      decoration: bare
          ? null
          : const BoxDecoration(color: Colors.white, shape: BoxShape.circle),
      child: AnimatedSwitcher(
        duration: const Duration(milliseconds: 350),
        switchInCurve: Curves.elasticOut,
        transitionBuilder: (child, a) =>
            ScaleTransition(scale: a, child: child),
        child: Icon(
          liked ? Icons.favorite : Icons.favorite_border,
          key: ValueKey(liked),
          size: bare ? 22.sp : 16.sp,
          color: liked
              ? color
              : (bare ? const Color(0xFF7A6D70) : Colors.black87),
        ),
      ),
    ),
  );
}

/// Pulsing placeholder grid shown while the first page of listings loads.
class SkeletonGrid extends StatefulWidget {
  const SkeletonGrid({super.key});

  @override
  State<SkeletonGrid> createState() => _SkeletonGridState();
}

class _SkeletonGridState extends State<SkeletonGrid>
    with SingleTickerProviderStateMixin {
  late final AnimationController _c = AnimationController(
    vsync: this,
    duration: const Duration(milliseconds: 800),
  )..repeat(reverse: true);

  @override
  void dispose() {
    _c.dispose();
    super.dispose();
  }

  Widget _bar(double width) => Container(
    width: width,
    height: 10.h,
    margin: EdgeInsets.fromLTRB(9.w, 0, 9.w, 8.h),
    decoration: BoxDecoration(
      color: const Color(0xFFF1E7E7),
      borderRadius: BorderRadius.circular(4.r),
    ),
  );

  Widget _tile() => Container(
    clipBehavior: Clip.antiAlias,
    decoration: BoxDecoration(
      color: Colors.white,
      borderRadius: BorderRadius.circular(14.r),
      border: Border.all(color: const Color(0xFFF3E9E9)),
    ),
    child: Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        const Expanded(
          child: ColoredBox(color: Color(0xFFF6EDED), child: SizedBox.expand()),
        ),
        SizedBox(height: 10.h),
        _bar(110.w),
        _bar(70.w),
        _bar(90.w),
      ],
    ),
  );

  @override
  Widget build(BuildContext context) => FadeTransition(
    opacity: Tween(begin: 0.45, end: 1.0).animate(_c),
    child: GridView.count(
      shrinkWrap: true,
      physics: const NeverScrollableScrollPhysics(),
      padding: EdgeInsets.symmetric(horizontal: 12.w),
      crossAxisCount: 2,
      crossAxisSpacing: 10.w,
      mainAxisSpacing: 10.h,
      childAspectRatio: 0.72,
      children: List.generate(4, (_) => _tile()),
    ),
  );
}
