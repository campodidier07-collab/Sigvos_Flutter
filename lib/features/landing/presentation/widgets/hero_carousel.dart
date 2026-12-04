import 'dart:async';

import 'package:flutter/material.dart';

import '../../../../core/theme/app_colors.dart';
import '../../../../shared/widgets/buttons.dart';
import '../../../../shared/widgets/smart_image.dart';
import '../../data/landing_content.dart';

/// Full-bleed auto-advancing hero, mirroring the web carousel.
class HeroCarousel extends StatefulWidget {
  const HeroCarousel({
    super.key,
    required this.hero,
    required this.height,
    required this.topInset,
    required this.onPrimary,
    required this.onSecondary,
    this.autoplay = true,
  });

  final HeroSection hero;
  final double height;

  /// Space reserved for the overlaid navbar.
  final double topInset;
  final VoidCallback onPrimary;
  final VoidCallback onSecondary;
  final bool autoplay;

  @override
  State<HeroCarousel> createState() => _HeroCarouselState();
}

class _HeroCarouselState extends State<HeroCarousel> {
  static const _interval = Duration(seconds: 6);

  final _controller = PageController();
  Timer? _timer;
  int _index = 0;

  List<HeroSlide> get _slides => widget.hero.slides;

  @override
  void initState() {
    super.initState();
    _restartTimer();
  }

  @override
  void didUpdateWidget(HeroCarousel oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (identical(oldWidget.hero, widget.hero) && oldWidget.autoplay == widget.autoplay) {
      return;
    }
    if (_index >= _slides.length) {
      _index = 0;
      if (_controller.hasClients) _controller.jumpToPage(0);
    }
    _restartTimer();
  }

  void _restartTimer() {
    _timer?.cancel();
    if (!widget.autoplay || _slides.length < 2) return;
    _timer = Timer.periodic(_interval, (_) {
      if (!mounted || !_controller.hasClients) return;
      final next = (_index + 1) % _slides.length;
      _controller.animateToPage(
        next,
        duration: const Duration(milliseconds: 900),
        curve: Curves.easeInOutCubic,
      );
    });
  }

  @override
  void dispose() {
    _timer?.cancel();
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return SizedBox(
      height: widget.height,
      child: Stack(
        fit: StackFit.expand,
        children: [
          PageView.builder(
            controller: _controller,
            itemCount: _slides.length,
            onPageChanged: (i) {
              setState(() => _index = i);
              _restartTimer(); // manual swipe resets the countdown
            },
            itemBuilder: (context, i) => _HeroSlideView(
              slide: _slides[i],
              active: i == _index,
              topInset: widget.topInset,
              primaryCta: widget.hero.primaryCta,
              secondaryCta: widget.hero.secondaryCta,
              onPrimary: widget.onPrimary,
              onSecondary: widget.onSecondary,
            ),
          ),
          if (_slides.length > 1)
            Positioned(
              left: 0,
              right: 0,
              bottom: 28,
              child: _Dots(
                count: _slides.length,
                index: _index,
                onTap: (i) => _controller.animateToPage(
                  i,
                  duration: const Duration(milliseconds: 600),
                  curve: Curves.easeOutCubic,
                ),
              ),
            ),
        ],
      ),
    );
  }
}

class _HeroSlideView extends StatelessWidget {
  const _HeroSlideView({
    required this.slide,
    required this.active,
    required this.topInset,
    required this.primaryCta,
    required this.secondaryCta,
    required this.onPrimary,
    required this.onSecondary,
  });

  final HeroSlide slide;
  final bool active;
  final double topInset;
  final String primaryCta;
  final String secondaryCta;
  final VoidCallback onPrimary;
  final VoidCallback onSecondary;

