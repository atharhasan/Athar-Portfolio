import 'package:athar_portfolio/core/utils/json_reader.dart';
import 'package:athar_portfolio/features/portfolio/data/models/store_link_model.dart';
import 'package:athar_portfolio/features/portfolio/domain/entities/project.dart';

class ProjectModel extends Project {
  const ProjectModel({
    required super.id,
    required super.name,
    required super.tagline,
    required super.company,
    required super.period,
    required super.mock,
    required super.accentArgb,
    required super.description,
    required super.highlights,
    required super.tech,
    required super.storeLinks,
  });

  factory ProjectModel.fromJson(Map<String, dynamic> json) => ProjectModel(
        id: json.requireString('id'),
        name: json.requireString('name'),
        tagline: json.optionalString('tagline'),
        company: json.optionalString('company'),
        period: json.optionalString('period'),
        mock: ProjectMock.fromKey(json.optionalString('mock')),
        accentArgb: json.requireArgb('accentHex'),
        description: json.requireString('description'),
        highlights: json.stringList('highlights'),
        tech: json.stringList('tech', required: false),
        storeLinks: json
            .mapList('storeLinks', required: false)
            .map(StoreLinkModel.fromJson)
            .toList(growable: false),
      );
}
