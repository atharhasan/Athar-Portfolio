import 'package:athar_portfolio/core/utils/json_reader.dart';
import 'package:athar_portfolio/features/portfolio/domain/entities/education.dart';

class EducationModel extends Education {
  const EducationModel({
    required super.degree,
    required super.school,
    required super.location,
    required super.period,
  });

  factory EducationModel.fromJson(Map<String, dynamic> json) => EducationModel(
        degree: json.requireString('degree'),
        school: json.requireString('school'),
        location: json.optionalString('location'),
        period: json.requireString('period'),
      );
}
