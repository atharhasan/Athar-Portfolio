import 'package:athar_portfolio/core/utils/json_reader.dart';
import 'package:athar_portfolio/features/portfolio/domain/entities/credential.dart';

class CredentialModel extends Credential {
  const CredentialModel({
    required super.title,
    required super.issuer,
    required super.period,
    required super.note,
  });

  factory CredentialModel.fromJson(Map<String, dynamic> json) => CredentialModel(
        title: json.requireString('title'),
        issuer: json.requireString('issuer'),
        period: json.requireString('period'),
        note: json.optionalString('note'),
      );
}
