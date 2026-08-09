import 'package:athar_portfolio/core/utils/json_reader.dart';
import 'package:athar_portfolio/features/portfolio/domain/entities/experience.dart';

class ExperienceModel extends Experience {
  const ExperienceModel({
    required super.role,
    required super.company,
    required super.location,
    required super.period,
    required super.isCurrent,
    required super.highlights,
    required super.tech,
  });

  factory ExperienceModel.fromJson(Map<String, dynamic> json) => ExperienceModel(
        role: json.requireString('role'),
        company: json.requireString('company'),
        location: json.optionalString('location'),
        period: json.requireString('period'),
        isCurrent: json.optionalBool('isCurrent'),
        highlights: json.stringList('highlights'),
        tech: json.stringList('tech', required: false),
      );
}
