/// Kinds of contact entry points shown in the contact section.
enum ContactChannelType {
  email,
  phone,
  whatsapp,
  linkedin,
  github,
  location;

  static ContactChannelType fromKey(String key) => switch (key) {
        'email' => ContactChannelType.email,
        'phone' => ContactChannelType.phone,
        'whatsapp' => ContactChannelType.whatsapp,
        'linkedin' => ContactChannelType.linkedin,
        'github' => ContactChannelType.github,
        'location' => ContactChannelType.location,
        _ => ContactChannelType.email,
      };
}

/// One way to reach out. [url] is empty for display-only entries (location).
class ContactChannel {
  const ContactChannel({
    required this.type,
    required this.label,
    required this.value,
    required this.url,
  });

  final ContactChannelType type;
  final String label;
  final String value;
  final String url;

  bool get isLaunchable => url.isNotEmpty;

  bool get isCopyable =>
      type == ContactChannelType.email || type == ContactChannelType.phone;
}
