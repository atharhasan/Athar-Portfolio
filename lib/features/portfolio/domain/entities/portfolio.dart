import 'package:athar_portfolio/features/portfolio/domain/entities/contact_channel.dart';
import 'package:athar_portfolio/features/portfolio/domain/entities/credential.dart';
import 'package:athar_portfolio/features/portfolio/domain/entities/education.dart';
import 'package:athar_portfolio/features/portfolio/domain/entities/experience.dart';
import 'package:athar_portfolio/features/portfolio/domain/entities/profile.dart';
import 'package:athar_portfolio/features/portfolio/domain/entities/project.dart';
import 'package:athar_portfolio/features/portfolio/domain/entities/skill_group.dart';
import 'package:athar_portfolio/features/portfolio/domain/entities/stat.dart';

/// Everything the page renders, loaded in one shot.
class Portfolio {
  const Portfolio({
    required this.profile,
    required this.stats,
    required this.experiences,
    required this.projects,
    required this.skillGroups,
    required this.credentials,
    required this.education,
    required this.contactChannels,
  });

  final Profile profile;
  final List<Stat> stats;
  final List<Experience> experiences;
  final List<Project> projects;
  final List<SkillGroup> skillGroups;
  final List<Credential> credentials;
  final List<Education> education;
  final List<ContactChannel> contactChannels;

  /// Flattened, de-duplicated skill names — used by the marquee ticker.
  List<String> get allSkills => <String>{
        for (final group in skillGroups) ...group.skills,
      }.toList(growable: false);
}