  @override
  Widget build(BuildContext context) {
    final t = Theme.of(context).textTheme;
    final width = MediaQuery.sizeOf(context).width;
    final titleSize = width < 380 ? 34.0 : (width < 700 ? 40.0 : 56.0);
    final titleStyle = t.displayLarge?.copyWith(
      color: Colors.white,
      fontSize: titleSize,
      height: 1.1,
      shadows: const [Shadow(color: Colors.black38, blurRadius: 18)],
    );

    return Stack(
      fit: StackFit.expand,
      children: [
        // Slow Ken Burns zoom on the active slide.
        TweenAnimationBuilder<double>(
          key: ValueKey(active),
          tween: Tween(begin: active ? 1.12 : 1.0, end: 1.0),
          duration: const Duration(seconds: 7),
          curve: Curves.easeOut,
          builder: (context, scale, child) => Transform.scale(scale: scale, child: child),
          child: SmartImage(asset: slide.imageAsset, url: slide.imageUrl),
        ),
        const DecoratedBox(
          decoration: BoxDecoration(
            gradient: LinearGradient(
              begin: Alignment.topCenter,
              end: Alignment.bottomCenter,
              colors: [Color(0xB3123222), Color(0x8C1B4A30), Color(0xD90E2619)],
              stops: [0, .5, 1],
            ),
          ),
        ),
        SafeArea(
          bottom: false,
          child: Padding(
            padding: EdgeInsets.fromLTRB(24, topInset, 24, 64),
            child: Center(
              child: ConstrainedBox(
                constraints: const BoxConstraints(maxWidth: 720),
                child: AnimatedSlide(
                  offset: active ? Offset.zero : const Offset(0, .06),
                  duration: const Duration(milliseconds: 700),
                  curve: Curves.easeOutCubic,
                  child: AnimatedOpacity(
                    opacity: active ? 1 : 0,
                    duration: const Duration(milliseconds: 700),
                    child: Column(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        Text.rich(
                          TextSpan(children: [
                            TextSpan(text: slide.title),
                            if (slide.highlight.isNotEmpty)
                              TextSpan(
                                text: '\n${slide.highlight}',
                                style: const TextStyle(color: AppColors.mint),
                              ),
                          ]),
                          textAlign: TextAlign.center,
                          style: titleStyle,
                        ),
                        const SizedBox(height: 20),
                        Text(
                          slide.subtitle,
                          textAlign: TextAlign.center,
                          style: t.bodyLarge?.copyWith(
                            color: Colors.white.withValues(alpha: .92),
                            fontSize: width < 380 ? 15 : 17,
                            height: 1.5,
                          ),
                        ),
                        const SizedBox(height: 32),
                        Wrap(
                          alignment: WrapAlignment.center,
                          spacing: 12,
                          runSpacing: 12,
                          children: [
                            PillButton(label: primaryCta, onPressed: onPrimary),
                            PillButton(
                              label: secondaryCta,
                              onPressed: onSecondary,
                              variant: PillVariant.glass,
                            ),
                          ],
                        ),
                      ],
                    ),
                  ),
                ),
              ),
            ),
          ),
        ),
      ],
    );
  }
}

class _Dots extends StatelessWidget {
  const _Dots({required this.count, required this.index, required this.onTap});

  final int count;
  final int index;
  final ValueChanged<int> onTap;

  @override
  Widget build(BuildContext context) {
    return Row(
      mainAxisAlignment: MainAxisAlignment.center,
      children: [
        for (var i = 0; i < count; i++)
          Semantics(
            button: true,
            label: 'Diapositiva ${i + 1} de $count',
            selected: i == index,
            child: GestureDetector(
              onTap: () => onTap(i),
              behavior: HitTestBehavior.opaque,
              child: Padding(
                padding: const EdgeInsets.all(5),
                child: AnimatedContainer(
                  duration: const Duration(milliseconds: 300),
                  width: i == index ? 26 : 10,
                  height: 10,
                  decoration: BoxDecoration(
                    color: i == index ? Colors.white : Colors.white.withValues(alpha: .45),
                    borderRadius: BorderRadius.circular(99),
                  ),
                ),
              ),
            ),
          ),
      ],
    );
  }
}
