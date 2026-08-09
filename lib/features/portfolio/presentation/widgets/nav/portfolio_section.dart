/// The anchors the nav bar scrolls between, in page order.
enum PortfolioSection {
  home('Home'),
  about('About'),
  experience('Experience'),
  projects('Projects'),
  skills('Skills'),
  credentials('Credentials'),
  contact('Contact');

  const PortfolioSection(this.label);

  final String label;

  /// `home` is the hero — it is reachable via the logo, not the nav links.
  static List<PortfolioSection> get navItems =>
      values.where((section) => section != PortfolioSection.home).toList(growable: false);
}
