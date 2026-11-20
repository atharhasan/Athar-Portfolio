import 'dart:math' as math;
import 'dart:ui' show PointerDeviceKind;

import 'package:athar_portfolio/core/animations/motion_config.dart';
import 'package:athar_portfolio/core/constants/app_durations.dart';
import 'package:athar_portfolio/core/constants/app_spacing.dart';
import 'package:athar_portfolio/core/responsive/breakpoints.dart';
import 'package:athar_portfolio/core/responsive/responsive_extensions.dart';
import 'package:athar_portfolio/core/theme/app_palette.dart';
import 'package:athar_portfolio/features/portfolio/domain/entities/project.dart';
import 'package:athar_portfolio/features/portfolio/presentation/widgets/projects/project_card.dart';
import 'package:athar_portfolio/features/portfolio/presentation/widgets/projects/project_detail_sheet.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

/// Drag, fling or arrow-key your way through the work. Cards rotate in
/// perspective as they pass the centre; the focused one is tappable for the
/// full case study.
class ProjectCarousel extends StatefulWidget {
  const ProjectCarousel({required this.projects, super.key});

  final List<Project> projects;

  @override
  State<ProjectCarousel> createState() => _ProjectCarouselState();
}

class _ProjectCarouselState extends State<ProjectCarousel> {
  PageController? _controller;
  ScreenSize? _breakpoint;
  int _currentPage = 0;

  static double _viewportFraction(ScreenSize size) => switch (size) {
        ScreenSize.mobile => 0.74,
        ScreenSize.tablet => 0.52,
        ScreenSize.desktop => 0.40,
        ScreenSize.wide => 0.36,
      };

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();

    // The viewport fraction is fixed per controller, so a breakpoint change
    // needs a fresh one — keeping the visitor on the same card.
    final breakpoint = context.screen;
    if (_controller != null && _breakpoint == breakpoint) return;

    _breakpoint = breakpoint;
    _controller?.dispose();
    _controller = PageController(
      viewportFraction: _viewportFraction(breakpoint),
      initialPage: _currentPage,
    );
  }

  @override
  void dispose() {
    _controller?.dispose();
    super.dispose();
  }

  void _goTo(int index) {
    final target = index.clamp(0, widget.projects.length - 1);
    _controller?.animateToPage(
      target,
      duration: AppDurations.medium,
      curve: Curves.easeOutCubic,
    );
  }

  void _onCardTap(int index) {
    if (index == _currentPage) {
      showProjectDetail(context, widget.projects[index]);
    } else {
      _goTo(index);
    }
  }

  @override
  Widget build(BuildContext context) {
    final controller = _controller;
    if (controller == null) return const SizedBox.shrink();

    final phoneWidth = context.responsive<double>(
      mobile: 178,
      tablet: 196,
      desktop: 214,
      wide: 226,
    );
    final carouselHeight = phoneWidth * 19 / 9 + 190;

    return Column(
      children: <Widget>[
        SizedBox(
          height: carouselHeight,
          child: CallbackShortcuts(
            bindings: <ShortcutActivator, VoidCallback>{
              const SingleActivator(LogicalKeyboardKey.arrowLeft): () => _goTo(_currentPage - 1),
              const SingleActivator(LogicalKeyboardKey.arrowRight): () => _goTo(_currentPage + 1),
            },
            child: Focus(
              child: Stack(
                alignment: Alignment.center,
                children: <Widget>[
                  ScrollConfiguration(
                    // Web and desktop visitors expect to drag with the mouse.
                    behavior: ScrollConfiguration.of(context).copyWith(
                      dragDevices: <PointerDeviceKind>{
                        PointerDeviceKind.touch,
                        PointerDeviceKind.mouse,
                        PointerDeviceKind.trackpad,
                        PointerDeviceKind.stylus,
                      },
                      scrollbars: false,
                    ),
                    child: PageView.builder(
                      controller: controller,
                      itemCount: widget.projects.length,
                      onPageChanged: (index) => setState(() => _currentPage = index),
                      itemBuilder: (context, index) {
                        return _PerspectiveItem(
                          controller: controller,
                          index: index,
                          // Hoisted so dragging only re-runs the transform,
                          // never the card or its running mock.
                          child: ProjectCard(
                            project: widget.projects[index],
                            phoneWidth: phoneWidth,
                            onOpenDetails: () => _onCardTap(index),
                          ),
                        );
                      },
                    ),
                  ),
                  if (context.isDesktop) ...<Widget>[
                    Positioned(
                      left: 0,
                      child: _CarouselArrow(
                        icon: Icons.chevron_left_rounded,
                        onTap: _currentPage > 0 ? () => _goTo(_currentPage - 1) : null,
                      ),
                    ),
                    Positioned(
                      right: 0,
                      child: _CarouselArrow(
                        icon: Icons.chevron_right_rounded,
                        onTap: _currentPage < widget.projects.length - 1
                            ? () => _goTo(_currentPage + 1)
                            : null,
                      ),
                    ),
                  ],
                ],
              ),
            ),
          ),
        ),
        const SizedBox(height: AppSpacing.lg),
        _PageDots(
          count: widget.projects.length,
          current: _currentPage,
          onTap: _goTo,
        ),
      ],
    );
  }
}

