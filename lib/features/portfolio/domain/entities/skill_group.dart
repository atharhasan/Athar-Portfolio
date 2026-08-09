/// Icon families the presentation layer knows how to draw for a skill group.
enum SkillIcon {
  mobile,
  architecture,
  map,
  state,
  security,
  devops,
  ai,
  testing;

  static SkillIcon fromKey(String key) => switch (key) {
        'mobile' => SkillIcon.mobile,
        'architecture' => SkillIcon.architecture,
        'map' => SkillIcon.map,
        'state' => SkillIcon.state,
        'security' => SkillIcon.security,
        'devops' => SkillIcon.devops,
        'ai' => SkillIcon.ai,
        'testing' => SkillIcon.testing,
        _ => SkillIcon.mobile,
      };
}

/// A themed cluster of skills, e.g. `State Management`.
class SkillGroup {
  const SkillGroup({
    required this.title,
    required this.icon,
    required this.skills,
  });

  final String title;
  final SkillIcon icon;
  final List<String> skills;
}
