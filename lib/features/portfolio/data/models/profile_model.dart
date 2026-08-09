import 'package:athar_portfolio/core/utils/json_reader.dart';
import 'package:athar_portfolio/features/portfolio/domain/entities/profile.dart';

class ProfileModel extends Profile {
  const ProfileModel({
    required super.name,
    required super.shortName,
    required super.initials,
    required super.headline,
    required super.roles,
    required super.summary,
    required super.focus,
    required super.location,
    required super.availability,
    required super.email,
    required super.cvAssetPath,
    required super.cvUrl,
  });

  factory ProfileModel.fromJson(Map<String, dynamic> json) => ProfileModel(
        name: json.requireString('name'),
        shortName: json.requireString('shortName'),
        initials: json.requireString('initials'),
        headline: json.requireString('headline'),
        roles: json.stringList('roles'),
        summary: json.requireString('summary'),
        focus: json.optionalString('focus'),
        location: json.requireString('location'),
        availability: json.optionalString('availability'),
        email: json.requireString('email'),
        cvAssetPath: json.optionalString('cvAssetPath'),
        cvUrl: json.optionalString('cvUrl'),
      );
}
