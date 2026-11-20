/// Identity and headline copy. Pure Dart — no Flutter types in the domain.
class Profile {
  const Profile({
    required this.name,
    required this.shortName,
    required this.initials,
    required this.headline,
    required this.roles,
    required this.summary,
    required this.focus,
    required this.location,
    required this.availability,
    required this.email,
    required this.cvAssetPath,
    required this.cvUrl,
  });

  final String name;
  final String shortName;
  final String initials;
  final String headline;

  /// Rotated by the typewriter in the hero section.
  final List<String> roles;
  final String summary;
  final String focus;
  final String location;
  final String availability;
  final String email;

  /// Bundled CV, served directly on web builds.
  final String cvAssetPath;

  /// Externally hosted CV. Preferred on platforms that cannot open an asset.
  final String cvUrl;
}
