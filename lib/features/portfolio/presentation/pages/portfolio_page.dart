import 'package:athar_portfolio/core/constants/app_durations.dart';
import 'package:athar_portfolio/core/constants/app_spacing.dart';
import 'package:athar_portfolio/core/di/injection_container.dart';
import 'package:athar_portfolio/core/responsive/responsive_extensions.dart';
import 'package:athar_portfolio/core/theme/app_palette.dart';
import 'package:athar_portfolio/core/utils/frame_scheduling.dart';
import 'package:athar_portfolio/core/widgets/aurora_background.dart';
import 'package:athar_portfolio/core/widgets/gradient_button.dart';
import 'package:athar_portfolio/features/contact/domain/entities/cv_source.dart';
import 'package:athar_portfolio/features/contact/presentation/cubit/contact_links_cubit.dart';
import 'package:athar_portfolio/features/contact/presentation/cubit/cv_cubit.dart';
import 'package:athar_portfolio/features/portfolio/domain/entities/portfolio.dart';
import 'package:athar_portfolio/features/portfolio/presentation/cubit/portfolio_cubit.dart';
import 'package:athar_portfolio/features/portfolio/presentation/cubit/portfolio_state.dart';
import 'package:athar_portfolio/features/portfolio/presentation/widgets/nav/portfolio_section.dart';
import 'package:athar_portfolio/features/portfolio/presentation/widgets/nav/scroll_to_top_button.dart';
import 'package:athar_portfolio/features/portfolio/presentation/widgets/nav/top_nav_bar.dart';
import 'package:athar_portfolio/features/portfolio/presentation/widgets/sections/about_section.dart';
import 'package:athar_portfolio/features/portfolio/presentation/widgets/sections/contact_section.dart';
import 'package:athar_portfolio/features/portfolio/presentation/widgets/sections/credentials_section.dart';
import 'package:athar_portfolio/features/portfolio/presentation/widgets/sections/experience_section.dart';
import 'package:athar_portfolio/features/portfolio/presentation/widgets/sections/footer_section.dart';
import 'package:athar_portfolio/features/portfolio/presentation/widgets/sections/hero_section.dart';
import 'package:athar_portfolio/features/portfolio/presentation/widgets/sections/projects_section.dart';
import 'package:athar_portfolio/features/portfolio/presentation/widgets/sections/skills_section.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

/// One scrolling page. The canvas sits behind, the nav floats above, and the
/// content in between switches on the cubit state.
class PortfolioPage extends StatefulWidget {
  const PortfolioPage({super.key});

  @override
  State<PortfolioPage> createState() => _PortfolioPageState();
}

class _PortfolioPageState extends State<PortfolioPage> {
  final ScrollController _scrollController = ScrollController();

  /// Notifiers instead of `setState`: the canvas, nav bar and back-to-top
  /// button each listen to just the value they need, so scrolling never
  /// rebuilds the page tree.
  final ValueNotifier<double> _scrollOffset = ValueNotifier<double>(0);
  final ValueNotifier<PortfolioSection> _activeSection =
      ValueNotifier<PortfolioSection>(PortfolioSection.home);

  final Map<PortfolioSection, GlobalKey> _sectionKeys =
      <PortfolioSection, GlobalKey>{
    for (final section in PortfolioSection.values) section: GlobalKey(),
  };

  @override
  void initState() {
    super.initState();
    _scrollController.addListener(_onScroll);
  }

  void _onScroll() {
    _scrollOffset.value = _scrollController.offset;
    // Reading section geometry is only safe once the frame is done — see
    // `whenFrameIsSafe`.
    whenFrameIsSafe(() {
      if (mounted) _activeSection.value = _resolveActiveSection();
    });
  }

  PortfolioSection _resolveActiveSection() {
    // The last section whose top edge has passed just below the nav bar wins.
    const anchorLine = AppSpacing.navBarHeight + 24;
    var active = PortfolioSection.home;

    for (final entry in _sectionKeys.entries) {
      final context = entry.value.currentContext;
      if (context == null) continue;
      final box = context.findRenderObject() as RenderBox?;
      if (box == null || !box.attached) continue;
      if (box.localToGlobal(Offset.zero).dy <= anchorLine) {
        active = entry.key;
      }
    }
    return active;
  }

  Future<void> _scrollTo(PortfolioSection section) async {
    final sectionContext = _sectionKeys[section]?.currentContext;
    if (sectionContext == null || !_scrollController.hasClients) return;

    final box = sectionContext.findRenderObject() as RenderBox?;
    if (box == null) return;

    final target = _scrollController.offset +
        box.localToGlobal(Offset.zero).dy -
        (section == PortfolioSection.home
            ? 0
            : AppSpacing.navBarHeight + AppSpacing.lg);

    await _scrollController.animateTo(
      target.clamp(0, _scrollController.position.maxScrollExtent),
      duration: AppDurations.scrollTo,
      curve: Curves.easeInOutCubic,
    );
  }

