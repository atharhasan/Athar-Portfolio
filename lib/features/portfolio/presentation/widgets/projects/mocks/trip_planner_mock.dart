import 'dart:math' as math;

import 'package:athar_portfolio/core/theme/app_text_styles.dart';
import 'package:athar_portfolio/features/portfolio/presentation/widgets/projects/mocks/mock_loop.dart';
import 'package:flutter/material.dart';

/// AITripMate: the AI thinks, deals out destination cards, then ticks off the
/// itinerary it just generated.
class TripPlannerMock extends StatelessWidget {
  const TripPlannerMock({required this.accent, super.key});

  final Color accent;

  static const List<({String city, String country, String nights})>
      _destinations = <({String city, String country, String nights})>[
    (city: 'Paris', country: 'France', nights: '3 nights'),
    (city: 'Rome', country: 'Italy', nights: '2 nights'),
    (city: 'Amsterdam', country: 'Netherlands', nights: '2 nights'),
  ];

  static const List<String> _itinerary = <String>[
    'Flights & transfers',
    'Boutique hotels',
    'Museum passes',
    'Food tour in Trastevere',
  ];

  @override
  Widget build(BuildContext context) {
    return MockLoop(
      duration: const Duration(seconds: 11),
      builder: (context, t) {
        final thinking = 1 - stepProgress(t, 0.20, 0.06);

        return Padding(
          padding: const EdgeInsets.fromLTRB(10, 8, 10, 10),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: <Widget>[
              _Header(accent: accent, spin: t),
              const SizedBox(height: 10),
              if (thinking > 0)
                Opacity(
                  opacity: thinking,
                  child: _ThinkingBlock(t: t, accent: accent),
                )
              else
                const SizedBox.shrink(),
              if (thinking <= 0) ...<Widget>[
                for (int index = 0; index < _destinations.length; index++)
                  _DestinationCard(
                    destination: _destinations[index],
                    progress: stepProgress(t, 0.26 + index * 0.08, 0.09),
                    accent: accent,
                    index: index,
                  ),
                const SizedBox(height: 6),
                Expanded(
                  child: _Itinerary(
                    items: _itinerary,
                    t: t,
                    accent: accent,
                  ),
                ),
              ],
            ],
          ),
        );
      },
    );
  }
}

class _Header extends StatelessWidget {
  const _Header({required this.accent, required this.spin});

  final Color accent;
  final double spin;

  @override
  Widget build(BuildContext context) {
    return Row(
      children: <Widget>[
        Transform.rotate(
          angle: spin * 2 * math.pi,
          child: Icon(Icons.auto_awesome_rounded, size: 13, color: accent),
        ),
        const SizedBox(width: 6),
        Expanded(
          child: Text(
            'AITripMate',
            maxLines: 1,
            overflow: TextOverflow.ellipsis,
            style: AppTextStyles.mono(
              color: Colors.white,
              fontSize: 9,
              letterSpacing: 0.4,
            ),
          ),
        ),
        Container(
          padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 3),
          decoration: BoxDecoration(
            color: accent.withValues(alpha: 0.16),
            borderRadius: BorderRadius.circular(999),
          ),
          child: Text(
            'EUROPE · 7D',
            style: AppTextStyles.mono(
              color: accent,
              fontSize: 6.5,
              letterSpacing: 0.8,
            ),
          ),
        ),
      ],
    );
  }
}

class _ThinkingBlock extends StatelessWidget {
  const _ThinkingBlock({required this.t, required this.accent});

  final double t;
  final Color accent;

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: <Widget>[
        Text(
          'Planning your trip…',
          style: TextStyle(
            fontSize: 9,
            color: Colors.white.withValues(alpha: 0.75),
          ),
        ),
        const SizedBox(height: 10),
        for (int index = 0; index < 4; index++)
          Padding(
            padding: const EdgeInsets.only(bottom: 7),
            child: _ShimmerBar(
              widthFactor: <double>[0.9, 0.7, 0.82, 0.55][index],
              // Offset per row so the highlight travels down the stack.
              phase: (t * 4 + index * 0.18) % 1,
              accent: accent,
            ),
          ),
      ],
    );
  }
}

class _ShimmerBar extends StatelessWidget {
  const _ShimmerBar({
    required this.widthFactor,
    required this.phase,
    required this.accent,
  });

  final double widthFactor;
  final double phase;
  final Color accent;

