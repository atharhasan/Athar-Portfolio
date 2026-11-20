import 'package:athar_portfolio/core/theme/app_text_styles.dart';
import 'package:athar_portfolio/features/portfolio/presentation/widgets/projects/mocks/mock_loop.dart';
import 'package:flutter/material.dart';

/// A compact, illustrative storefront for the eight-category 8COM Stores app.
class StoresShoppingMock extends StatelessWidget {
  const StoresShoppingMock({required this.accent, super.key});

  final Color accent;

  static const List<({String label, IconData icon})> _stores = [
    (label: 'Beauty', icon: Icons.spa_outlined),
    (label: 'Tech', icon: Icons.devices_outlined),
    (label: 'Fashion', icon: Icons.checkroom_outlined),
    (label: 'Kids', icon: Icons.child_care_outlined),
    (label: 'Auto', icon: Icons.directions_car_outlined),
    (label: 'Pets', icon: Icons.pets_outlined),
    (label: 'Fresh', icon: Icons.local_grocery_store_outlined),
    (label: 'Tools', icon: Icons.handyman_outlined),
  ];

  @override
  Widget build(BuildContext context) => MockLoop(
        duration: const Duration(seconds: 10),
        builder: (context, t) {
          final selected = (t * _stores.length).floor() % _stores.length;

          return Padding(
            padding: const EdgeInsets.fromLTRB(10, 8, 10, 8),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: <Widget>[
                Row(
                  children: <Widget>[
                    Container(
                      width: 20,
                      height: 20,
                      alignment: Alignment.center,
                      decoration: BoxDecoration(
                        color: accent.withValues(alpha: 0.18),
                        borderRadius: BorderRadius.circular(6),
                      ),
                      child: Icon(
                        Icons.storefront_rounded,
                        size: 12,
                        color: accent,
                      ),
                    ),
                    const SizedBox(width: 6),
                    Expanded(
                      child: Text(
                        '8COM STORES',
                        style: AppTextStyles.mono(
                          color: Colors.white,
                          fontSize: 9,
                          letterSpacing: 0.4,
                        ),
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                      ),
                    ),
                    Icon(Icons.shopping_bag_outlined, size: 15, color: accent),
                  ],
                ),
                const SizedBox(height: 8),
                Container(
                  height: 76,
                  padding: const EdgeInsets.all(10),
                  decoration: BoxDecoration(
                    borderRadius: BorderRadius.circular(11),
                    gradient: LinearGradient(
                      colors: <Color>[
                        accent.withValues(alpha: 0.36),
                        const Color(0xFF30243F),
                      ],
                    ),
                  ),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: <Widget>[
                      Text(
                        'ONE APP. EIGHT STORES.',
                        style: AppTextStyles.mono(
                          color: Colors.white,
                          fontSize: 7,
                          letterSpacing: 0.3,
                        ),
                      ),
                      const SizedBox(height: 5),
                      const Text(
                        'Find your next favourite.',
                        style: TextStyle(
                          color: Colors.white,
                          fontSize: 12,
                          fontWeight: FontWeight.w700,
                          height: 1.1,
                        ),
                        maxLines: 2,
                        overflow: TextOverflow.ellipsis,
                      ),
                    ],
                  ),
                ),
                const SizedBox(height: 8),
                Container(
                  height: 26,
                  padding: const EdgeInsets.symmetric(horizontal: 8),
                  decoration: BoxDecoration(
                    color: Colors.white.withValues(alpha: 0.07),
                    borderRadius: BorderRadius.circular(7),
                  ),
                  child: Row(
                    children: <Widget>[
                      Icon(
                        Icons.search_rounded,
                        size: 12,
                        color: Colors.white.withValues(alpha: 0.55),
                      ),
                      const SizedBox(width: 6),
                      Expanded(
                        child: Text(
                          'Search all stores',
                          style: AppTextStyles.mono(
                            color: Colors.white.withValues(alpha: 0.5),
                            fontSize: 7,
                          ),
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                        ),
                      ),
                    ],
                  ),
                ),
                const SizedBox(height: 10),
                const Text(
                  'Shop by store',
                  style: TextStyle(
                    color: Colors.white,
                    fontSize: 9,
                    fontWeight: FontWeight.w600,
                  ),
                ),
                const SizedBox(height: 6),
                for (var row = 0; row < 2; row++) ...<Widget>[
                  SizedBox(
                    height: 42,
                    child: Row(
                      children: <Widget>[
                        for (var column = 0; column < 4; column++)
                          Expanded(
                            child: Padding(
                              padding:
                                  EdgeInsets.only(right: column == 3 ? 0 : 4),
                              child: _StoreTile(
                                store: _stores[row * 4 + column],
                                accent: accent,
                                selected: selected == row * 4 + column,
                              ),
                            ),
                          ),
                      ],
                    ),
                  ),
                  if (row == 0) const SizedBox(height: 4),
                ],
                const SizedBox(height: 10),
                Row(
                  children: <Widget>[
                    const Expanded(
                      child: Text(
                        'Discover more',
                        style: TextStyle(
                          color: Colors.white,
                          fontSize: 9,
                          fontWeight: FontWeight.w600,
                        ),
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                      ),
                    ),
                    Text(
                      'See all',
                      style: TextStyle(color: accent, fontSize: 7),
                    ),
                  ],
                ),
                const SizedBox(height: 6),
                Expanded(
                  child: Row(
                    children: <Widget>[
                      Expanded(
                        child: _ProductTile(
                          label: 'Beauty picks',
                          icon: Icons.spa_rounded,
                          accent: accent,
                        ),
                      ),
                      const SizedBox(width: 6),
                      Expanded(
                        child: _ProductTile(
                          label: 'Everyday tech',
                          icon: Icons.headphones_rounded,
                          accent: accent,
                        ),
                      ),
                    ],
                  ),
                ),
                const SizedBox(height: 8),
                Row(
                  mainAxisAlignment: MainAxisAlignment.spaceAround,
                  children: <Widget>[
                    Icon(Icons.home_rounded, size: 15, color: accent),
                    Icon(
                      Icons.grid_view_rounded,
                      size: 14,
                      color: Colors.white.withValues(alpha: 0.45),
                    ),
                    Icon(
                      Icons.favorite_border_rounded,
                      size: 14,
                      color: Colors.white.withValues(alpha: 0.45),
                    ),
                    Icon(
                      Icons.person_outline_rounded,
                      size: 14,
                      color: Colors.white.withValues(alpha: 0.45),
                    ),
                  ],
                ),
              ],
            ),
          );
        },
      );
}

