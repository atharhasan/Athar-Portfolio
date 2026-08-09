import 'package:athar_portfolio/core/utils/json_reader.dart';
import 'package:athar_portfolio/features/portfolio/domain/entities/stat.dart';

class StatModel extends Stat {
  const StatModel({
    required super.value,
    required super.suffix,
    required super.label,
  });

  factory StatModel.fromJson(Map<String, dynamic> json) => StatModel(
        value: json.requireInt('value'),
        suffix: json.optionalString('suffix'),
        label: json.requireString('label'),
      );
}
