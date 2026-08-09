import 'package:athar_portfolio/core/utils/json_reader.dart';
import 'package:athar_portfolio/features/portfolio/data/models/contact_channel_model.dart';
import 'package:athar_portfolio/features/portfolio/data/models/credential_model.dart';
import 'package:athar_portfolio/features/portfolio/data/models/education_model.dart';
import 'package:athar_portfolio/features/portfolio/data/models/experience_model.dart';
import 'package:athar_portfolio/features/portfolio/data/models/profile_model.dart';
import 'package:athar_portfolio/features/portfolio/data/models/project_model.dart';
import 'package:athar_portfolio/features/portfolio/data/models/skill_group_model.dart';
import 'package:athar_portfolio/features/portfolio/data/models/stat_model.dart';
import 'package:athar_portfolio/features/portfolio/domain/entities/portfolio.dart';

class PortfolioModel extends Portfolio {
  const PortfolioModel({
    required super.profile,
    required super.stats,
    required super.experiences,
    required super.projects,
    required super.skillGroups,
    required super.credentials,
    required super.education,
    required super.contactChannels,
  });

  factory PortfolioModel.fromJson(Map<String, dynamic> json) => PortfolioModel(
        profile: ProfileModel.fromJson(json.requireMap('profile')),
        stats: json
            .mapList('stats')
            .map(StatModel.fromJson)
            .toList(growable: false),
        experiences: json
            .mapList('experiences')
            .map(ExperienceModel.fromJson)
            .toList(growable: false),
        projects: json
            .mapList('projects')
            .map(ProjectModel.fromJson)
            .toList(growable: false),
        skillGroups: json
            .mapList('skillGroups')
            .map(SkillGroupModel.fromJson)
            .toList(growable: false),
        credentials: json
            .mapList('credentials')
            .map(CredentialModel.fromJson)
            .toList(growable: false),
        education: json
            .mapList('education')
            .map(EducationModel.fromJson)
            .toList(growable: false),
        contactChannels: json
            .mapList('contactChannels')
            .map(ContactChannelModel.fromJson)
            .toList(growable: false),
      );
}