class _StoreTile extends StatelessWidget {
  const _StoreTile({
    required this.store,
    required this.accent,
    required this.selected,
  });

  final ({String label, IconData icon}) store;
  final Color accent;
  final bool selected;

  @override
  Widget build(BuildContext context) => Container(
        decoration: BoxDecoration(
          color: selected
              ? accent.withValues(alpha: 0.2)
              : Colors.white.withValues(alpha: 0.05),
          borderRadius: BorderRadius.circular(7),
          border: Border.all(
            color: selected
                ? accent.withValues(alpha: 0.75)
                : Colors.white.withValues(alpha: 0.06),
          ),
        ),
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: <Widget>[
            Icon(
              store.icon,
              size: 14,
              color: selected ? accent : Colors.white.withValues(alpha: 0.6),
            ),
            const SizedBox(height: 2),
            Text(
              store.label,
              style: TextStyle(
                color: selected
                    ? Colors.white
                    : Colors.white.withValues(alpha: 0.6),
                fontSize: 6,
              ),
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
            ),
          ],
        ),
      );
}

class _ProductTile extends StatelessWidget {
  const _ProductTile({
    required this.label,
    required this.icon,
    required this.accent,
  });

  final String label;
  final IconData icon;
  final Color accent;

  @override
  Widget build(BuildContext context) => Container(
        padding: const EdgeInsets.all(6),
        decoration: BoxDecoration(
          color: Colors.white.withValues(alpha: 0.05),
          borderRadius: BorderRadius.circular(9),
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: <Widget>[
            Expanded(
              child: Container(
                width: double.infinity,
                alignment: Alignment.center,
                decoration: BoxDecoration(
                  color: accent.withValues(alpha: 0.12),
                  borderRadius: BorderRadius.circular(6),
                ),
                child:
                    Icon(icon, color: accent.withValues(alpha: 0.8), size: 25),
              ),
            ),
            const SizedBox(height: 5),
            Text(
              label,
              style: const TextStyle(
                color: Colors.white,
                fontSize: 7,
                fontWeight: FontWeight.w600,
              ),
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
            ),
          ],
        ),
      );
}