class _PerspectiveItem extends StatelessWidget {
  const _PerspectiveItem({
    required this.controller,
    required this.index,
    required this.child,
  });

  final PageController controller;
  final int index;
  final Widget child;

  @override
  Widget build(BuildContext context) {
    if (MotionConfig.reducedOf(context)) {
      return Padding(
        padding: const EdgeInsets.symmetric(horizontal: AppSpacing.sm),
        child: child,
      );
    }

    return AnimatedBuilder(
      animation: controller,
      child: child,
      builder: (context, child) {
        final page = controller.hasClients && controller.position.haveDimensions
            ? (controller.page ?? controller.initialPage.toDouble())
            : controller.initialPage.toDouble();

        final delta = (index - page).clamp(-2.0, 2.0);
        final distance = delta.abs();

        final matrix = Matrix4.identity()
          ..setEntry(3, 2, 0.0015)
          ..rotateY(-delta * 0.5)
          ..translate(0.0, distance * 18, 0.0)
          ..scale(1 - math.min(distance * 0.14, 0.4));

        return Opacity(
          opacity: (1 - distance * 0.42).clamp(0.0, 1.0),
          child: Transform(
            alignment: Alignment.center,
            transform: matrix,
            child: Padding(
              padding: const EdgeInsets.symmetric(horizontal: AppSpacing.sm),
              child: child,
            ),
          ),
        );
      },
    );
  }
}

class _CarouselArrow extends StatelessWidget {
  const _CarouselArrow({required this.icon, required this.onTap});

  final IconData icon;
  final VoidCallback? onTap;

  @override
  Widget build(BuildContext context) {
    final palette = context.palette;
    final enabled = onTap != null;

    return AnimatedOpacity(
      opacity: enabled ? 1 : 0.25,
      duration: AppDurations.fast,
      child: IconButton(
        onPressed: onTap,
        style: IconButton.styleFrom(
          backgroundColor: palette.glassFillStrong,
          shape: CircleBorder(side: BorderSide(color: palette.glassBorder)),
          padding: const EdgeInsets.all(AppSpacing.md - 4),
        ),
        icon: Icon(icon, color: palette.textPrimary),
      ),
    );
  }
}

class _PageDots extends StatelessWidget {
  const _PageDots({
    required this.count,
    required this.current,
    required this.onTap,
  });

  final int count;
  final int current;
  final ValueChanged<int> onTap;

  @override
  Widget build(BuildContext context) {
    final palette = context.palette;

    return Row(
      mainAxisAlignment: MainAxisAlignment.center,
      children: <Widget>[
        for (int index = 0; index < count; index++)
          GestureDetector(
            onTap: () => onTap(index),
            child: AnimatedContainer(
              duration: AppDurations.fast,
              curve: Curves.easeOut,
              margin: const EdgeInsets.symmetric(horizontal: 4),
              width: index == current ? 26 : 8,
              height: 8,
              decoration: BoxDecoration(
                borderRadius: BorderRadius.circular(AppSpacing.radiusPill),
                gradient: index == current ? palette.brandGradient : null,
                color: index == current ? null : palette.glassBorder,
              ),
            ),
          ),
      ],
    );
  }
}
