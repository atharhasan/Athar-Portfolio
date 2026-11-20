import 'package:athar_portfolio/core/utils/json_reader.dart';
import 'package:athar_portfolio/features/portfolio/domain/entities/skill_group.dart';

class SkillGroupModel extends SkillGroup {
  const SkillGroupModel({
    required super.title,
    required super.icon,
    required super.skills,
  });

  factory SkillGroupModel.fromJson(Map<String, dynamic> json) => SkillGroupModel(
        title: json.requireString('title'),
        icon: SkillIcon.fromKey(json.optionalString('icon')),
        skills: json.stringList('skills'),
      );
}