  @override
  Widget build(BuildContext context) {
    return FractionallySizedBox(
      alignment: Alignment.centerLeft,
      widthFactor: widthFactor,
      child: Container(
        height: 8,
        decoration: BoxDecoration(
          borderRadius: BorderRadius.circular(4),
          gradient: LinearGradient(
            begin: Alignment(-1 + phase * 2 - 0.4, 0),
            end: Alignment(-1 + phase * 2 + 0.4, 0),
            colors: <Color>[
              Colors.white.withValues(alpha: 0.06),
              accent.withValues(alpha: 0.35),
              Colors.white.withValues(alpha: 0.06),
            ],
          ),
        ),
      ),
    );
  }
}

class _DestinationCard extends StatelessWidget {
  const _DestinationCard({
    required this.destination,
    required this.progress,
    required this.accent,
    required this.index,
  });

  final ({String city, String country, String nights}) destination;
  final double progress;
  final Color accent;
  final int index;

  @override
  Widget build(BuildContext context) {
    if (progress <= 0) return const SizedBox.shrink();
    final eased = Curves.easeOutBack.transform(progress);

    return Opacity(
      opacity: progress.clamp(0, 1),
      child: Transform.translate(
        offset: Offset(0, 40 * (1 - eased)),
        child: Transform.rotate(
          // Cards land at a slight angle, like being dealt onto a table.
          angle: (1 - eased) * (index.isEven ? 0.10 : -0.10),
          child: Container(
            margin: const EdgeInsets.only(bottom: 6),
            padding: const EdgeInsets.all(8),
            decoration: BoxDecoration(
              color: Colors.white.withValues(alpha: 0.06),
              border: Border.all(color: accent.withValues(alpha: 0.28)),
              borderRadius: BorderRadius.circular(9),
            ),
            child: Row(
              children: <Widget>[
                Container(
                  width: 22,
                  height: 22,
                  decoration: BoxDecoration(
                    borderRadius: BorderRadius.circular(6),
                    gradient: LinearGradient(
                      colors: <Color>[
                        accent.withValues(alpha: 0.6),
                        accent.withValues(alpha: 0.15),
                      ],
                    ),
                  ),
                  child: const Icon(
                    Icons.location_city_rounded,
                    size: 12,
                    color: Colors.white,
                  ),
                ),
                const SizedBox(width: 8),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    mainAxisSize: MainAxisSize.min,
                    children: <Widget>[
                      Text(
                        destination.city,
                        style: AppTextStyles.mono(
                          color: Colors.white,
                          fontSize: 8.5,
                          letterSpacing: 0,
                        ),
                      ),
                      Text(
                        destination.country,
                        style: TextStyle(
                          fontSize: 7,
                          color: Colors.white.withValues(alpha: 0.5),
                        ),
                      ),
                    ],
                  ),
                ),
                Text(
                  destination.nights,
                  style: AppTextStyles.mono(
                    color: accent,
                    fontSize: 7,
                    letterSpacing: 0,
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}

class _Itinerary extends StatelessWidget {
  const _Itinerary({
    required this.items,
    required this.t,
    required this.accent,
  });

  final List<String> items;
  final double t;
  final Color accent;

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      mainAxisAlignment: MainAxisAlignment.end,
      children: <Widget>[
        for (int index = 0; index < items.length; index++)
          Builder(
            builder: (context) {
              final checked = stepProgress(t, 0.60 + index * 0.07, 0.05);
              return Padding(
                padding: const EdgeInsets.only(bottom: 6),
                child: Row(
                  children: <Widget>[
                    Container(
                      width: 12,
                      height: 12,
                      decoration: BoxDecoration(
                        borderRadius: BorderRadius.circular(3),
                        color: accent.withValues(alpha: 0.18 * checked),
                        border: Border.all(
                          color: checked > 0.5
                              ? accent
                              : Colors.white.withValues(alpha: 0.25),
                        ),
                      ),
                      child: checked > 0.5
                          ? Icon(Icons.check_rounded, size: 9, color: accent)
                          : null,
                    ),
                    const SizedBox(width: 7),
                    Expanded(
                      child: Text(
                        items[index],
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                        style: TextStyle(
                          fontSize: 8,
                          color: Colors.white
                              .withValues(alpha: 0.4 + 0.45 * checked),
                          decoration:
                              checked > 0.8 ? TextDecoration.lineThrough : null,
                          decorationColor: accent,
                        ),
                      ),
                    ),
                  ],
                ),
              );
            },
          ),
      ],
    );
  }
}
