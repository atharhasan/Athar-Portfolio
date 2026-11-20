import 'package:athar_portfolio/features/portfolio/domain/entities/store_link.dart';

/// Which looping phone mockup illustrates a project.
///
/// A domain-level enum rather than a widget reference: the presentation layer
/// maps each value to its animation, so the domain stays Flutter-free.
enum ProjectMock {
  chat,
  map,
  trip,
  booking,
  shop;

  static ProjectMock fromKey(String key) => switch (key) {
        'chat' => ProjectMock.chat,
        'map' => ProjectMock.map,
        'trip' => ProjectMock.trip,
        'booking' => ProjectMock.booking,
        'shop' => ProjectMock.shop,
        _ => ProjectMock.chat,
      };
}

/// A showcased project.
class Project {
  const Project({
    required this.id,
    required this.name,
    required this.tagline,
    required this.company,
    required this.period,
    required this.mock,
    required this.accentArgb,
    required this.description,
    required this.highlights,
    required this.tech,
    required this.storeLinks,
  });

  final String id;
  final String name;
  final String tagline;
  final String company;
  final String period;
  final ProjectMock mock;

  /// ARGB value; the presentation layer turns it into a `Color`.
  final int accentArgb;
  final String description;
  final List<String> highlights;
  final List<String> tech;

  /// Published listings. Empty for work that never shipped publicly under a
  /// listing this portfolio can link to.
  final List<StoreLink> storeLinks;

  bool get isPublished => storeLinks.isNotEmpty;

  bool get isOnAppStore =>
      storeLinks.any((link) => link.store == AppStoreKind.appStore);
}