  @override
  void dispose() {
    _scrollController
      ..removeListener(_onScroll)
      ..dispose();
    _scrollOffset.dispose();
    _activeSection.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: Stack(
        children: <Widget>[
          Positioned.fill(child: AuroraBackground(scrollOffset: _scrollOffset)),
          Positioned.fill(
            // Only this subtree rebuilds when the content loads.
            child: BlocBuilder<PortfolioCubit, PortfolioState>(
              builder: (context, state) => switch (state) {
                PortfolioInitial() ||
                PortfolioLoading() =>
                  const _LoadingView(),
                PortfolioError(:final message) => _ErrorView(message: message),
                PortfolioLoaded(:final portfolio) => _PortfolioContent(
                    portfolio: portfolio,
                    scrollController: _scrollController,
                    sectionKeys: _sectionKeys,
                    onSectionSelected: _scrollTo,
                  ),
              },
            ),
          ),
          Positioned(
            top: 0,
            left: 0,
            right: 0,
            child: BlocBuilder<PortfolioCubit, PortfolioState>(
              buildWhen: (previous, current) =>
                  (previous is PortfolioLoaded) != (current is PortfolioLoaded),
              builder: (context, state) {
                if (state is! PortfolioLoaded) return const SizedBox.shrink();
                return TopNavBar(
                  initials: state.portfolio.profile.initials,
                  name: state.portfolio.profile.shortName,
                  scrollOffset: _scrollOffset,
                  activeSection: _activeSection,
                  onSectionSelected: _scrollTo,
                );
              },
            ),
          ),
        ],
      ),
      floatingActionButton: ScrollToTopButton(
        scrollOffset: _scrollOffset,
        onPressed: () => _scrollTo(PortfolioSection.home),
      ),
    );
  }
}

class _PortfolioContent extends StatelessWidget {
  const _PortfolioContent({
    required this.portfolio,
    required this.scrollController,
    required this.sectionKeys,
    required this.onSectionSelected,
  });

  final Portfolio portfolio;
  final ScrollController scrollController;
  final Map<PortfolioSection, GlobalKey> sectionKeys;
  final ValueChanged<PortfolioSection> onSectionSelected;

  @override
  Widget build(BuildContext context) {
    final gap = context.sectionGap;

    return MultiBlocProvider(
      providers: <BlocProvider<dynamic>>[
        BlocProvider<CvCubit>(
          create: (_) => sl<CvCubit>()
            ..check(
              CvSource(
                assetPath: portfolio.profile.cvAssetPath,
                externalUrl: portfolio.profile.cvUrl,
              ),
            ),
        ),
        // Page-level: store links in the projects carousel and the contact
        // section both launch through it.
        BlocProvider<ContactLinksCubit>(create: (_) => sl<ContactLinksCubit>()),
      ],
      child: BlocListener<ContactLinksCubit, ContactLinksState>(
        listener: (context, state) {
          if (state is ContactLinksFailed) {
            ScaffoldMessenger.of(context)
              ..hideCurrentSnackBar()
              ..showSnackBar(SnackBar(content: Text(state.message)));
          }
        },
        child: Scrollbar(
          controller: scrollController,
          child: SingleChildScrollView(
            controller: scrollController,
            child: Column(
              children: <Widget>[
                HeroSection(
                  key: sectionKeys[PortfolioSection.home],
                  profile: portfolio.profile,
                  stats: portfolio.stats,
                  featuredProject: portfolio.projects.isEmpty
                      ? null
                      : portfolio.projects.first,
                  onViewWork: () =>
                      onSectionSelected(PortfolioSection.projects),
                  onContact: () => onSectionSelected(PortfolioSection.contact),
                ),
                SizedBox(height: gap),
                AboutSection(
                  key: sectionKeys[PortfolioSection.about],
                  profile: portfolio.profile,
                  experiences: portfolio.experiences,
                ),
                SizedBox(height: gap),
                ExperienceSection(
                  key: sectionKeys[PortfolioSection.experience],
                  experiences: portfolio.experiences,
                ),
                SizedBox(height: gap),
                ProjectsSection(
                  key: sectionKeys[PortfolioSection.projects],
                  projects: portfolio.projects,
                ),
                SizedBox(height: gap),
                SkillsSection(
                  key: sectionKeys[PortfolioSection.skills],
                  skillGroups: portfolio.skillGroups,
                  allSkills: portfolio.allSkills,
                ),
                SizedBox(height: gap),
                CredentialsSection(
                  key: sectionKeys[PortfolioSection.credentials],
                  credentials: portfolio.credentials,
                  education: portfolio.education,
                ),
                SizedBox(height: gap),
                ContactSection(
                  key: sectionKeys[PortfolioSection.contact],
                  profile: portfolio.profile,
                  channels: portfolio.contactChannels,
                ),
                SizedBox(height: gap * 0.5),
                FooterSection(profile: portfolio.profile),
              ],
            ),
          ),
        ),
      ),
    );
  }
}

class _LoadingView extends StatelessWidget {
  const _LoadingView();

  @override
  Widget build(BuildContext context) {
    final palette = context.palette;

    return Center(
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: <Widget>[
          SizedBox(
            width: 34,
            height: 34,
            child:
                CircularProgressIndicator(strokeWidth: 2, color: palette.cyan),
          ),
          const SizedBox(height: AppSpacing.md),
          Text(
            'Loading portfolio…',
            style: Theme.of(context).textTheme.bodyMedium,
          ),
        ],
      ),
    );
  }
}

class _ErrorView extends StatelessWidget {
  const _ErrorView({required this.message});

  final String message;

  @override
  Widget build(BuildContext context) {
    final palette = context.palette;

    return Center(
      child: Padding(
        padding: EdgeInsets.symmetric(horizontal: context.pageGutter),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: <Widget>[
            Icon(Icons.error_outline_rounded, color: palette.magenta, size: 40),
            const SizedBox(height: AppSpacing.md),
            Text(
              message,
              textAlign: TextAlign.center,
              style: Theme.of(context).textTheme.bodyLarge,
            ),
            const SizedBox(height: AppSpacing.lg),
            GradientButton(
              label: 'Try again',
              icon: Icons.refresh_rounded,
              onPressed: () => context.read<PortfolioCubit>().load(),
            ),
          ],
        ),
      ),
    );
  }
}
