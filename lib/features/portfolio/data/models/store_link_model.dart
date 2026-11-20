import 'package:athar_portfolio/core/utils/json_reader.dart';
import 'package:athar_portfolio/features/portfolio/domain/entities/store_link.dart';

class StoreLinkModel extends StoreLink {
  const StoreLinkModel({
    required super.label,
    required super.store,
    required super.url,
  });

  factory StoreLinkModel.fromJson(Map<String, dynamic> json) => StoreLinkModel(
        label: json.requireString('label'),
        store: AppStoreKind.fromKey(json.requireString('store')),
        url: json.requireString('url'),
      );
}
