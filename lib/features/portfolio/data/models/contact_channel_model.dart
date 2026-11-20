import 'package:athar_portfolio/core/utils/json_reader.dart';
import 'package:athar_portfolio/features/portfolio/domain/entities/contact_channel.dart';

class ContactChannelModel extends ContactChannel {
  const ContactChannelModel({
    required super.type,
    required super.label,
    required super.value,
    required super.url,
  });

  factory ContactChannelModel.fromJson(Map<String, dynamic> json) =>
      ContactChannelModel(
        type: ContactChannelType.fromKey(json.requireString('type')),
        label: json.requireString('label'),
        value: json.requireString('value'),
        url: json.optionalString('url'),
      );
}
