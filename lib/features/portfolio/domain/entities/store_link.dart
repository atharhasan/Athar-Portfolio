/// Which storefront a listing lives on.
enum AppStoreKind {
  googlePlay,
  appStore;

  static AppStoreKind fromKey(String key) => switch (key) {
        'play' || 'googlePlay' => AppStoreKind.googlePlay,
        'appStore' || 'ios' => AppStoreKind.appStore,
        _ => AppStoreKind.googlePlay,
      };
}

/// A published listing for a project.
///
/// A list rather than a single link per project on purpose: the LegalTech
/// platform ships a lawyer app *and* a client app, and Lookfindr ships client
/// and business apps — each with its own listing.
class StoreLink {
  const StoreLink({
    required this.label,
    required this.store,
    required this.url,
  });

  /// What this particular listing is, e.g. `Lawyer app`.
  final String label;
  final AppStoreKind store;
  final String url;
}
